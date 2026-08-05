// Screenshot script for Round 24 viewer
import { test, expect } from '@playwright/test';

const BASE_URL = 'http://localhost:8199/viewer.html';

test('screenshot desktop', async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto(BASE_URL);
  await page.waitForTimeout(3000);
  await page.screenshot({ path: 'desktop.png', fullPage: false });
  console.log('Saved desktop.png');
});

test('screenshot mobile', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto(BASE_URL);
  await page.waitForTimeout(3000);
  await page.screenshot({ path: 'mobile.png', fullPage: false });
  console.log('Saved mobile.png');
});
