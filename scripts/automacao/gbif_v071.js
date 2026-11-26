// Consulta pública delimitada. Mantém todas as respostas com coordenadas fora do Git.
const fs = require('node:fs');
const { spawnSync } = require('node:child_process');
const { setTimeout: esperar } = require('node:timers/promises');
const pasta = '.trabalho-local/caso-v071/gbif';
const consulta = new URLSearchParams({
  taxonKey: '2478774', hasCoordinate: 'true', hasGeospatialIssue: 'false',
  occurrenceStatus: 'PRESENT', year: '2001,2025', coordinateUncertaintyInMeters: '1,5000',
  limit: '300'
});
async function obter() {
  fs.mkdirSync(pasta, {recursive: true});
  for (let offset = 0; ; offset += 300) {
    consulta.set('offset', offset);
    const arquivo = `${pasta}/pagina-${offset}.json`;
    if (!fs.existsSync(arquivo)) {
      const resposta = spawnSync('curl.exe', ['-fsSL', '--max-time', '30',
        'https://api.gbif.org/v1/occurrence/search?' + consulta], {encoding: 'utf8', maxBuffer: 10 << 20});
      if (resposta.status !== 0) throw Error(`Página ${offset}: ${resposta.stderr}`);
      JSON.parse(resposta.stdout);
      fs.writeFileSync(arquivo, resposta.stdout);
      await esperar(1500);
    }
    const dados = JSON.parse(fs.readFileSync(arquivo, 'utf8'));
    console.log(offset, dados.results.length, dados.count, dados.endOfRecords);
    if (dados.endOfRecords) break;
    if (dados.results.length !== 300 || offset + 300 >= Math.min(100000, dados.count)) {
      throw Error(`A paginação terminou de forma inconsistente em ${offset}.`);
    }
  }
}
obter().catch(err => { console.error(err.message); process.exitCode = 1; });
