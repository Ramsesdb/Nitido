export function json(body: unknown, status = 200, headers: Record<string, string> = {}): Response {
  return Response.json(body, { status, headers: { "Cache-Control": "no-store", ...headers } });
}

export function errorJson(
  status: number,
  error: string,
  mensaje: string,
  detalles?: string[],
  headers?: Record<string, string>,
): Response {
  return json({ error, mensaje, ...(detalles && { detalles }) }, status, headers);
}

export function overLimit(): Response {
  // The limits start again at 00:00 UTC
  const seconds = 86_400 - (Math.floor(Date.now() / 1000) % 86_400);
  return errorJson(429, "limite_diario", "Se alcanzó el límite de hoy", undefined, {
    "Retry-After": String(seconds),
  });
}

/** The JSON body of a request, or the response that refuses it */
export async function readJson(
  request: Request,
  maxBytes: number,
): Promise<{ value: unknown } | { response: Response }> {
  const tooBig = () => ({
    response: errorJson(413, "demasiado_grande", `El máximo es ${maxBytes} bytes`),
  });
  if (Number(request.headers.get("Content-Length")) > maxBytes) return tooBig();
  const body = await request.arrayBuffer();
  if (body.byteLength > maxBytes) return tooBig();
  try {
    return { value: JSON.parse(new TextDecoder().decode(body)) };
  } catch {
    return { response: errorJson(400, "peticion_invalida", "El cuerpo debe ser JSON") };
  }
}
