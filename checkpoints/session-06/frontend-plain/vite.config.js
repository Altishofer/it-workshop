// The dev server passes every /api request on to the API on port 8000 (a proxy).
// The browser then only talks to one address, which Codespaces allows.
import { defineConfig } from "vite";

export default defineConfig({
  server: {
    proxy: { "/api": "http://localhost:8000" },
  },
});
