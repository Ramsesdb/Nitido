import { describe, expect, it, vi } from "vitest";
import { AI_KEY } from "./keys";
import { appJson, call, catalog, connect, expense, tool, uploadCatalog } from "./helpers";

const TOOLS = ["ver_catalogo", "proponer_movimientos", "ver_propuestas"];

const pendingApp = async () => (await appJson("/app/propuestas")).propuestas;

describe("protocol", () => {
  it("lists only the three tools, none to delete, edit or confirm", async () => {
    const client = await connect();
    expect(client.getServerVersion()?.name).toBe("nitido-buzon");
    expect(client.getInstructions()).toContain("Por revisar");

    const { tools } = await client.listTools();
    expect(tools.map((t) => t.name)).toEqual(TOOLS);
    const propose = tools[1];
    const schema = propose.inputSchema as any;
    expect(schema.required).toEqual(["movimientos"]);
    expect(schema.properties.movimientos.maxItems).toBe(100);
    expect(schema.properties.movimientos.items.properties.tipo.enum).toContain("transferencia");
    expect(propose.annotations?.destructiveHint).toBe(false);
    expect(tools[0].annotations?.readOnlyHint).toBe(true);
    await client.close();
  });

  it("tells the AI that the owner has to reject what was proposed wrong", async () => {
    const client = await connect();
    const { tools } = await client.listTools();
    for (const guidance of [client.getInstructions(), tools[1].description]) {
      expect(guidance).toMatch(/no se puede corregir.*rechace la anterior/);
    }
    await client.close();
  });

  it("serves the 2026-07-28 revision too", async () => {
    const client = await connect({ versionNegotiation: { mode: { pin: "2026-07-28" } } });
    expect(client.getNegotiatedProtocolVersion()).toBe("2026-07-28");
    const { tools } = await client.listTools();
    expect(tools.map((t) => t.name)).toEqual(TOOLS);
    await uploadCatalog();
    const { data } = await tool(client, "proponer_movimientos", { movimientos: [expense()] });
    expect(data.recibidos).toBe(1);
    await client.close();
  });

  it("answers a plain 2025 handshake without sessions", async () => {
    const headers = {
      "Content-Type": "application/json",
      Accept: "application/json, text/event-stream",
    };
    const post = (message: unknown) =>
      call("/mcp", { method: "POST", key: AI_KEY, headers, body: message });

    const initialize = await post({
      jsonrpc: "2.0",
      id: 1,
      method: "initialize",
      params: {
        protocolVersion: "2025-06-18",
        capabilities: {},
        clientInfo: { name: "raw", version: "1" },
      },
    });
    expect(initialize.status).toBe(200);
    expect(initialize.headers.get("mcp-session-id")).toBeNull();
    expect(await initialize.text()).toContain('"protocolVersion":"2025-06-18"');

    const ready = await post({ jsonrpc: "2.0", method: "notifications/initialized" });
    expect(ready.status).toBe(202);
    expect((await call("/mcp", { key: AI_KEY })).status).toBe(405);
    expect((await call("/mcp", { method: "DELETE", key: AI_KEY })).status).toBe(405);
  });

  it("refuses a body that is too big before running anything", async () => {
    const response = await call("/mcp", {
      method: "POST",
      key: AI_KEY,
      headers: { "Content-Type": "application/json" },
      body: "x".repeat(300 * 1024),
    });
    expect(response.status).toBe(413);
  });
});

