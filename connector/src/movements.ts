// The v1 format of the app: what the AI proposes and the catalog of names the app shares
import { DAY_MS, MIN_DATE } from "./limits";

export const MOVEMENT_TYPES = ["gasto", "ingreso", "transferencia"] as const;
export type MovementType = (typeof MOVEMENT_TYPES)[number];

export interface Movement {
  tipo: MovementType;
  importe: number;
  moneda: string;
  fecha: string;
  concepto: string | null;
  cuenta: string | null;
  categoria: string | null;
  cuenta_destino: string | null;
  importe_destino: number | null;
  nota: string | null;
}

export interface CatalogAccount {
  nombre: string;
  moneda: string;
}

export interface CatalogCategory {
  nombre: string;
  tipo: "gasto" | "ingreso" | "ambos";
  padre: string | null;
}

export interface Catalog {
  cuentas: CatalogAccount[];
  categorias: CatalogCategory[];
}

const MOVEMENT_FIELDS: (keyof Movement)[] = [
  "tipo",
  "importe",
  "moneda",
  "fecha",
  "concepto",
  "cuenta",
  "categoria",
  "cuenta_destino",
  "importe_destino",
  "nota",
];

const MAX = { name: 100, concept: 200, note: 500, amount: 1e12, accounts: 200, categories: 500 };

type Record_ = Record<string, unknown>;

const isRecord = (value: unknown): value is Record_ =>
  typeof value === "object" && value !== null && !Array.isArray(value);

/** Comparison key of a name: no accents, no case, single spaces */
export const nameKey = (name: string) =>
  name
    .normalize("NFD")
    .replace(/\p{M}/gu, "")
    .replace(/\s+/g, " ")
    .trim()
    .toLocaleLowerCase("es");

/** The exact name, or the only one that differs in case or accents. Nothing is guessed */
function findByName<T extends { nombre: string }>(list: T[], name: string): T | undefined {
  const exact = list.find((item) => item.nombre === name);
  if (exact) return exact;
  const key = nameKey(name);
  const same = list.filter((item) => nameKey(item.nombre) === key);
  return same.length === 1 ? same[0] : undefined;
}

/** Trimmed text in one line, or null when it is empty or missing */
function optionalText(value: unknown, field: string, max: number, errors: string[]): string | null {
  if (value === undefined || value === null) return null;
  if (typeof value !== "string") {
    errors.push(`${field} debe ser texto o null`);
    return null;
  }
  const text = value
    .replace(/\s+/g, " ")
    .replace(/[\p{Cc}\u202a-\u202e\u2066-\u2069]/gu, "")
    .trim();
  if (text.length > max) errors.push(`${field}: máximo ${max} caracteres`);
  return text || null;
}

function amount(value: unknown, field: string, errors: string[]): number {
  if (typeof value === "number" && value > 0 && value <= MAX.amount) return value;
  errors.push(`${field} debe ser un número mayor que 0, sin comillas ni separador de miles`);
  return 0;
}

/** A currency code, or null when it does not look like one */
function currencyCode(value: unknown): string | null {
  const code = typeof value === "string" ? value.trim().toUpperCase() : "";
  return /^[A-Z]{3,5}$/.test(code) ? code : null;
}

function dateProblem(value: unknown, now: number): string | null {
  if (typeof value !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(value)) {
    return "fecha debe ser AAAA-MM-DD";
  }
  const time = Date.parse(`${value}T00:00:00Z`);
  if (Number.isNaN(time) || new Date(time).toISOString().slice(0, 10) !== value) {
    return `la fecha ${value} no existe`;
  }
  // The latest day that can be today somewhere: UTC+14
  if (value > new Date(now + (14 / 24) * DAY_MS).toISOString().slice(0, 10)) {
    return `la fecha ${value} es futura`;
  }
  if (value < MIN_DATE) return `la fecha ${value} es demasiado antigua`;
  return null;
}

export type Checked =
  | { movement: Movement; warnings: string[] }
  | { errors: string[] };

/**
 * Checks one proposed row. The names that are in the catalog are written as in
 * the catalog and the others are an error. With no catalog they are kept as sent.
 */
