// The dev server passes every /api request on to the API on port 8000 (a proxy).
// In AWS, CloudFront does the same job: /api/* goes to the API, the rest to this app.
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  server: {
    proxy: { "/api": "http://localhost:8000" },
  },
});
