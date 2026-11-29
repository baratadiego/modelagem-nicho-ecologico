const { chromium } = require('playwright');
const fs = require('node:fs');
const path = require('node:path');
const { pathToFileURL, fileURLToPath } = require('node:url');

const chapters = [
  '01-introducao', '02-nicho', '03-planejamento', '04-primeiro-modelo',
  '05-bases-biodiversidade', '06-obtencao-registros', '07-limpeza-registros', '08-vies-amostral',
  '09-bases-ambientais', '10-variaveis-bioclimaticas', '11-processamento-rasters',
  '12-area-acessivel', '13-selecao-variaveis', '14-background-pseudoausencias',
  '15-algoritmos', '16-entendendo-maxent', '17-maxent-java',
  '18-maxnet-r', '19-complexidade', '20-predicoes',
  '21-avaliacao', '22-metricas', '23-validacao-espacial',
  '24-enmeval', '25-limiares', '26-incerteza',
  '27-fundamentos-paleoclimaticos', '28-bases-paleoclimaticas', '29-harmonizacao-paleoclimatica',
  '30-transferencia-temporal', '31-novidade-paleoclimatica', '32-adequabilidade-no-passado',
  '33-estabilidade-e-refugios', '34-incerteza-paleoclimatica',
  'futuro-respostas', 'futuro-cmip6', 'futuro-insumos', 'futuro-transferencia', 'futuro-mudancas', 'futuro-conservacao',
  '35-caso-ramphastos', '36-caso-rupicola', '37-caso-harpia',
  '38-caso-hoazin', '39-caso-tyrannus', '40-sintese-casos'
];
const parts = ['parte-01-primeiros-passos', 'parte-02-dados-ocorrencia', 'parte-03-ambiente-calibracao',
  'parte-04-modelagem-maxent', 'parte-05-avaliacao-interpretacao', 'parte-06-modelagem-paleoclimatica',
  'parte-07-mudancas-futuras', 'parte-08-estudos-caso'];
const pages = ['index.html', 'expediente.html', 'reproducibilidade.html', 'glossario.html',
  ...parts.map(name => `capitulos/${name}.html`), ...chapters.map(name => `capitulos/${name}.html`),
  'capitulos/caso-ramphastos.html', 'capitulos/caso-ampliado-ramphastos.html', 'capitulos/apendice-pacotes-r.html', 'referencias.html'];
function rgb(s) { return (s.match(/[\d.]+/g) || []).slice(0,3).map(Number); }
function luminance(color) {
  const [r,g,b] = rgb(color).map(v => { v /= 255; return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4; });
  return 0.2126*r + 0.7152*g + 0.0722*b;
}
function contrast(a,b) { const x=luminance(a), y=luminance(b); return (Math.max(x,y)+0.05)/(Math.min(x,y)+0.05); }

