const fs = require('node:fs');
const pasta = 'figuras/diagramas';
const salvar = (nome, altura, desenho) => fs.writeFileSync(`${pasta}/${nome}.svg`,
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 ${altura}" width="1000" height="${altura}">
  <rect width="100%" height="100%" fill="#F5F4EF"/>
  <g fill="#153D32" font-family="sans-serif">${desenho}</g></svg>\n`);
const texto = (x,y,t,tamanho=29) => `<text x="${x}" y="${y}" text-anchor="middle" font-size="${tamanho}">${t}</text>`;

function fluxo(nome, etapas) {
  const altura = etapas.length * 104 + 24;
  salvar(nome, altura, etapas.map(([titulo, detalhe], i) => {
    const y = 17 + 104 * i;
    const seta = i === etapas.length - 1 ? '' :
      `<path d="M500 ${y+82}v18m-7-7 7 7 7-7" fill="none" stroke="#527966" stroke-width="4"/>`;
    return `<rect x="115" y="${y}" width="770" height="82" rx="10" fill="white" stroke="#527966" stroke-width="2"/>
      ${texto(500,y+34,titulo,30)}${texto(500,y+65,detalhe,23)}${seta}`;
  }).join(''));
}
fluxo('cap01-fluxo', [
  ['1. Formular a pergunta', 'Espécie, recorte, escala e período'],
  ['2. Preparar registros e ambiente', 'Identificação, coordenadas e área acessível'],
  ['3. Ajustar e avaliar', 'Separar dados de treino e teste'],
  ['4. Interpretar e documentar', 'Mapa, incerteza, limites e dados para repetir']
]);
fluxo('cap04-filtros', [
  ['472 registros recebidos', 'Cinco respostas arquivadas da API do GBIF'],
  ['427 registros após filtros locais', '40 chaves diferentes e 5 alertas geográficos'],
  ['348 coordenadas distintas', '79 repetições de coordenadas removidas'],
  ['152 células ocupadas', 'Uma ocorrência por célula do WorldClim'],
  ['119 localidades no modelo', 'Filtragem adicional de 20 km']
]);

salvar('cap02-bam', 620, [
  '<circle cx="389" cy="246" r="175" fill="#B8D6C4" fill-opacity=".68" stroke="#153D32" stroke-width="3"/>',
  '<circle cx="611" cy="246" r="175" fill="#D6C39A" fill-opacity=".68" stroke="#765127" stroke-width="3"/>',
  '<circle cx="500" cy="393" r="175" fill="#9EBACA" fill-opacity=".62" stroke="#315B72" stroke-width="3"/>',
  texto(339,180,'A · condições abióticas',24), texto(660,180,'B · condições bióticas',24),
  texto(503,467,'M · área acessível',26), texto(500,304,'A ∩ B ∩ M',30),
  texto(500,596,'Sobreposição conceitual, sem escala geográfica',24)
].join(''));

fs.writeFileSync('figuras/capa-v031.svg', `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 1120" width="800" height="1120">
  <rect width="800" height="1120" fill="#153D32"/>
  <path d="M0 810 Q185 720 356 825 T800 815 M0 862 Q185 772 356 877 T800 867 M0 914 Q185 824 356 929 T800 919 M0 966 Q185 876 356 981 T800 971" fill="none" stroke="#527966" stroke-width="4"/>
  <path d="M105 87h95" stroke="#D6C39A" stroke-width="6"/>
  <g fill="#F5F4EF" font-family="serif" font-size="66">
    <text x="105" y="257">Modelagem de</text><text x="105" y="338">Nicho Ecológico</text>
    <text x="105" y="419">e Distribuição</text><text x="105" y="500">de Espécies</text>
  </g>
  <g fill="#F5F4EF" font-family="sans-serif" font-size="28">
    <text x="105" y="610">Fundamentos, métodos e aplicações</text>
    <text x="105" y="650">práticas em R, MaxEnt e Wallace</text>
  </g>
  <text x="105" y="1032" fill="#D6C39A" font-family="sans-serif" font-size="25">LAMEN / UNIFAP  ·  Revisão 0.3.1</text>
</svg>\n`);
