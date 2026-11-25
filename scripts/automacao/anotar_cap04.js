const fs = require('node:fs');
const { chromium } = require('playwright');
const originais = 'screenshots/originais';
const anotadas = 'screenshots/anotadas';
const etapas = [
  ['wallace-consulta-resultado', 'Consulta demonstrativa', [35, 560, 411, 43]],
  ['wallace-ocorrencias-tabela', 'Conferência do nome identificado', [519, 714, 173, 103]],
  ['cap04-01-ocorrencias', 'Importação da amostra de ajuste', [31, 402, 416, 105]],
  ['cap04/cap04-02-clima-verificada', 'Quatro camadas climáticas', [490, 247, 655, 189]],
  ['cap04-03-filtragem', 'Distância de filtragem espacial', [32, 399, 415, 91]],
  ['cap04-04-background', 'Polígono e buffer', [34, 490, 411, 151]],
  ['cap04/cap04-05-particoes', 'Quatro blocos espaciais', [35, 378, 410, 45]],
  ['cap04-06-modelos', 'Classes e regularização', [33, 588, 414, 173]],
  ['cap04/cap04-07-mapa', 'Previsão contínua cloglog', [33, 400, 416, 103]],
  ['cap04/cap04-08-curvas-verificada', 'Curva de resposta de BIO1', [34, 398, 413, 49]]
];

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    const page = await browser.newPage();
    for (const [i,[arquivo, rotulo, caixa]] of etapas.entries()) {
      const imagem = fs.readFileSync(`${originais}/${arquivo}.png`).toString('base64');
      const png = await page.evaluate(async ({imagem, rotulo, caixa, i}) => {
        const img = new Image();
        img.src = 'data:image/png;base64,'+imagem;
        await img.decode();
        const c = document.createElement('canvas');
        const faixa = 62;
        c.width = img.width;
        c.height = img.height + faixa;
        const ctx = c.getContext('2d');
        ctx.drawImage(img, 0, faixa);
        ctx.fillStyle = '#153D32';
        ctx.fillRect(0, 0, c.width, faixa);
        ctx.fillStyle = '#FFFFFF';
        ctx.font = 'bold 32px sans-serif';
        ctx.fillText(`${String(i+1).padStart(2,'0')}   ${rotulo}`, 30, 43);
        const [x,y,w,h] = caixa;
        ctx.strokeStyle = '#153D32';
        ctx.lineWidth = 5;
        ctx.strokeRect(x, y+faixa, w, h);
        ctx.beginPath();
        const tx = x+w, ty = y+faixa+h/2;
        ctx.moveTo(tx+46, ty); ctx.lineTo(tx+5, ty);
        ctx.lineTo(tx+19, ty-10); ctx.moveTo(tx+5, ty); ctx.lineTo(tx+19, ty+10);
        ctx.stroke();
        return c.toDataURL('image/png').split(',')[1];
      }, {imagem,rotulo,caixa,i});
      fs.writeFileSync(`${anotadas}/wallace-${String(i+1).padStart(2,'0')}.png`, Buffer.from(png,'base64'));
    }
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
