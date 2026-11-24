const { chromium } = require('playwright');
const fs = require('node:fs');
const path = require('node:path');

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    const page = await browser.newPage({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 1 });
    await page.goto(process.env.WALLACE_URL || 'http://127.0.0.1:3838', { waitUntil: 'domcontentloaded' });
    await page.getByText('Occ Data', { exact: true }).first().waitFor();
    const title = await page.title();
    if (!title.includes('Wallace')) throw new Error(`Título inesperado: ${title}`);
    const directory = path.join(process.cwd(), 'screenshots', 'originais');
    fs.mkdirSync(directory, { recursive: true });
    const file = path.join(directory, 'wallace-interface-inicial.png');
    await page.screenshot({ path: file });
    console.log(`Interface verificada: ${title}\nCaptura: ${file}`);
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
