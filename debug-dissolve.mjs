import { chromium } from 'playwright';

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  const logs = [];
  page.on('console', msg => logs.push(`${msg.type()}: ${msg.text()}`));
  page.on('pageerror', err => logs.push(`PAGEERROR: ${err.message}`));
  await page.goto('http://localhost:8765/dissolve.html?t=4.0');
  await page.waitForTimeout(3000);
  for (const log of logs) {
    console.log(log);
  }
  if (logs.length === 0) {
    console.log('No console output at all.');
  }

  // Also check WebGL context
  const hasCanvas = await page.$('canvas');
  console.log('Has canvas:', !!hasCanvas);

  await browser.close();
})().catch(e => console.error('Fatal:', e.message));
