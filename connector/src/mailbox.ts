// The mailbox: one Durable Object with its own SQLite database. The AI leaves
// proposals in it and the app collects them.
import { DurableObject } from "cloudflare:workers";
import { sha256Hex } from "./crypto";
import {
  CATALOG_TTL_MS,
  DAILY_LIMITS,
  MAX_PENDING,
  PROPOSAL_TTL_MS,
  REPEAT_WINDOW_MS,
  TOMBSTONE_TTL_MS,
} from "./limits";
import { checkMovement, sameRowKey, type Catalog, type Checked, type Movement } from "./movements";

export type RowResult =
  | { fila: number; estado: "recibido"; id: string; avisos?: string[] }
  | { fila: number; estado: "repetido" }
  | { fila: number; estado: "error"; errores: string[] };

export interface Proposal {
  id: string;
  recibida: string;
  caduca: string;
  movimiento: Movement;
}

export interface StoredCatalog {
  catalog: Catalog;
  updated: string;
  expires: string;
}

/** The answer of a method once the daily limit is used up */
export interface OverLimit {
  overLimit: true;
}

const OVER_LIMIT: OverLimit = { overLimit: true };

/** There is only one mailbox */
export const mailboxOf = (env: Env) => env.BUZON.getByName("buzon");

const iso = (time: number) => new Date(time).toISOString();
const day = (time: number) => iso(time).slice(0, 10);

export class Mailbox extends DurableObject<Env> {
  constructor(ctx: DurableObjectState, env: Env) {
    super(ctx, env);
    this.createTables();
  }

  // For the AI

  async aiCatalog(): Promise<OverLimit | { catalog: StoredCatalog | null }> {
    if (!this.useByAi()) return OVER_LIMIT;
    return { catalog: this.storedCatalog() };
  }

  /**
   * Checks and keeps the rows. A row that arrived moments ago is a retry, unless
   * [areNew]: then they are different movements that look the same.
   */
  async propose(
    rows: unknown[],
    areNew: boolean,
  ): Promise<OverLimit | { rows: RowResult[]; hasCatalog: boolean }> {
    if (!this.useByAi() || !this.spend("aiRows", rows.length)) {
      return OVER_LIMIT;
    }
    const catalog = this.storedCatalog()?.catalog ?? null;
    const checked = rows.map((row) => checkMovement(row, catalog, Date.now()));
    // Hashed before the writes, so that nothing else runs in the middle of them
    const keys = await Promise.all(
      checked.map((row) => ("movement" in row ? sha256Hex(sameRowKey(row.movement)) : "")),
    );
    const results = this.insert(checked, keys, areNew);
    await this.scheduleCleanup();
    return { rows: results, hasCatalog: catalog !== null };
  }

  async aiStatus(): Promise<
    | OverLimit
    | { pending: Proposal[]; total: number; collected: number; expired: number }
  > {
    if (!this.useByAi()) return OVER_LIMIT;
    return {
      pending: this.pending(100),
      total: this.count("pendiente"),
      collected: this.count("recogida"),
      expired: this.count("caducada"),
    };
  }

  // For the app

  async saveCatalog(catalog: Catalog): Promise<OverLimit | { expires: string }> {
    if (!this.useByApp()) return OVER_LIMIT;
    const now = Date.now();
    this.ctx.storage.sql.exec(
      `INSERT OR REPLACE INTO catalog (id, data, updated_at, expires_at) VALUES (1, ?, ?, ?)`,
      JSON.stringify(catalog),
      now,
      now + CATALOG_TTL_MS,
    );
    await this.scheduleCleanup();
    return { expires: iso(now + CATALOG_TTL_MS) };
  }

  async pendingProposals(
    limit: number,
  ): Promise<OverLimit | { proposals: Proposal[]; more: boolean }> {
    if (!this.useByApp()) return OVER_LIMIT;
    const proposals = this.pending(limit + 1);
    return { proposals: proposals.slice(0, limit), more: proposals.length > limit };
  }