export function checkMovement(row: unknown, catalog: Catalog | null, now: number): Checked {
  if (!isRecord(row)) return { errors: ["cada movimiento debe ser un objeto"] };
  const errors: string[] = [];
  const warnings: string[] = [];

  const unknown = Object.keys(row).filter((key) => !MOVEMENT_FIELDS.includes(key as keyof Movement));
  if (unknown.length > 0) errors.push(`campos desconocidos: ${unknown.join(", ")}`);

  const rawType = typeof row.tipo === "string" ? row.tipo.trim().toLowerCase() : "";
  const type = MOVEMENT_TYPES.find((known) => known === rawType);
  if (!type) errors.push(`tipo debe ser ${MOVEMENT_TYPES.join(", ")}`);
  const isTransfer = type === "transferencia";

  const currency = currencyCode(row.moneda);
  if (!currency) errors.push("moneda debe ser un código como USD o VES (bolívares)");

  const movement: Movement = {
    tipo: type ?? "gasto",
    importe: amount(row.importe, "importe", errors),
    moneda: currency ?? "",
    fecha: typeof row.fecha === "string" ? row.fecha : "",
    concepto: optionalText(row.concepto, "concepto", MAX.concept, errors),
    cuenta: optionalText(row.cuenta, "cuenta", MAX.name, errors),
    categoria: optionalText(row.categoria, "categoria", MAX.name, errors),
    cuenta_destino: optionalText(row.cuenta_destino, "cuenta_destino", MAX.name, errors),
    importe_destino:
      row.importe_destino === undefined || row.importe_destino === null
        ? null
        : amount(row.importe_destino, "importe_destino", errors),
    nota: optionalText(row.nota, "nota", MAX.note, errors),
  };

  const badDate = dateProblem(row.fecha, now);
  if (badDate) errors.push(badDate);

  if (isTransfer) {
    if (movement.categoria) errors.push("una transferencia no lleva categoria: pon null");
  } else if (movement.cuenta_destino || movement.importe_destino !== null) {
    errors.push("cuenta_destino e importe_destino solo van en transferencias");
  }

  if (catalog) {
    const account = matchAccount(movement, "cuenta", catalog, errors);
    const target = matchAccount(movement, "cuenta_destino", catalog, errors);
    if (movement.categoria && !isTransfer) {
      const category = findByName(catalog.categorias, movement.categoria);
      if (!category) {
        errors.push(
          `la categoria «${movement.categoria}» no está en el catálogo: usa un nombre exacto de ver_catalogo o null`,
        );
      } else if (category.tipo !== "ambos" && type && category.tipo !== type) {
        errors.push(`la categoria «${category.nombre}» es de ${category.tipo}, no de ${type}`);
      } else {
        movement.categoria = category.nombre;
      }
    }
    if (account && currency && account.moneda !== currency) {
      warnings.push(
        `la moneda (${currency}) no es la de «${account.nombre}» (${account.moneda}): habrá que revisarlo en la app`,
      );
    }
    if (account && target && account.moneda !== target.moneda && movement.importe_destino === null) {
      warnings.push("las cuentas son de monedas distintas y falta importe_destino");
    }
  }

  if (isTransfer) {
    // With a catalog the names are already the exact ones of two accounts
    const same = catalog ? (name: string) => name : nameKey;
    if (!movement.cuenta_destino) {
      warnings.push("sin cuenta_destino: habrá que elegirla en la app");
    } else if (movement.cuenta && same(movement.cuenta) === same(movement.cuenta_destino)) {
      errors.push("cuenta_destino debe ser otra cuenta");
    }
  }

  return errors.length > 0 ? { errors } : { movement, warnings };
}

function matchAccount(
  movement: Movement,
  field: "cuenta" | "cuenta_destino",
  catalog: Catalog,
  errors: string[],
): CatalogAccount | undefined {
  const name = movement[field];
  if (!name) return undefined;
  const account = findByName(catalog.cuentas, name);
  if (account) movement[field] = account.nombre;
  else {
    errors.push(
      `la cuenta «${name}» (${field}) no está en el catálogo: usa un nombre exacto de ver_catalogo o null`,
    );
  }
  return account;
}

/** The text that identifies a row, to recognise the retries of the AI */
export const sameRowKey = (m: Movement) =>
  JSON.stringify([
    m.tipo,
    m.importe,
    m.moneda,
    m.fecha,
    nameKey(m.concepto ?? ""),
    m.cuenta,
    m.categoria,
    m.cuenta_destino,
    m.importe_destino,
    nameKey(m.nota ?? ""),
  ]);

/**
 * Checks the catalog sent by the app. It only accepts the known fields, so that
 * the mailbox never stores more than what the owner chose to share.
 */
export function checkCatalog(input: unknown): { catalog: Catalog } | { errors: string[] } {
  if (!isRecord(input)) return { errors: ["el catálogo debe ser un objeto"] };
  const errors: string[] = [];
  const extra = Object.keys(input).filter((key) => key !== "cuentas" && key !== "categorias");
  if (extra.length > 0) errors.push(`campos desconocidos: ${extra.join(", ")}`);

  const entries = <T>(
    key: "cuentas" | "categorias",
    max: number,
    fields: string[],
    read: (entry: Record_, at: string) => T,
  ): T[] => {
    const list = input[key];
    if (!Array.isArray(list) || list.length > max) {
      errors.push(`${key} debe ser una lista de como máximo ${max}`);
      return [];
    }
    const names = new Set<unknown>();
    return list.map((entry, index) => {
      const at = `${key}[${index}]`;
      if (!isRecord(entry) || Object.keys(entry).some((field) => !fields.includes(field))) {
        errors.push(`${at} debe ser un objeto con: ${fields.join(", ")}`);
        return read({}, at);
      }
      const name = typeof entry.nombre === "string" ? entry.nombre.trim() : "";
      if (!name || name.length > MAX.name) {
        errors.push(`${at}.nombre debe tener de 1 a ${MAX.name} caracteres`);
      } else if (names.has(name)) {
        errors.push(`${at}.nombre está repetido`);
      }
      names.add(name);
      return read({ ...entry, nombre: name }, at);
    });
  };

  const cuentas = entries("cuentas", MAX.accounts, ["nombre", "moneda"], (entry, at) => {
    const currency = currencyCode(entry.moneda);
    if (!currency) errors.push(`${at}.moneda debe ser un código como USD o VES`);
    return { nombre: entry.nombre as string, moneda: currency ?? "" };
  });

  const categorias = entries(
    "categorias",
    MAX.categories,
    ["nombre", "tipo", "padre"],
    (entry, at): CatalogCategory => {
      const type = entry.tipo;
      if (type !== "gasto" && type !== "ingreso" && type !== "ambos") {
        errors.push(`${at}.tipo debe ser gasto, ingreso o ambos`);
      }
      return {
        nombre: entry.nombre as string,
        tipo: type as CatalogCategory["tipo"],
        padre: optionalText(entry.padre, `${at}.padre`, MAX.name, errors),
      };
    },
  );

  return errors.length > 0 ? { errors: errors.slice(0, 20) } : { catalog: { cuentas, categorias } };
}