(async () => {
  const browser = await chromium.launch({ channel: process.env.PLAYWRIGHT_CHROMIUM ? undefined : 'chrome', headless: true });
  const errors = [];
  try {
    const page = await browser.newPage({viewport:{width:1440,height:900}});
    for (const relative of pages) {
      const file = path.join(process.cwd(), '_book', relative);
      if (!fs.existsSync(file)) { errors.push(`Página ausente: ${relative}`); continue; }
      await page.goto(pathToFileURL(file).href);
      const info = await page.evaluate(() => {
        const s = selector => { const el=document.querySelector(selector); return el ? getComputedStyle(el).color : null; };
        return {title:document.title, body:getComputedStyle(document.body).color, background:getComputedStyle(document.body).backgroundColor, heading:s('h1'), link:s('main a[href]') || s('a[href]'), number:document.querySelector("main h1 .chapter-number")?.textContent.trim(), refs:document.querySelectorAll('.csl-entry').length,
          images:[...document.querySelectorAll('main img')].map(img=>({src:img.src, loaded:img.complete && img.naturalWidth>0, alt:img.alt.trim()})),
          badCrossrefs:[...document.querySelectorAll('a.quarto-xref[href^="#"]')].filter(a=>!document.getElementById(decodeURIComponent(a.hash.slice(1)))).map(a=>a.hash),
          links:[...document.querySelectorAll('a[href]')].map(a=>a.href).filter(h=>h.startsWith('file:'))};
      });
      const position = chapters.indexOf(path.basename(relative, '.html'));
      if (position >= 0 && info.number !== String(position + 1)) {
        errors.push(`${relative}: número do capítulo ${info.number}, esperado ${position + 1}`);
      }
      for (const [name, color] of [['texto',info.body],['título',info.heading],['link',info.link]]) {
        if (color && contrast(color,info.background) < 4.5) errors.push(`${relative}: contraste de ${name} ${contrast(color,info.background).toFixed(2)}:1`);
      }
      for (const href of info.links) {
        const u = new URL(href);
        const target = fileURLToPath(u);
        if (!fs.existsSync(target)) errors.push(`${relative}: link interno ausente: ${href}`);
        if (u.hash && target.endsWith('.html') && fs.existsSync(target)) {
          const id = decodeURIComponent(u.hash.slice(1));
          if (!fs.readFileSync(target, 'utf8').includes(`id="${id}"`)) {
            errors.push(`${relative}: âncora ausente em ${path.basename(target)}: ${id}`);
          }
        }
      }
      for (const {src, loaded, alt} of info.images) {
        if (!loaded || !alt) errors.push(`${relative}: imagem sem carregamento ou descrição: ${src}`);
      }
      for (const hash of info.badCrossrefs) errors.push(`${relative}: figura ou tabela ausente: ${hash}`);
      console.log(`${relative}: ${info.title}; links internos ${info.links.length}; contraste texto ${contrast(info.body,info.background).toFixed(2)}:1`);
      if (relative === 'referencias.html' && info.refs < 36) errors.push(`Referências renderizadas: ${info.refs}, esperado pelo menos 36`);
      if (/^capitulos\/caso-(?:ampliado-)?ramphastos\.html$/.test(relative) && info.images.length !== 3) {
        errors.push(`${relative} deve exibir as três figuras científicas.`);
      }
      const paleo = relative.match(/^capitulos\/(31|32|33|34)-/);
      if (paleo) {
        const esperadas = {31: [3, 5], 32: [1], 33: [2, 6], 34: [4]}[paleo[1]];
        for (const figura of esperadas) {
          if (!info.images.some(img => img.src.endsWith(`/paleoclima-v08-fig${figura}.png`))) {
            errors.push(`${relative}: falta a figura paleoclimática ${figura}`);
          }
        }
      }
      const caso = relative.match(/^capitulos\/(35|36|37|38|39)-/);
      if (caso) {
        const figuras = {
          35: 'paleoclima-v08-fig6', 36: 'revisao-v09-rupicola',
          37: 'revisao-v09-harpia', 38: 'revisao-v09-hoazin', 39: 'revisao-v09-tyrannus'
        };
        if (!info.images.some(img => img.src.endsWith(`/${figuras[caso[1]]}.png`))) {
          errors.push(`${relative}: falta a figura do estudo de caso`);
        }
      }
    }
    const mobile = await browser.newPage({ viewport: { width: 390, height: 844 }, isMobile: true });
    for (const relative of pages) {
      const file = path.join(process.cwd(), '_book', relative);
      if (!fs.existsSync(file)) continue;
      await mobile.goto(pathToFileURL(file).href);
      const overflow = await mobile.evaluate(() =>
        document.documentElement.scrollWidth - document.documentElement.clientWidth);
      if (/^capitulos\/(22|30)-/.test(relative)) {
        const fora = await mobile.locator('main figure img, main table, main div.sourceCode').evaluateAll(els =>
          els.filter(el => {
            const r = el.getBoundingClientRect();
            return r.width === 0 || r.left < -2 || r.right > document.documentElement.clientWidth + 2
              || getComputedStyle(el).visibility !== 'visible'
              || (el.tagName === 'TABLE' && el.scrollWidth > el.clientWidth + 2);
          }).map(el => el.tagName));
        if (fora.length) errors.push(`${relative}: elementos ilegíveis ou fora da tela: ${fora.join(', ')}`);
      }
      if (overflow > 2) {
        const salientes = await mobile.evaluate(() => {
          const largura = document.documentElement.clientWidth;
          return [...document.body.querySelectorAll('*')]
            .filter(el => el.getBoundingClientRect().right > largura + 2)
            .map(el => `${el.tagName}${el.id ? '#' + el.id : ''}`)
            .slice(0, 12);
        });
        errors.push(`${relative}: rolagem horizontal a 390 px (${overflow}px), elementos: ${salientes.join(', ')}`);
      }
    }
    // Os controles usam apenas o script local. As contas também ficam no texto.
    const assert = require('node:assert/strict');
    const exemplos = [
      ['16-entendendo-maxent', 'Coeficiente: 1,7918', [60, 60], 'Coeficiente: 0', 'coeficiente vale zero'],
      ['22-metricas', 'AUC: 0,625', [.3, .81], 'Omissão: 2/2', '0,875'],
      ['29-harmonizacao-paleoclimatica', '88 mm', [80, 0, 110], 'Harmonização indisponível', '176 mm']
    ];
    await mobile.route(/^https?:/, route => route.abort());
    const staticPage = await browser.newPage({ javaScriptEnabled: false });
    for (const [chapter, initial, values, changed, staticText] of exemplos) {
      const url = pathToFileURL(path.resolve('_book', 'capitulos', chapter + '.html')).href;
      await mobile.goto(url);
      const output = mobile.locator('.laboratorio-conceitual output');
      await output.waitFor();
      assert.ok((await output.innerText()).includes(initial), chapter);
      const controls = mobile.locator('.laboratorio-conceitual input');
      assert.deepEqual(await controls.evaluateAll(inputs => inputs.map(input => input.labels.length)),
        values.map(() => 1));
      for (const [i, value] of values.entries()) await controls.nth(i).fill(String(value));
      assert.ok((await output.innerText()).includes(changed), chapter);
      await controls.first().fill('');
      assert.match(await output.innerText(), /Preencha os campos/);
      await mobile.emulateMedia({ media: 'print' });
      assert.equal(await output.isVisible(), false);
      await mobile.emulateMedia({ media: 'screen' });
      await staticPage.goto(url);
      assert.equal(await staticPage.locator('.laboratorio-conceitual input').count(), 0);
      assert.ok((await staticPage.locator('main').innerText()).includes(staticText), chapter);
    }
    await mobile.goto(pathToFileURL(path.resolve('_book/capitulos/16-entendendo-maxent.html')).href);
    const bars = mobile.locator('.barra-maxent');
    assert.deepEqual(await bars.evaluateAll(items => items.map(item => item.dataset.quente)), ['20', '60']);
    await mobile.locator('.laboratorio-conceitual input').first().fill('60');
    assert.deepEqual(await bars.evaluateAll(items => items.map(item => item.dataset.quente)), ['60', '60']);

    const thresholdUrl = pathToFileURL(path.resolve('_book/capitulos/25-limiares.html')).href;
    await mobile.goto(thresholdUrl);
    const continuous = mobile.locator('#grade-adequabilidade table');
    const before = await continuous.innerText();
    const counts = mobile.locator('.laboratorio-conceitual output');
    const threshold = mobile.getByRole('spinbutton', { name: 'Limiar', exact: true });
    assert.match(await counts.innerText(), /3\/5/);
    await threshold.press('ArrowUp');
    assert.equal(await threshold.inputValue(), '0.51');
    assert.match(await counts.innerText(), /2\/5/);
    for (const [value, expected] of [['0', '5/5'], ['0.75', '2/5'], ['1', '0/5']]) {
      await threshold.fill(value);
      assert.match(await counts.innerText(), new RegExp('^' + expected));
      assert.equal(await mobile.locator('.grade-limiar [data-classe=nodata]').innerText(), 'NoData');
    }
    assert.equal(await continuous.innerText(), before);
    await staticPage.goto(thresholdUrl);
    assert.equal(await staticPage.locator('.grade-limiar').count(), 0);
    assert.match(await staticPage.locator('main').innerText(), /três das cinco/);
    await staticPage.close();
    await mobile.close();
  } finally { await browser.close(); }
  if (errors.length) { console.error(errors.join('\n')); process.exitCode=1; }
})().catch(e => { console.error(e); process.exitCode=1; });