describe("proposing", () => {
  it("reaches the app with the names of the catalog, and only then is collected", async () => {
    await uploadCatalog();
    const client = await connect();

    const shown = await tool(client, "ver_catalogo");
    expect(shown.data.cuentas).toEqual(catalog.cuentas);
    expect(shown.data.categorias[1]).toEqual({ nombre: "Café", tipo: "gasto", padre: "Comida" });
    expect(Date.parse(shown.data.caduca)).toBeGreaterThan(Date.parse(shown.data.actualizado));

    const { data, isError } = await tool(client, "proponer_movimientos", {
      movimientos: [
        expense({ cuenta: "efectivo usd ", categoria: "cafe", nota: "dos\nlíneas" }),
        expense({ importe: -3 }),
        expense({ cuenta: "Cuenta inventada" }),
      ],
    });
    expect(isError).toBe(false);
    expect(data).toMatchObject({ recibidos: 1, repetidos: 0, errores: 2 });
    expect(data.filas.map((f: any) => [f.fila, f.estado])).toEqual([
      [1, "recibido"],
      [2, "error"],
      [3, "error"],
    ]);
    expect(data.filas[1].errores[0]).toContain("importe");
    expect(data.filas[2].errores[0]).toContain("Cuenta inventada");

    const [proposal] = await pendingApp();
    expect(proposal.id).toBe(data.filas[0].id);
    expect(proposal.movimiento).toEqual({
      tipo: "gasto",
      importe: 12.5,
      moneda: "USD",
      fecha: expense().fecha,
      concepto: "Almuerzo",
      cuenta: "Efectivo USD",
      categoria: "Café",
      cuenta_destino: null,
      importe_destino: null,
      nota: "dos líneas",
    });

    const waiting = await tool(client, "ver_propuestas");
    expect(waiting.data.esperando_a_la_app).toBe(1);
    expect(waiting.data.propuestas[0].movimiento.concepto).toBe("Almuerzo");

    await appJson("/app/propuestas/recogidas", { method: "POST", body: { ids: [proposal.id] } });
    const after = await tool(client, "ver_propuestas");
    expect(after.data).toMatchObject({ esperando_a_la_app: 0, recogidas: 1, propuestas: [] });
    await client.close();
  });

  it("accepts transfers and warns about what the app will have to ask", async () => {
    await uploadCatalog();
    const client = await connect();
    const { data } = await tool(client, "proponer_movimientos", {
      movimientos: [
        {
          tipo: "transferencia",
          importe: 10,
          moneda: "USD",
          fecha: expense().fecha,
          cuenta: "Efectivo USD",
          cuenta_destino: "Banco Bs",
        },
      ],
    });
    expect(data.recibidos).toBe(1);
    expect(data.filas[0].avisos).toEqual([
      "las cuentas son de monedas distintas y falta importe_destino",
    ]);
  });

  it("keeps two equal movements, and takes the same list sent again as a retry", async () => {
    const client = await connect();
    const coffee = expense({ importe: 2, concepto: "Café" });
    const first = await tool(client, "proponer_movimientos", { movimientos: [coffee, coffee] });
    expect(first.data.recibidos).toBe(2);
    expect(first.data.notas.join(" ")).toContain("No hay catálogo");

    const retry = await tool(client, "proponer_movimientos", {
      movimientos: [coffee, coffee, expense()],
    });
    expect(retry.data).toMatchObject({ recibidos: 1, repetidos: 2, errores: 0 });
    expect(await pendingApp()).toHaveLength(3);

    // Only the one that was not there yet
    const third = await tool(client, "proponer_movimientos", {
      movimientos: [coffee, coffee, coffee],
    });
    expect(third.data).toMatchObject({ recibidos: 1, repetidos: 2 });

    const asked = await tool(client, "proponer_movimientos", {
      movimientos: [coffee],
      son_nuevos: true,
    });
    expect(asked.data.recibidos).toBe(1);
    expect(await pendingApp()).toHaveLength(5);
  });

  it("does not bring back a collected movement when the AI retries", async () => {
    const client = await connect();
    await tool(client, "proponer_movimientos", { movimientos: [expense()] });
    const [proposal] = await pendingApp();
    await appJson("/app/propuestas/recogidas", { method: "POST", body: { ids: [proposal.id] } });

    const retry = await tool(client, "proponer_movimientos", { movimientos: [expense()] });
    expect(retry.data).toMatchObject({ recibidos: 0, repetidos: 1 });
    expect(await pendingApp()).toHaveLength(0);
  });

  it("stores once two identical calls that arrive at the same time", async () => {
    const client = await connect();
    const rows = [expense(), expense({ importe: 3 })];
    const results = await Promise.all(
      [1, 2].map(() => tool(client, "proponer_movimientos", { movimientos: rows })),
    );
    expect(results.map((r) => r.data.recibidos).sort()).toEqual([0, 2]);
    expect(await pendingApp()).toHaveLength(2);
  });

  it("refuses a son_nuevos that is not true or false, instead of ignoring it", async () => {
    const client = await connect();
    for (const son_nuevos of ["true", 1]) {
      const { data, isError } = await tool(client, "proponer_movimientos", {
        movimientos: [expense()],
        son_nuevos,
      });
      expect(isError).toBe(true);
      expect(data).toContain("son_nuevos debe ser true o false");
    }
    expect(await pendingApp()).toHaveLength(0);
    const empty = await tool(client, "proponer_movimientos", {
      movimientos: [expense()],
      son_nuevos: null,
    });
    expect(empty.data.recibidos).toBe(1);
  });

  it("refuses an empty list and one of more than 100", async () => {
    const client = await connect();
    for (const movimientos of [[], Array.from({ length: 101 }, () => expense()), "gasto"]) {
      const { data, isError } = await tool(client, "proponer_movimientos", { movimientos });
      expect(isError).toBe(true);
      expect(data).toContain("de 1 a 100");
    }
    expect(await pendingApp()).toHaveLength(0);
  });

  it("marks the call as failed when no row is valid", async () => {
    const client = await connect();
    const { data, isError } = await tool(client, "proponer_movimientos", {
      movimientos: [{ tipo: "gasto" }],
    });
    expect(isError).toBe(true);
    expect(data.errores).toBe(1);
  });

  it("writes nothing to the logs", async () => {
    const logs = (["log", "info", "warn", "error", "debug"] as const).map((level) =>
      vi.spyOn(console, level),
    );
    await uploadCatalog();
    const client = await connect();
    await tool(client, "proponer_movimientos", { movimientos: [expense(), {}] });
    await tool(client, "ver_propuestas");
    await pendingApp();
    await client.close();
    for (const log of logs) expect(log).not.toHaveBeenCalled();
  });
});
