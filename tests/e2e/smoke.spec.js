const { test, expect } = require("@playwright/test");

test("adds, completes and deletes a todo through the proxy", async ({ page }, testInfo) => {
  const title = `Read CV ${testInfo.project.name} ${Date.now()}`;
  await page.goto("/");

  await page.getByRole("textbox", { name: "New todo" }).fill(title);
  await page.getByRole("button", { name: "Add" }).click();
  const item = page.getByRole("listitem").filter({ hasText: title });
  await expect(item).toBeVisible();

  await item.getByRole("button", { name: "Done" }).click();
  await expect(item.getByRole("button", { name: "Done" })).toHaveCount(0);
  await expect(item).toHaveClass(/done/);

  await item.getByRole("button", { name: "Delete" }).click();
  await expect(item).toHaveCount(0);
  await expect(page.getByRole("alert")).toHaveCount(0);
});

test("shows an error when the API is not reachable (planned failure 6)", async ({ page }) => {
  await page.route("**/api/**", (route) => route.fulfill({ status: 502, body: "Bad Gateway" }));
  await page.goto("/");
  await expect(page.getByRole("alert")).toContainText("Cannot reach the API");
});
