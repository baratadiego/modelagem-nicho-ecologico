from pathlib import Path
import re
import subprocess
from urllib.parse import unquote, urlsplit
import xml.etree.ElementTree as ET
from zipfile import ZipFile
import posixpath


def verificar_epub(arquivo):
    with ZipFile(arquivo) as epub:
        nomes = set(epub.namelist())
        documentos = {
            nome: ET.fromstring(epub.read(nome))
            for nome in nomes if nome.endswith(".xhtml")
        }
        ancoras = {
            nome: {elemento.get("id") for elemento in doc.iter()}
            for nome, doc in documentos.items()
        }
        figuras = 0
        for nome, doc in documentos.items():
            for elemento in doc.iter():
                if elemento.tag.endswith("}img"):
                    figuras += 1
                    assert elemento.get("alt"), (nome, elemento.attrib)
                for atributo in ("href", "src"):
                    destino = urlsplit(elemento.get(atributo, ""))
                    if destino.scheme or destino.netloc or not (destino.path or destino.fragment):
                        continue
                    alvo = nome
                    if destino.path:
                        alvo = posixpath.normpath(
                            posixpath.join(posixpath.dirname(nome), unquote(destino.path))
                        )
                    assert alvo in nomes, (nome, alvo)
                    if destino.fragment and alvo in ancoras:
                        assert unquote(destino.fragment) in ancoras[alvo], (nome, destino)
        for figura in ("fig-cap02-espacos", "fig-cap02-nichos", "fig-cap04-geotiff"):
            assert any(figura in ids for ids in ancoras.values()), figura
        assert figuras >= 17, figuras
        print(f"EPUB: {len(documentos)} documentos e {figuras} imagens; links e âncoras válidos.")


def verificar_pdf(arquivo):
    corpo = subprocess.check_output(["pdftotext", str(arquivo), "-"], text=True, encoding="utf-8")
    for trecho in ("Espaço ambiental", "Nicho fundamental", "máscara", "Referências"):
        assert trecho in corpo, trecho
    imagens = subprocess.check_output(["pdfimages", "-list", str(arquivo)], text=True)
    assert len(re.findall(r"^\s*\d+\s+\d+\s+image\s", imagens, re.M)) >= 12, imagens
    print("PDF: textos esperados e imagens raster conferidos.")


if __name__ == "__main__":
    epub, = Path("_book").glob("*.epub")
    pdf, = Path("_book").glob("*.pdf")
    verificar_epub(epub)
    verificar_pdf(pdf)
