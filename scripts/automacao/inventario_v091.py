"""Inventário editorial dos blocos e imagens ligados no texto Quarto."""
import argparse
import csv
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
METADADOS = ROOT / "dados/metadados"
FENCE = re.compile(r"^```(?:\{)?(\w+)[^\n]*\n(.*?)^```", re.M | re.S)
IMAGE = re.compile(r"!\[([^\n]*)\]\(([^\n()]+)\)(?:\{([^\n]*)\})?")
MODOS = {
    4: ("obtenção autorizada", "Histórico Wallace separado. GBIF e WorldClim para nova execução."),
    6: ("obtenção autorizada", "Consulta GBIF, rgbif ou portal."),
    7: ("obtenção autorizada", "RDS gerado no capítulo 6."),
    8: ("obtenção autorizada", "CSV do capítulo 7 e raster opcional."),
    17: ("condicionada a insumos", "Sequência fictícia 9–14 e distribuição MaxEnt para Java."),
    29: ("condicionada a insumos", "Recortes mensais WorldClim e reconstrução do protocolo v0.8."),
    30: ("condicionada a insumos", "RDS contemporâneo e clima paleoclimático."),
    31: ("condicionada a insumos", "RDS do caso contemporâneo e reconstrução harmonizada."),
    32: ("condicionada a insumos", "Rasters previstos e áreas por célula."),
    33: ("condicionada a insumos", "Rasters previstos, máscaras e limiares de treino."),
    34: ("condicionada a insumos", "Rasters, máscaras e limiares do protocolo paleoclimático."),
    36: ("reprodução histórica parcial", "RDS local da consulta paginada de galo-da-serra."),
    38: ("reprodução histórica parcial", "RDS local de cigano, HydroRIVERS, cartografia e consulta paginada."),
}


def gravar(nome, cabecalho, linhas):
    with (METADADOS / nome).open("w", encoding="utf-8", newline="") as destino:
        writer = csv.writer(destino, lineterminator="\n")
        writer.writerow(cabecalho)
        writer.writerows(linhas)


def classificar_figura(alvo):
    nome = alvo.name
    if "screenshots" in alvo.parts:
        return "esquema metodológico", "captura autêntica"
    if "diagramas" in alvo.parts:
        if nome.startswith("cap02-") or nome == "cap31-suporte.svg":
            return "diagrama conceitual", "esquema hipotético"
        natureza = "síntese de registros históricos" if nome == "cap04-filtros.svg" else "esquema explicativo"
        return "esquema metodológico", natureza
    if nome in {"futuro-tucano.png", "futuro-areas.png", "futuro-acordo.png"}:
        return "resultado científico", "transferência com campos climáticos CMIP6"
    if nome.startswith(("cap04-", "cap07-", "cap08-", "cap20-", "paleoclima-", "revisao-v09-", "caso-")):
        return "resultado científico", "dados ou produtos reais arquivados"
    if nome == "cap30-discordancia.svg":
        return "resultado científico", "síntese dos produtos paleoclimáticos arquivados"
    return "figura didática e exemplo matemático", "exemplo ou simulação didática"

def inventariar(versao):
    atividades, figuras = [], []
    for fonte in sorted((ROOT / "capitulos").glob("*.qmd")):
        texto = fonte.read_text(encoding="utf-8-sig")
        n = int(fonte.name[:2]) if fonte.name[:2].isdigit() else 0
        for bloco in FENCE.finditer(texto):
            linguagem, codigo = bloco.groups()
            modo, nota = MODOS.get(n, ("autocontida", "Arquivos versionados ou produtos didáticos da sequência."))
            if n == 4 and ("install" in codigo or "wallace::" in codigo):
                modo, nota = "condicionada a insumos", "Instalação e versão do Wallace."
            if fonte.name == "futuro-transferencia.qmd":
                modo, nota = "condicionada a insumos", "Pacote contemporâneo autorizado e rasters mensais WorldClim CMIP6."
            if n == 31 and "readRDS" not in codigo:
                nota = "Continua a prática anterior do capítulo."
            linha = texto.count("\n", 0, bloco.start()) + 1
            atividades.append((fonte.name, linha, linguagem, modo, nota))
        for figura in IMAGE.finditer(texto):
            legenda, imagem, attrs = figura.groups()
            alvo = (fonte.parent / imagem).resolve()
            if not alvo.is_file():
                raise FileNotFoundError(f"{fonte.name}: {imagem}")
            alt = re.search(r'fig-alt="([^"]+)"', attrs or "")
            figuras.append((fonte.name, alvo.relative_to(ROOT).as_posix(), legenda, alt.group(1) if alt else "", *classificar_figura(alvo)))
    gravar(f"atividades-{versao}.csv", ["capitulo", "linha", "linguagem", "classe", "dependencia"], atividades)
    gravar(f"figuras-{versao}.csv", ["capitulo", "arquivo", "legenda", "texto_alternativo", "categoria", "natureza"], figuras)
    print(f"{len(atividades)} blocos, {len(figuras)} ocorrências de figuras")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--versao", default="v091", choices=["v091", "v010", "v0101"])
    inventariar(parser.parse_args().versao)
