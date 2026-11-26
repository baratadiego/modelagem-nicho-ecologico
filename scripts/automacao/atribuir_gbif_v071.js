const fs = require('node:fs');
const { spawnSync } = require('node:child_process');
const { setTimeout: esperar } = require('node:timers/promises');
const dir = '.trabalho-local/caso-v071/gbif-conjuntos';
const destino = 'resultados/caso-v071';
const fontes = fs.readFileSync(`${destino}/gbif-fontes.csv`, 'utf8');
const chaves = [...new Set([...fontes.matchAll(/^"([0-9a-f-]{36})",/gm)].map(m => m[1]))].sort();
const csv = x => '"' + String(x ?? '').replace(/\s+/g, ' ').replaceAll('"', '""') + '"';
async function executar() {
  fs.mkdirSync(dir, {recursive: true});
  const linhas = [['datasetKey', 'titulo', 'publicador_url', 'doi_conjunto', 'citacao_declarada']];
  for (const chave of chaves) {
    const arquivo = `${dir}/${chave}.json`;
    if (!fs.existsSync(arquivo)) {
      const r = spawnSync('curl.exe', ['-fsSL', '--retry', '2', '--max-time', '20',
        `https://api.gbif.org/v1/dataset/${chave}`], {encoding: 'utf8'});
      if (r.status !== 0) throw Error(`Conjunto ${chave}: ${r.stderr}`);
      JSON.parse(r.stdout);
      fs.writeFileSync(arquivo, r.stdout);
      await esperar(150);
    }
    const d = JSON.parse(fs.readFileSync(arquivo, 'utf8'));
    linhas.push([chave, d.title, d.publishingOrganizationKey ?
      `https://www.gbif.org/publisher/${d.publishingOrganizationKey}` : '', d.doi, d.citation?.text]);
  }
  fs.writeFileSync(`${destino}/gbif-atribuicoes.csv`, linhas.map(l => l.map(csv).join(',')).join('\n') + '\n');
  console.log(`${chaves.length} conjuntos documentados`);
}
executar().catch(err => { console.error(err.message); process.exitCode = 1; });
