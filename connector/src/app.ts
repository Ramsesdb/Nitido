// The API of the app. The contract is in README.md
import { configuredKey } from "./auth";
import { errorJson, json, overLimit, readJson } from "./http";
import { CATALOG_TTL_MS, DAY_MS, MAX_APP_BYTES, MAX_PENDING, PROPOSAL_TTL_MS } from "./limits";
import { mailboxOf } from "./mailbox";
import { checkCatalog } from "./movements";

export const CONTRACT_VERSION = 1;

type Handler = (request: Request, env: Env) => Promise<Response>;

const ROUTES: Record<string, Record<string, Handler>> = {
  "/app/estado": { GET: status },
  "/app/catalogo": { PUT: saveCatalog },
  "/app/propuestas": { GET: pending },
  "/app/propuestas/recogidas": { POST: collect },
  "/app/buzon": { DELETE: wipe },
};

export async function handleApp(request: Request, env: Env): Promise<Response> {
  const { pathname } = new URL(request.url);
  const methods = Object.hasOwn(ROUTES, pathname) ? ROUTES[pathname] : undefined;
  if (!methods) return errorJson(404, "no_existe", "Esa dirección no existe");
  if (!Object.hasOwn(methods, request.method)) {
    return errorJson(405, "metodo_no_permitido", "Método no permitido", undefined, {
      Allow: Object.keys(methods).join(", "),
    });
  }
  return methods[request.method](request, env);
}

async function status(_: Request, env: Env): Promise<Response> {
  const result = await mailboxOf(env).appStatus();
  if ("overLimit" in result) return overLimit();
  const { catalog } = result;
  return json({
    v: CONTRACT_VERSION,
    ia_configurada: configuredKey(env.CLAVE_IA) !== undefined,
    pendientes: result.pending,
    // Lost because the app did not come in time: it has to say so
    caducadas: result.expired,
    catalogo: catalog && {
      actualizado: catalog.updated,
      caduca: catalog.expires,
      cuentas: catalog.catalog.cuentas.length,
      categorias: catalog.catalog.categorias.length,
    },
    ultimo_uso_ia: result.lastAiUse,
    caducidad_dias: {
      propuestas: PROPOSAL_TTL_MS / DAY_MS,
      catalogo: CATALOG_TTL_MS / DAY_MS,
    },
  });
}

async function saveCatalog(request: Request, env: Env): Promise<Response> {
  const body = await readJson(request, MAX_APP_BYTES);
  if ("response" in body) return body.response;
  const checked = checkCatalog(body.value);
  if ("errors" in checked) {
    return errorJson(400, "peticion_invalida", "El catálogo no es válido", checked.errors);
  }
  const result = await mailboxOf(env).saveCatalog(checked.catalog);
  if ("overLimit" in result) return overLimit();
  return json({ ok: true, caduca: result.expires });
}

async function pending(request: Request, env: Env): Promise<Response> {
  const limit = Number(new URL(request.url).searchParams.get("limite") ?? 100);
  if (!Number.isInteger(limit) || limit < 1 || limit > MAX_PENDING) {
    return errorJson(400, "peticion_invalida", `limite debe ir de 1 a ${MAX_PENDING}`);
  }
  const result = await mailboxOf(env).pendingProposals(limit);
  if ("overLimit" in result) return overLimit();
  return json({ propuestas: result.proposals, hay_mas: result.more });
}

async function collect(request: Request, env: Env): Promise<Response> {
  const body = await readJson(request, MAX_APP_BYTES);
  if ("response" in body) return body.response;
  const ids = (body.value as { ids?: unknown } | null)?.ids;
  const valid =
    Array.isArray(ids) &&
    ids.length >= 1 &&
    ids.length <= MAX_PENDING &&
    ids.every((id) => typeof id === "string" && id.length >= 1 && id.length <= 64);
  if (!valid) {
    return errorJson(400, "peticion_invalida", `ids debe ser una lista de 1 a ${MAX_PENDING}`);
  }
  const result = await mailboxOf(env).collect(ids as string[]);
  if ("overLimit" in result) return overLimit();
  return json({ recogidas: result.collected, ignoradas: result.ignored });
}

async function wipe(_: Request, env: Env): Promise<Response> {
  await mailboxOf(env).wipe();
  return json({ ok: true });
}
