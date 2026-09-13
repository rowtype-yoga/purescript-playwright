import { test } from "@playwright/test";

export const test_ = name => run => () => {
  test(name, async ({ page }) => {
    await run(page)();
  });
};