  /** Forgets the data of the proposals that the app has saved. It can be repeated */
  async collect(ids: string[]): Promise<OverLimit | { collected: number; ignored: number }> {
    if (!this.useByApp()) return OVER_LIMIT;
    const until = Date.now() + TOMBSTONE_TTL_MS;
    const mark = (id: string, from: "pendiente" | "caducada") =>
      this.ctx.storage.sql
        .exec(
          `UPDATE proposals SET status = 'recogida', data = NULL, expires_at = ?
           WHERE id = ? AND status = ? RETURNING id`,
          until,
          id,
          from,
        )
        .toArray().length;
    let waiting = 0;
    // Read before they expired and saved after it: they were not lost
    let late = 0;
    for (const id of ids) {
      waiting += mark(id, "pendiente");
      late += mark(id, "caducada");
    }
    this.addLost(-late);
    await this.scheduleCleanup();
    const collected = waiting + late;
    return { collected, ignored: ids.length - collected };
  }

  async appStatus(): Promise<
    | OverLimit
    | { pending: number; lost: number; catalog: StoredCatalog | null; lastAiUse: string | null }
  > {
    if (!this.useByApp()) return OVER_LIMIT;
    const lastUse = this.meta("lastAiUse");
    return {
      pending: this.count("pendiente"),
      lost: this.meta("lost") ?? 0,
      catalog: this.storedCatalog(),
      lastAiUse: lastUse === undefined ? null : iso(lastUse),
    };
  }

  /** Disconnects: nothing is left. It is never limited */
  async wipe(): Promise<void> {
    await this.ctx.storage.deleteAlarm();
    await this.ctx.storage.deleteAll();
    this.createTables();
  }

  /** Deletes what expired even if nobody calls again */
  async alarm(): Promise<void> {
    this.purge();
    await this.scheduleCleanup();
  }

  // Storage

  private createTables() {
    this.ctx.storage.sql.exec(`
      CREATE TABLE IF NOT EXISTS proposals (
        id TEXT PRIMARY KEY,
        status TEXT NOT NULL,
        received_at INTEGER NOT NULL,
        expires_at INTEGER NOT NULL,
        same_row TEXT NOT NULL,
        data TEXT
      );
      CREATE INDEX IF NOT EXISTS proposals_status ON proposals (status, received_at);
      CREATE INDEX IF NOT EXISTS proposals_expiry ON proposals (expires_at);
      CREATE INDEX IF NOT EXISTS proposals_same_row ON proposals (same_row, received_at);
      CREATE TABLE IF NOT EXISTS catalog (
        id INTEGER PRIMARY KEY,
        data TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        expires_at INTEGER NOT NULL
      );
      CREATE TABLE IF NOT EXISTS usage (
        day TEXT NOT NULL,
        kind TEXT NOT NULL,
        count INTEGER NOT NULL,
        PRIMARY KEY (day, kind)
      );
      CREATE TABLE IF NOT EXISTS meta (key TEXT PRIMARY KEY, value INTEGER NOT NULL);
    `);
  }

  /** Counts [amount] uses of [kind] today. False, and nothing counted, over [limit] */
  private spend(kind: keyof typeof DAILY_LIMITS, amount: number): boolean {
    const today = day(Date.now());
    const used =
      this.ctx.storage.sql
        .exec<{ count: number }>(`SELECT count FROM usage WHERE day = ? AND kind = ?`, today, kind)
        .toArray()[0]?.count ?? 0;
    if (used + amount > DAILY_LIMITS[kind]) return false;
    this.ctx.storage.sql.exec(
      `INSERT INTO usage (day, kind, count) VALUES (?, ?, ?)
       ON CONFLICT (day, kind) DO UPDATE SET count = count + excluded.count`,
      today,
      kind,
      amount,
    );
    return true;
  }

  private useByAi(): boolean {
    this.purge();
    if (!this.spend("aiCalls", 1)) return false;
    this.ctx.storage.sql.exec(
      `INSERT OR REPLACE INTO meta (key, value) VALUES ('lastAiUse', ?)`,
      Date.now(),
    );
    return true;
  }

  private useByApp(): boolean {
    this.purge();
    return this.spend("app", 1);
  }

  private purge() {
    const now = Date.now();
    const sql = this.ctx.storage.sql;
    // What nobody collected loses its data. A mark stays to answer about it
    const lost = sql
      .exec(
        `UPDATE proposals SET status = 'caducada', data = NULL, expires_at = ?
         WHERE expires_at <= ? AND status = 'pendiente' RETURNING id`,
        now + TOMBSTONE_TTL_MS,
        now,
      )
      .toArray().length;
    this.addLost(lost);
    sql.exec(`DELETE FROM proposals WHERE expires_at <= ? AND status <> 'pendiente'`, now);
    sql.exec(`DELETE FROM catalog WHERE expires_at <= ?`, now);
    sql.exec(`DELETE FROM usage WHERE day < ?`, day(now));
  }

