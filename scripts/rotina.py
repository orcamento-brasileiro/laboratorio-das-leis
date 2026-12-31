#!/usr/bin/env python3
"""A rodada periódica: busca a versão nova das leis, varre de novo e diz só o que mudou.

  python3 scripts/rotina.py                  busca as leis novas; se nada mudou nelas, para
  python3 scripts/rotina.py --sem-buscar     refaz tudo com a versão que já está aqui"""
import json, pathlib, subprocess, sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(RAIZ / "scripts"))
import comparar, lista, varrer

DEGRAUS, PONTOS = RAIZ / "dados/degraus.json", RAIZ / "dados/pontos.json"
MUDANCAS = RAIZ / "dados/mudancas.md"  # só existe quando algum caso mudou; vira a issue do dia


def versao():
    pacotes = json.loads((RAIZ / "lake-manifest.json").read_text())["packages"]
    return next(p["rev"] for p in pacotes if p["name"] == "legislacao_tributaria")


def main():
    MUDANCAS.unlink(missing_ok=True)
    da, fa = json.loads(DEGRAUS.read_text()), json.loads(PONTOS.read_text())
    if "--sem-buscar" not in sys.argv:
        subprocess.run(["lake", "update"], cwd=RAIZ, check=True, capture_output=True)
        if versao() == da["leis"]:
            print("As leis não mudaram desde a última rodada.")
            return
    varrer.main()
    lista.main()
    dd, fd = json.loads(DEGRAUS.read_text()), json.loads(PONTOS.read_text())
    linhas = comparar.comparar(da, dd, fa, fd)
    if not linhas:
        print("As leis mudaram, mas nenhum caso da lista mudou.")
        return
    site = "https://github.com/orcamento-brasileiro/legislacao-tributaria-em-lean/compare"
    texto = f"[O que mudou nas leis]({site}/{da['leis'][:8]}...{dd['leis'][:8]})\n\n" + "\n".join("- " + l for l in linhas) + "\n"
    MUDANCAS.write_text(texto)
    print("\n" + texto)


if __name__ == "__main__":
    main()
