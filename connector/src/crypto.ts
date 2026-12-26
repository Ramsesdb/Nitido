const digest = (text: string) => crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));

export async function sha256Hex(text: string): Promise<string> {
  const bytes = new Uint8Array(await digest(text));
  return Array.from(bytes, (byte) => byte.toString(16).padStart(2, "0")).join("");
}

/** Compares two secrets in constant time, whatever their lengths */
export async function sameSecret(a: string, b: string): Promise<boolean> {
  const [x, y] = await Promise.all([digest(a), digest(b)]);
  return crypto.subtle.timingSafeEqual(x, y);
}
