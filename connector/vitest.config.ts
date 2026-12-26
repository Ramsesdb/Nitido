import { cloudflareTest } from "@cloudflare/vitest-plugin";
import { defineConfig } from "vitest/config";
import { AI_KEY, APP_KEY } from "./test/keys.ts";

export default defineConfig({
  plugins: [
    cloudflareTest({
      wrangler: { configPath: "./wrangler.jsonc" },
      miniflare: { bindings: { CLAVE_IA: AI_KEY, CLAVE_APP: APP_KEY } },
    }),
  ],
  test: { setupFiles: ["./test/setup.ts"] },
});
