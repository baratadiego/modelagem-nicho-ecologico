const fs = require('node:fs');
const path = require('node:path');
const { pathToFileURL } = require('node:url');
const { chromium } = require('playwright');

const book = path.resolve(process.argv[2] || '_book');
const output = path.resolve(process.argv[3] || '.trabalho-local/revisao-v091-figuras');
const width = Number(process.argv[4] || 1280);
const html = fs.readdirSync(path.join(book, 'capitulos'))
  .filter(name => name.endsWith('.html')).sort().map(name => path.join('capitulos', name));

async function capture() {
  fs.mkdirSync(output, { recursive: true });
  const browser = await chromium.launch({
    channel: process.env.PLAYWRIGHT_CHROMIUM ? undefined : 'chrome',
    headless: true
  });
  const records = [];
  try {
    const page = await browser.newPage({ viewport: { width, height: 900 } });
    for (const relative of html) {
      await page.goto(pathToFileURL(path.join(book, relative)).href);
      const images = await page.locator('main img').all();
      for (const [i, element] of images.entries()) {
        const data = await element.evaluate(img => ({
          width: img.clientWidth, height: img.clientHeight,
          original: img.naturalWidth, alt: img.alt, source: img.getAttribute('src')
        }));
        if (!data.original || !data.alt.trim()) throw new Error(`${relative}: ${data.source}`);
        const png = `${path.basename(relative, '.html')}-${i + 1}.png`;
        await element.screenshot({ path: path.join(output, png) });
        records.push({ page: relative, png, ...data });
      }
    }
  } finally {
    await browser.close();
  }
  fs.writeFileSync(path.join(output, 'manifesto.json'), JSON.stringify(records, null, 2));
  console.log(`${records.length} figuras capturadas`);
}

capture().catch(error => { console.error(error); process.exitCode = 1; });
