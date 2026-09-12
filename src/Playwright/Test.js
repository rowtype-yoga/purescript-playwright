import { test as register } from '@playwright/test';

export const test = name => run => () => register(name, ({ page }) => run(page)());
