"""Gera o ZIP privado das atividades sem copiar caches ou dados históricos."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parents[2]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("destino", type=Path)
parser.add_argument("--futuro", action="store_true", help="inclui o roteiro da v0.10")
args = parser.parse_args()
destino = args.destino

materiais = [
    "leia-me.md", "DEPENDENCIAS.md",
    "capitulos-10-25/atividade.md", "capitulos-10-25/precipitacao.R",
    "capitulos-29-34/transferencia.R", "capitulos-36-38/fundo.R",
]
if args.futuro:
    materiais.extend(["capitulos-35-40/atividade.md", "capitulos-35-40/transicoes.R"])
percurso = [
    ".Rprofile", "renv.lock", "renv/activate.R",
    "scripts/R/ambiente_v05.R", "scripts/R/modelagem_v06.R", "scripts/R/avaliacao_v07.R",
    "scripts/R/funcoes_didaticas.R", "scripts/R/futuro_v010.R",
    "tests/verificar_v05.R", "tests/verificar_v06.R", "tests/verificar_v07.R",
]
percurso.extend(p.relative_to(ROOT).as_posix() for p in sorted((ROOT / "capitulos").glob("*.qmd"))
                if p.name[:2].isdigit() and 9 <= int(p.name[:2]) <= 26)

if args.futuro:
    percurso.extend(["scripts/R/paleoclima_v08.R", "capitulos/31-novidade-paleoclimatica.qmd"])

destino.parent.mkdir(parents=True, exist_ok=True)
with ZipFile(destino, "w", ZIP_DEFLATED) as pacote:
    for nome in materiais:
        pacote.write(ROOT / "materiais" / nome, nome)
    for nome in percurso:
        pacote.write(ROOT / nome, "percurso-r/" + nome)
with ZipFile(destino) as pacote:
    if pacote.testzip() is not None:
        raise SystemExit("Falha de integridade no ZIP")
    print(f"{len(pacote.namelist())} arquivos em {destino}")
