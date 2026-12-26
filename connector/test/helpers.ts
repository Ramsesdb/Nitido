import { Client, StreamableHTTPClientTransport } from "@modelcontextprotocol/client";
import { env, exports } from "cloudflare:workers";
import { vi } from "vitest";
import { AI_KEY, APP_KEY } from "./keys";

export const ORIGIN = "https://buzon.test";

export interface CallOptions {
  method?: string;
  key?: string;
  body?: unknown;
  headers?: Record<string, string>;
}

export function request(path: string, { method, key, body, headers }: CallOptions = {}): Request {
  const all = new Headers(headers);
  if (key !== undefined) all.set("Authorization", `Bearer ${key}`);
  return new Request(ORIGIN + path, {
    method: method ?? "GET",
    headers: all,
    body: body === undefined || typeof body === "string" ? body : JSON.stringify(body),
  });
}

/** A request to the Worker, as it arrives from outside */
export const call = (path: string, options?: CallOptions) =>
  exports.default.fetch(request(path, options));

export async function appJson<T = any>(path: string, options: CallOptions = {}): Promise<T> {
  const response = await call(path, { key: APP_KEY, ...options });
  if (!response.ok) throw new Error(`${path}: ${response.status} ${await response.text()}`);
  return response.json<T>();
}

/** The official MCP client, talking to the Worker */
export async function connect(options?: ConstructorParameters<typeof Client>[1]): Promise<Client> {
  const client = new Client({ name: "test", version: "1.0.0" }, options);
  await client.connect(
    new StreamableHTTPClientTransport(new URL(`${ORIGIN}/mcp`), {
      requestInit: { headers: { Authorization: `Bearer ${AI_KEY}` } },
      fetch: (url, init) => exports.default.fetch(new Request(url, init)),
    }),
  );
  return client;
}

/** The answer of a tool: its JSON, or the message of the error */
export async function tool<T = any>(
  client: Client,
  name: string,
  args: Record<string, unknown> = {},
): Promise<{ data: T; isError: boolean }> {
  const result = await client.callTool({ name, arguments: args });
  const [first] = result.content as { type: string; text: string }[];
  let data: any = first.text;
  try {
    data = JSON.parse(first.text);
  } catch {
    // An error message
  }
  return { data, isError: result.isError === true };
}

export const catalog = {
  cuentas: [
    { nombre: "Efectivo USD", moneda: "USD" },
    { nombre: "Banco Bs", moneda: "VES" },
  ],
  categorias: [
    { nombre: "Comida", tipo: "gasto" },
    { nombre: "Café", tipo: "gasto", padre: "Comida" },
    { nombre: "Salario", tipo: "ingreso" },
    { nombre: "Otros", tipo: "ambos" },
  ],
};

export const uploadCatalog = () => appJson("/app/catalogo", { method: "PUT", body: catalog });

export const expense = (extra: Record<string, unknown> = {}) => ({
  tipo: "gasto",
  importe: 12.5,
  moneda: "USD",
  fecha: new Date().toISOString().slice(0, 10),
  concepto: "Almuerzo",
  cuenta: "Efectivo USD",
  categoria: "Comida",
  ...extra,
});

export const mailbox = () => env.BUZON.getByName("buzon");

/** Moves the clock of the tests and of the mailbox. Timers keep working */
export function travel(days: number) {
  const now = Date.now();
  vi.useFakeTimers({ toFake: ["Date"] });
  vi.setSystemTime(now + days * 86_400_000);
}
