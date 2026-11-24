const { chromium } = require('playwright');
const fs = require('node:fs/promises');
const path = require('node:path');

const base = process.env.WALLACE_URL || 'http://127.0.0.1:3838';
const dados = 'dados/brutos';
const saida = process.env.CAP04_OUTPUT || 'resultados/cap04-local';
const imagens = process.env.CAP04_SCREENSHOTS || 'screenshots/originais';
const sessao = process.env.CAP04_SESSION;

async function executar() {
  await fs.mkdir(saida, { recursive: true });
  await fs.mkdir(imagens, { recursive: true });
  const navegador = await chromium.launch({ channel: 'chrome', headless: true });
  const pagina = await navegador.newPage({ viewport: { width: 1440, height: 900 } });
  const falhas = [];
  pagina.setDefaultTimeout(45000);
  const el = id => pagina.locator(`[id="${id}"]`);
  const texto = label => pagina.getByText(label, { exact: true }).first();
  const log = () => el('logHeader').innerText();
  const anexar = async (id, files) => {
    await el(id).setInputFiles(files.map(file => path.resolve(dados, file)));
    await el(id + '_progress').getByText('Upload complete', { exact: true }).waitFor();
  };
  const escolher = (grupo, valor) =>
    pagina.locator(`input[name="${grupo}"][value="${valor}"]`).check();
  const selecionar = async (id, valor) => {
    const controle = el(id);
    await controle.waitFor({ state: 'attached' });
    const selectize = await controle.evaluate((node, value) => {
      if (!node.selectize) return false;
      if (!Object.hasOwn(node.selectize.options, value)) {
        throw new Error(`Opção indisponível: ${value}`);
      }
      node.selectize.setValue(value);
      return true;
    }, valor);
    if (!selectize) await controle.selectOption(valor);
  };
  const modulo = async (aba, valor) => {
    await texto(aba).click();
    await pagina.locator(`input[type=radio][value="${valor}"]:visible`).check();
  };
  const capturar = async nome => {
    await pagina.evaluate(() => window.scrollTo(0, 0));
    await pagina.screenshot({ path: path.join(imagens, `cap04-${nome}.png`) });
    await fs.writeFile(path.join(saida, 'wallace-log.txt'), await log());
    console.log(nome);
  };
  const executarBotao = async (id, padrao) => {
    await el(id).click();
    await pagina.waitForFunction(({ source, flags }) => {
      return new RegExp(source, flags).test(document.querySelector('#logHeader')?.innerText || '');
    }, { source: padrao.source, flags: padrao.flags }, { timeout: 120000 });
  };
  const baixar = async (id, nome) => {
    const link = el(id);
    await link.waitFor({ state: 'visible', timeout: 10000 });
    await pagina.waitForFunction(id => document.getElementById(id)?.getAttribute('href')?.includes('/download/'),
      id, { timeout: 10000 }).catch(() => {});
    const href = await link.getAttribute('href');
    if (!href || !href.includes('/download/')) throw new Error(`Link de exportação ausente: ${id}`);
    const response = await pagina.request.get(new URL(href, pagina.url()).href, { timeout: 120000 });
    const tipo = response.headers()['content-type'] || '';
    if (!response.ok() || tipo.includes('text/html')) {
      throw new Error(`Exportação ${id}: HTTP ${response.status()} (${tipo})`);
    }
    await fs.writeFile(path.join(saida, nome), await response.body());
    console.log('Exportado', nome);
  };
  const exportar = async (id, nome) => {
    try {
      await baixar(id, nome);
    } catch (erro) {
      console.error(erro.message);
      falhas.push(erro.message);
    }
  };
  try {
    await pagina.goto(base, { waitUntil: 'domcontentloaded', timeout: 120000 });
    if (sessao) {
      await texto('Load Prior Session').click();
      await el('load_session').setInputFiles(path.resolve(sessao));
      await el('load_session_progress').getByText('Upload complete', { exact: true }).waitFor();
      await el('goLoad_session').click();
      await pagina.locator('.sweet-alert.showSweetAlert').getByText('Session loaded').waitFor();
      await pagina.locator('.sweet-alert.showSweetAlert button.confirm').click();
      await modulo('Process Envs', 'penvs_bgExtent');
      await texto('Map').click();
      await modulo('Partition Occs', 'part_spat');
      await pagina.getByText('Partition Groups', { exact: true }).waitFor();
      await capturar('05-particoes-verificadas');
      return;
    }
    await modulo('Occ Data', 'occs_userOccs');
    await anexar('occs_userOccs-userCSV', ['cap04-ocorrencias-wallace.csv']);
    await executarBotao('occs_userOccs-goUserOccs', /uploaded|valid occurrences|remaining records|unique occurrence/i);
    await capturar('01-ocorrencias');
    await texto('Save').click();
    await exportar('dlOccs', 'ocorrencias-importadas.csv');
    await texto('Map').click();

    await modulo('Env Data', 'envs_userEnvs');
    await el('envs_userEnvs-doBrick').check();
    await anexar('envs_userEnvs-userEnvs', [1, 4, 12, 15].map(n => `wc2.1_10m_bio_${n}.tif`));
    await executarBotao('envs_userEnvs-goUserEnvs', /ready to use/i);
    const avisoClima = pagina.locator('.sweet-alert.showSweetAlert button.confirm');
    if (await avisoClima.isVisible()) {
      await avisoClima.click();
      await pagina.locator('.sweet-overlay').waitFor({ state: 'hidden' });
    }
    await capturar('02-clima');

    await modulo('Process Occs', 'poccs_thinOccs');
    await el('poccs_thinOccs-thinDist').fill('20');
    await executarBotao('poccs_thinOccs-goThinOccs', /Total records thinned/i);
    await capturar('03-filtragem');
    await texto('Save').click();
    await exportar('dlProcOccs', 'ocorrencias-filtradas.csv');
    await texto('Map').click();

    await modulo('Process Envs', 'penvs_bgExtent');
    await escolher('penvs_bgExtent-bgSel', 'minimum convex polygon');
    await el('penvs_bgExtent-bgBuf').fill('1');
    await el('penvs_bgExtent-goBgExt').click();
    await pagina.waitForFunction(() => /polygon|buffered extent/i.test(document.querySelector('#logHeader')?.innerText || ''));
    await el('penvs_bgExtent-bgPtsNum').fill('10000');
    await executarBotao('penvs_bgExtent-goBgMask', /random background points sampled|random background points requested/i);
    await capturar('04-background');
    await texto('Save').click();
    await exportar('dlBgShp', 'area-calibracao.zip');
    await exportar('dlMskEnvs', 'clima-recortado.zip');
    await exportar('dlBgPts', 'background.csv');
    await texto('Map').click();

    await modulo('Partition Occs', 'part_spat');
    await selecionar('part_spat-partitionSpatSel', 'block');
    await executarBotao('part_spat-goPartitionSpat', /partition.*block|block.*partition/i);
    await pagina.getByText('Partition Groups', { exact: true }).waitFor();
    await capturar('05-particoes');
    await texto('Save').click();
    await exportar('dlPart', 'particoes.csv');
    await exportar('save_session', 'sessao-pre-ajuste.rds');
    await texto('Map').click();

    await modulo('Model', 'model_maxent');
    await escolher('model_maxent-algMaxent', 'maxnet');
    await escolher('model_maxent-fcs', 'L');
    await escolher('model_maxent-fcs', 'LQ');
    await el('model_maxent-rmsStep').fill('1');
    await selecionar('model_maxent-categSel', 'NO');
    await selecionar('model_maxent-clamp', 'TRUE');
    await selecionar('model_maxent-parallel', 'FALSE');
    await el('model_maxent-goMaxent').click();
    await texto('Results').click();
    await el('model_maxent-evalTbl').locator('tbody tr').first().waitFor({ timeout: 120000 });
    await capturar('06-modelos');
    await texto('Save').click();
    await exportar('dlEvalTbl', 'avaliacao.csv');
    await exportar('dlEvalTblBins', 'avaliacao-por-bloco.csv');
    await exportar('save_session', 'sessao.rds');
    await texto('Map').click();

    await modulo('Visualize', 'vis_mapPreds');
    const modelo = process.env.CAP04_MODEL || 'fc.L_rm.1';
    await selecionar('curModel', modelo);
    await escolher('vis_mapPreds-maxentPredType', 'cloglog');
    await executarBotao('vis_mapPreds-goMapPreds', /cloglog model prediction plotted/i);
    await pagina.locator('.leaflet-control').getByText('Predicted Suitability', { exact: false }).waitFor();
    await pagina.locator('canvas.leaflet-tile-loaded').first().waitFor();
    await capturar('07-mapa');
    await texto('Save').click();
    await selecionar('predFileType', 'GTiff');
    await exportar('dlPred', 'adequabilidade.tif');
    await texto('Map').click();

    await modulo('Visualize', 'vis_responsePlot');
    await texto('Results').click();
    await el('vis_responsePlot-responsePlot').locator('img').first().waitFor({ timeout: 60000 });
    await capturar('08-curvas');
    await texto('Save').click();
    await exportar('dlRespCurves', 'curvas.zip');

    await modulo('Reproduce', 'rep_markdown');
    await exportar('dlRMD', 'codigo-sessao.Rmd');
    await modulo('Reproduce', 'rep_rmms');
    await exportar('dlRMM', 'metadados.csv');
    if (falhas.length) {
      await fs.writeFile(path.join(saida, 'exportacoes-falhas.txt'), falhas.join('\n') + '\n');
      throw new Error(`${falhas.length} exportação(ões) falharam. Confira exportacoes-falhas.txt.`);
    }
  } catch (erro) {
    console.error(await log().catch(() => 'Log indisponível'));
    await capturar('diagnostico').catch(() => {});
    throw erro;
  } finally {
    await navegador.close();
  }
}

executar().catch(erro => { console.error(erro); process.exitCode = 1; });
