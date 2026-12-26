import { runInDurableObject } from "cloudflare:test";
import { describe, expect, it } from "vitest";
import { DAILY_LIMITS } from "../src/limits";
import { APP_KEY } from "./keys";
import { appJson, call, connect, expense, mailbox, tool, travel } from "./helpers";

const use = (kind: keyof typeof DAILY_LIMITS, count: number) =>
  runInDurableObject(mailbox(), (_, state) => {
    state.storage.sql.exec(
      "INSERT OR REPLACE INTO usage (day, kind, count) VALUES (?, ?, ?)",
      new Date().toISOString().slice(0, 10),
      kind,
      count,
    );
  });

describe("daily limits", () => {
  it("stop the calls of the AI until the next day", async () => {
    const client = await connect();
    await use("aiCalls", DAILY_LIMITS.aiCalls - 1);
    expect((await tool(client, "ver_catalogo")).isError).toBe(false);
    for (const name of ["ver_catalogo", "ver_propuestas", "proponer_movimientos"]) {
      const { data, isError } = await tool(client, name, { movimientos: [expense()] });
      expect(isError).toBe(true);
      expect(data).toContain("límite de hoy");
    }
    expect((await appJson("/app/propuestas")).propuestas).toHaveLength(0);

    travel(1);
    expect((await tool(client, "ver_catalogo")).isError).toBe(false);
  });

  it("stop a list that would pass the limit of rows", async () => {
    const client = await connect();
    await use("aiRows", DAILY_LIMITS.aiRows - 1);
    const two = await tool(client, "proponer_movimientos", {
      movimientos: [expense(), expense({ importe: 2 })],
    });
    expect(two.isError).toBe(true);
    const one = await tool(client, "proponer_movimientos", { movimientos: [expense()] });
    expect(one.data.recibidos).toBe(1);
  });

  it("stop the app, but never its disconnection", async () => {
    await use("app", DAILY_LIMITS.app);
    const refused = await call("/app/propuestas", { key: APP_KEY });
    expect(refused.status).toBe(429);
    expect(Number(refused.headers.get("Retry-After"))).toBeGreaterThan(0);
    expect(await refused.json()).toMatchObject({ error: "limite_diario" });
    expect(await appJson("/app/buzon", { method: "DELETE" })).toEqual({ ok: true });
  });

  it("keep at most 500 proposals waiting", async () => {
    const client = await connect();
    let next = 0;
    const many = () => Array.from({ length: 100 }, () => expense({ importe: ++next }));
    for (let i = 0; i < 5; i++) {
      const { data } = await tool(client, "proponer_movimientos", { movimientos: many() });
      expect(data.recibidos).toBe(100);
    }
    const { data } = await tool(client, "proponer_movimientos", { movimientos: [expense()] });
    expect(data.recibidos).toBe(0);
    expect(data.filas[0].errores[0]).toContain("lleno");
  });
});
