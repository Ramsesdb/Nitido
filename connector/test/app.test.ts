import { runInDurableObject } from "cloudflare:test";
import { exports } from "cloudflare:workers";
import { describe, expect, it } from "vitest";
import { APP_KEY } from "./keys";
import {
  appJson,
  call,
  catalog,
  connect,
  expense,
  mailbox,
  ORIGIN,
  tool,
  uploadCatalog,
} from "./helpers";

const put = (body: unknown) => call("/app/catalogo", { method: "PUT", key: APP_KEY, body });
const collect = (body: unknown) =>
  call("/app/propuestas/recogidas", { method: "POST", key: APP_KEY, body });

async function propose(...rows: Record<string, unknown>[]) {
  const client = await connect();
  await tool(client, "proponer_movimientos", { movimientos: rows });
  await client.close();
}

describe("catalog", () => {
  it("keeps what the app chose to share, and nothing else", async () => {
    const saved = await appJson("/app/catalogo", { method: "PUT", body: catalog });
    expect(saved.ok).toBe(true);
    expect(Date.parse(saved.caduca) - Date.now()).toBeGreaterThan(29 * 86_400_000);
  });

  it.each([
    ["a balance", { cuentas: [{ nombre: "A", moneda: "USD", saldo: 10 }], categorias: [] }],
    ["an extra list", { cuentas: [], categorias: [], saldos: [] }],
    ["no lists", {}],
    ["a repeated name", { cuentas: [{ nombre: "A", moneda: "USD" }, { nombre: "A", moneda: "USD" }], categorias: [] }],
    ["a bad currency", { cuentas: [{ nombre: "A", moneda: "Bs" }], categorias: [] }],
    ["a bad type", { cuentas: [], categorias: [{ nombre: "A", tipo: "E" }] }],
    ["too many", { cuentas: Array.from({ length: 201 }, (_, i) => ({ nombre: `${i}`, moneda: "USD" })), categorias: [] }],
  ])("refuses a catalog with %s", async (_, body) => {
    const response = await put(body);
    expect(response.status).toBe(400);
    expect(await response.json<any>()).toMatchObject({ error: "peticion_invalida" });
    expect((await appJson("/app/estado")).catalogo).toBeNull();
  });

  it("refuses what is not JSON or is too big", async () => {
    expect((await put("{")).status).toBe(400);
    expect((await put("x".repeat(129 * 1024))).status).toBe(413);
    // In chunks, with no Content-Length
    const chunks = new ReadableStream({
      start(controller) {
        for (let i = 0; i < 129; i++) controller.enqueue(new Uint8Array(1024).fill(32));
        controller.close();
      },
    });
    const response = await exports.default.fetch(
      new Request(`${ORIGIN}/app/catalogo`, {
        method: "PUT",
        headers: { Authorization: `Bearer ${APP_KEY}` },
        body: chunks,
      }),
    );
    expect(response.status).toBe(413);
  });
});

describe("proposals", () => {
  it("come in order, in pages, until they are collected", async () => {
    await propose(expense({ importe: 1 }), expense({ importe: 2 }), expense({ importe: 3 }));

    const first = await appJson("/app/propuestas?limite=2");
    expect(first.propuestas.map((p: any) => p.movimiento.importe)).toEqual([1, 2]);
    expect(first.hay_mas).toBe(true);
    const all = await appJson("/app/propuestas");
    expect(all.hay_mas).toBe(false);
    const [{ id, recibida, caduca }] = all.propuestas;
    expect(id).toMatch(/^[0-9a-f-]{36}:1$/);
    expect(Date.parse(caduca) - Date.parse(recibida)).toBe(30 * 86_400_000);

    const ids = first.propuestas.map((p: any) => p.id);
    const done = await appJson("/app/propuestas/recogidas", { method: "POST", body: { ids } });
    expect(done).toEqual({ recogidas: 2, ignoradas: 0 });
    // The same confirmation again, after a lost answer
    const again = await appJson("/app/propuestas/recogidas", {
      method: "POST",
      body: { ids: [...ids, "no-existe"] },
    });
    expect(again).toEqual({ recogidas: 0, ignoradas: 3 });
    const left = await appJson("/app/propuestas");
    expect(left.propuestas.map((p: any) => p.movimiento.importe)).toEqual([3]);
  });

  it("say in their id which ones came in the same call", async () => {
    await propose(expense(), expense({ importe: -1 }), expense());
    await propose(expense({ concepto: "Cena" }));
    // The app takes what comes before the last colon as the block: only rows
    // of different blocks are compared to mark possible duplicates
    const ids: string[] = (await appJson("/app/propuestas")).propuestas.map((p: any) => p.id);
    const [first, second, other] = ids.map((id) => id.slice(0, id.lastIndexOf(":")));
    expect(second).toBe(first);
    expect(other).not.toBe(first);
    expect(ids.map((id) => id.slice(id.lastIndexOf(":") + 1))).toEqual(["1", "3", "1"]);
  });

  it("forget their data once collected", async () => {
    await propose(expense());
    const [{ id }] = (await appJson("/app/propuestas")).propuestas;
    await collect({ ids: [id] });
    const rows = await runInDurableObject(mailbox(), (_, state) =>
      state.storage.sql.exec("SELECT status, data FROM proposals").toArray(),
    );
    expect(rows).toEqual([{ status: "recogida", data: null }]);
  });

  it("refuse bad requests", async () => {
    for (const body of [{}, { ids: [] }, { ids: [1] }, { ids: "a" }, null, "{"]) {
      expect((await collect(body)).status).toBe(400);
    }
    for (const limit of ["0", "501", "a", "1.5"]) {
      const response = await call(`/app/propuestas?limite=${limit}`, { key: APP_KEY });
      expect(response.status).toBe(400);
    }
    expect((await call("/app/nada", { key: APP_KEY })).status).toBe(404);
    expect((await call("/app/constructor", { key: APP_KEY })).status).toBe(404);
    const wrong = await call("/app/estado", { method: "POST", key: APP_KEY });
    expect(wrong.status).toBe(405);
    expect(wrong.headers.get("Allow")).toBe("GET");
  });
});

describe("state and disconnect", () => {
  it("tells the app what is there", async () => {
    expect(await appJson("/app/estado")).toEqual({
      v: 1,
      ia_configurada: true,
      pendientes: 0,
      caducadas: 0,
      catalogo: null,
      ultimo_uso_ia: null,
      caducidad_dias: { propuestas: 30, catalogo: 30 },
    });
    await uploadCatalog();
    await propose(expense());
    const state = await appJson("/app/estado");
    expect(state).toMatchObject({ pendientes: 1, catalogo: { cuentas: 2, categorias: 4 } });
    expect(Date.now() - Date.parse(state.ultimo_uso_ia)).toBeLessThan(10_000);
  });

  it("wipes everything", async () => {
    await uploadCatalog();
    await propose(expense());
    expect(await appJson("/app/buzon", { method: "DELETE" })).toEqual({ ok: true });

    expect(await appJson("/app/estado")).toMatchObject({
      pendientes: 0,
      catalogo: null,
      ultimo_uso_ia: null,
    });
    const left = await runInDurableObject(mailbox(), async (_, state) => ({
      proposals: state.storage.sql.exec("SELECT * FROM proposals").toArray(),
      catalog: state.storage.sql.exec("SELECT * FROM catalog").toArray(),
      alarm: await state.storage.getAlarm(),
    }));
    expect(left).toEqual({ proposals: [], catalog: [], alarm: null });
    // And it keeps working
    await propose(expense());
    expect((await appJson("/app/propuestas")).propuestas).toHaveLength(1);
  });
});
