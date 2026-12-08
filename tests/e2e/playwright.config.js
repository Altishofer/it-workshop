// Runs the API and the three frontend dev servers of one checkpoint, then drives each
// frontend in Chromium. Frontend dependencies must be installed first (npm ci in each).
//   CHECKPOINT=session-07 PYTHON=python3 npx playwright test
const path = require("node:path");
const os = require("node:os");
const { defineConfig } = require("@playwright/test");

const checkpoint = path.resolve(__dirname, "../../checkpoints", process.env.CHECKPOINT ?? "session-06");
const python = process.env.PYTHON ?? "python3";
const database = path.join(os.tmpdir(), `e2e-todos-${process.pid}.db`);

// Test ports differ from the course ports, so a dev server left running does not interfere.
// The API must be on 8000, because that is where the proxies point.
const frontends = [
  { name: "plain", port: 15500, command: "npx vite --strictPort --port 15500" },
  { name: "react", port: 15173, command: "npx vite --strictPort --port 15173" },
  { name: "angular", port: 14200, command: "npx ng serve --port 14200" },
];

module.exports = defineConfig({
  testDir: ".",
  workers: 1,
  timeout: 60_000,
  reporter: "list",
  use: { browserName: "chromium" },
  projects: frontends.map((f) => ({ name: f.name, use: { baseURL: `http://localhost:${f.port}` } })),
  webServer: [
    {
      command: `${python} -m uvicorn app.main:app --port 8000`,
      cwd: checkpoint,
      env: { DATABASE_URL: `sqlite:///${database}` },
      url: "http://localhost:8000/api/health",
      reuseExistingServer: false,
    },
    ...frontends.map((f) => ({
      command: f.command,
      cwd: path.join(checkpoint, `frontend-${f.name}`),
      url: `http://localhost:${f.port}`,
      timeout: 120_000,
      reuseExistingServer: false,
    })),
  ],
});
