import { env } from "cloudflare:workers";
import { describe, expect, it } from "vitest";
import worker from "../src/index";
import { appJson, call, connect, expense, ORIGIN, request, tool } from "./helpers";
import { AI_KEY, APP_KEY } from "./keys";

/** The Worker with other secrets */
const callWith = (secrets: Partial<Env>, path: string, key?: string) =>
  worker.fetch(request(path, { key }), { ...env, ...secrets });

const PATHS = ["/mcp", "/app/estado", "/app/propuestas", "/", "/nada"];

describe("keys", () => {
  it.each([
    ["no keys", { CLAVE_IA: undefined, CLAVE_APP: undefined }],
    ["empty keys", { CLAVE_IA: "", CLAVE_APP: "  " }],
    ["short keys", { CLAVE_IA: "1234", CLAVE_APP: "5678" }],
  ])("opens nothing with %s", async (_, secrets) => {
    for (const path of PATHS) {
      for (const key of [undefined, "", "1234", "5678", "undefined", AI_KEY, APP_KEY]) {
        expect((await callWith(secrets, path, key)).status, `${path} ${key}`).toBe(401);
      }
    }
  });

  it("opens nothing without the right key", async () => {
    for (const path of PATHS) {
      for (const key of [undefined, "wrong-key-".repeat(5), AI_KEY.slice(0, -1), `${APP_KEY}0`]) {
        const response = await call(path, { key });
        expect(response.status).toBe(401);
        expect(response.headers.get("WWW-Authenticate")).toBe("Bearer");
        expect(await response.json()).toMatchObject({ error: "no_autorizado" });
      }
    }
    const basic = await call("/mcp", { headers: { Authorization: `Basic ${AI_KEY}` } });
    expect(basic.status).toBe(401);
  });

  it("never lets the AI key read, change or wipe what the app has", async () => {
    const client = await connect();
    await tool(client, "proponer_movimientos", { movimientos: [expense()] });
    for (const [method, path] of [
      ["GET", "/app/estado"],
      ["GET", "/app/propuestas"],
      ["PUT", "/app/catalogo"],
      ["POST", "/app/propuestas/recogidas"],
      ["DELETE", "/app/buzon"],
    ]) {
      expect((await call(path, { method, key: AI_KEY })).status, path).toBe(401);
    }
    expect((await appJson("/app/propuestas")).propuestas).toHaveLength(1);
  });

  it("does not let the app key propose", async () => {
    expect((await call("/mcp", { method: "POST", key: APP_KEY })).status).toBe(401);
  });

  it("closes both sides when the two keys are the same", async () => {
    const same = { CLAVE_IA: APP_KEY, CLAVE_APP: APP_KEY };
    for (const path of ["/mcp", "/app/estado"]) {
      const response = await callWith(same, path, APP_KEY);
      expect(response.status).toBe(401);
      expect(await response.json()).toMatchObject({ error: "claves_iguales" });
    }
    expect((await callWith(same, "/mcp", AI_KEY)).status).toBe(401);
  });

  it("refuses /mcp to a page of another web, even with the key", async () => {
    const ping = (origin?: string) =>
      call("/mcp", {
        method: "POST",
        key: AI_KEY,
        headers: {
          "Content-Type": "application/json",
          Accept: "application/json, text/event-stream",
          ...(origin && { Origin: origin }),
        },
        body: { jsonrpc: "2.0", id: 1, method: "ping" },
      });
    for (const origin of ["https://evil.example", "https://claude.ai.evil.example", "null"]) {
      expect((await ping(origin)).status, origin).toBe(403);
    }
    for (const origin of [undefined, ORIGIN, "https://claude.ai", "https://claude.com"]) {
      expect((await ping(origin)).status, origin).toBe(200);
    }
  });

  it("forgives the line break of a key pasted on a phone", async () => {
    const pasted = { CLAVE_APP: ` ${APP_KEY}\n` };
    expect((await callWith(pasted, "/app/estado", APP_KEY)).status).toBe(200);
    const lower = await call("/app/estado", { headers: { Authorization: `bearer ${APP_KEY}` } });
    expect(lower.status).toBe(200);
  });

  it("answers 404 to the OAuth discovery, so that no client tries OAuth", async () => {
    for (const path of [
      "/.well-known/oauth-protected-resource",
      "/.well-known/oauth-protected-resource/mcp",
      "/.well-known/oauth-authorization-server",
    ]) {
      expect((await call(path)).status).toBe(404);
    }
  });
});
