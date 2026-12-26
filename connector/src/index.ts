// Nitido mailbox: the AI proposes movements (/mcp) and the app collects them
// (/app). See README.md.
import { handleApp } from "./app";
import { checkKey } from "./auth";
import { errorJson } from "./http";
import { handleMcp } from "./mcp";

export { Mailbox } from "./mailbox";

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    try {
      return await route(request, env);
    } catch (error) {
      // Only the name: the message could carry data of the request
      console.error("internal error", error instanceof Error ? error.name : typeof error);
      return errorJson(500, "error_interno", "Algo falló en el buzón. Vuelve a intentarlo.");
    }
  },
} satisfies ExportedHandler<Env>;

async function route(request: Request, env: Env): Promise<Response> {
  const { pathname } = new URL(request.url);
  // There is no OAuth: a 404 tells the MCP clients not to look for it
  if (pathname.startsWith("/.well-known/")) {
    return errorJson(404, "no_existe", "Esa dirección no existe");
  }

  const isApp = pathname === "/app" || pathname.startsWith("/app/");
  const access = await checkKey(request, env, isApp ? "app" : "ai");
  if (access === "equalKeys") {
    return errorJson(401, "claves_iguales", "CLAVE_IA y CLAVE_APP deben ser distintas");
  }
  if (access === "denied") {
    return errorJson(401, "no_autorizado", "Falta la clave o no es correcta", undefined, {
      "WWW-Authenticate": "Bearer",
    });
  }

  if (isApp) return handleApp(request, env);
  if (pathname === "/mcp") return handleMcp(request, env);
  return errorJson(404, "no_existe", "Esa dirección no existe");
}