  private async scheduleCleanup() {
    const next = this.ctx.storage.sql
      .exec<{ at: number | null }>(
        `SELECT MIN(at) AS at FROM (
           SELECT MIN(expires_at) AS at FROM proposals
           UNION ALL SELECT MIN(expires_at) FROM catalog
         )`,
      )
      .one().at;
    if (next === null) await this.ctx.storage.deleteAlarm();
    else await this.ctx.storage.setAlarm(next);
  }

  private meta(key: "lastAiUse" | "lost"): number | undefined {
    return this.ctx.storage.sql
      .exec<{ value: number }>(`SELECT value FROM meta WHERE key = ?`, key)
      .toArray()[0]?.value;
  }

  /**
   * Counts the proposals that expired before the app came. Unlike their marks,
   * the count stays until the mailbox is wiped, so the app can always tell.
   */
  private addLost(amount: number) {
    if (amount === 0) return;
    this.ctx.storage.sql.exec(
      `INSERT INTO meta (key, value) VALUES ('lost', ?)
       ON CONFLICT (key) DO UPDATE SET value = value + excluded.value`,
      amount,
    );
  }

  private storedCatalog(): StoredCatalog | null {
    const row = this.ctx.storage.sql
      .exec<{ data: string; updated_at: number; expires_at: number }>(
        `SELECT data, updated_at, expires_at FROM catalog`,
      )
      .toArray()[0];
    if (!row) return null;
    return {
      catalog: JSON.parse(row.data) as Catalog,
      updated: iso(row.updated_at),
      expires: iso(row.expires_at),
    };
  }

  private insert(checked: Checked[], keys: string[], areNew: boolean): RowResult[] {
    const now = Date.now();
    const sql = this.ctx.storage.sql;
    // Equal rows of one call are different movements: only as many as the
    // mailbox already had are retries
    const stored = new Map<string, number>();
    const seen = new Map<string, number>();
    let pending = this.count("pendiente");
    // In the id, so the app can tell the rows of one call: they are not compared
    const batch = crypto.randomUUID();

    return checked.map((row, index): RowResult => {
      const fila = index + 1;
      if ("errors" in row) return { fila, estado: "error", errores: row.errors };

      const key = keys[index];
      if (!stored.has(key)) {
        const { n } = sql
          .exec<{ n: number }>(
            `SELECT COUNT(*) AS n FROM proposals WHERE same_row = ? AND received_at > ?`,
            key,
            now - REPEAT_WINDOW_MS,
          )
          .one();
        stored.set(key, n);
      }
      const copy = seen.get(key) ?? 0;
      seen.set(key, copy + 1);
      if (!areNew && copy < stored.get(key)!) return { fila, estado: "repetido" };

      if (pending >= MAX_PENDING) {
        const full = `el buzón está lleno (${MAX_PENDING}): hay que abrir la app para recogerlos`;
        return { fila, estado: "error", errores: [full] };
      }
      const id = `${batch}:${fila}`;
      sql.exec(
        `INSERT INTO proposals (id, status, received_at, expires_at, same_row, data)
         VALUES (?, 'pendiente', ?, ?, ?, ?)`,
        id,
        now,
        now + PROPOSAL_TTL_MS,
        key,
        JSON.stringify(row.movement),
      );
      pending += 1;
      const warnings = row.warnings.length > 0 ? { avisos: row.warnings } : {};
      return { fila, estado: "recibido", id, ...warnings };
    });
  }

  /** The oldest first, and the rows of one call in their order */
  private pending(limit: number): Proposal[] {
    return this.ctx.storage.sql
      .exec<{ id: string; received_at: number; expires_at: number; data: string }>(
        `SELECT id, received_at, expires_at, data FROM proposals
         WHERE status = 'pendiente' ORDER BY received_at, rowid LIMIT ?`,
        limit,
      )
      .toArray()
      .map((row) => ({
        id: row.id,
        recibida: iso(row.received_at),
        caduca: iso(row.expires_at),
        movimiento: JSON.parse(row.data) as Movement,
      }));
  }

  private count(status: "pendiente" | "recogida" | "caducada"): number {
    return this.ctx.storage.sql
      .exec<{ n: number }>(`SELECT COUNT(*) AS n FROM proposals WHERE status = ?`, status)
      .one().n;
  }
}
