import { sameSecret } from "./crypto";
import { MIN_KEY_LENGTH } from "./limits";

export type Role = "ai" | "app";
export type Access = "ok" | "denied" | "equalKeys";

/** A key that is missing or too short counts as not configured */
export function configuredKey(secret: string | undefined): string | undefined {
  // Pasting on a phone easily adds a line break
  const key = secret?.trim();
  return key && key.length >= MIN_KEY_LENGTH ? key : undefined;
}

/** Each key only opens its own side. With no key configured nothing opens */
export async function checkKey(request: Request, env: Env, role: Role): Promise<Access> {
  const ai = configuredKey(env.CLAVE_IA);
  const app = configuredKey(env.CLAVE_APP);
  const expected = role === "ai" ? ai : app;
  const header = request.headers.get("Authorization") ?? "";
  const presented = /^Bearer\s+(\S+)\s*$/i.exec(header)?.[1];
  if (!expected || !presented || !(await sameSecret(presented, expected))) return "denied";
  // The same key for both would let the AI do what only the app can
  return ai === app ? "equalKeys" : "ok";
}
