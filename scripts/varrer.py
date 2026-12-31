#!/usr/bin/env python3
"""Roda o caçador em todos os grupos de regras ao mesmo tempo e junta em dados/degraus.json."""
import json, pathlib, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

RAIZ = pathlib.Path(__file__).resolve().parent.parent
LEAN = ["lake", "env", "lean", "--run", "Varrer.lean"]


def grupo(nome):
    r = subprocess.run(LEAN + [nome], cwd=RAIZ, capture_output=True, text=True, timeout=600)
    if r.returncode:
        sys.exit(f"o grupo {nome} falhou:\n{r.stderr}{r.stdout[-500:]}")
    return [json.loads(l) for l in r.stdout.splitlines()]


def main():
    r = subprocess.run(["lake", "build"], cwd=RAIZ, capture_output=True, text=True)
    if r.returncode:
        erros = [l for l in r.stdout.splitlines() if "error" in l]
        aqui = any("Pontos/" in l for l in erros)
        sys.exit(("uma regra vigiada mudou de nome ou de forma nas leis; acerte Pontos/Regras.lean:" if aqui
                  else "o repositório das leis não compila nesta versão; o problema é lá, não aqui:") + "\n" + "\n".join(erros[:20]))
    nomes = subprocess.run(LEAN + ["grupos"], cwd=RAIZ, capture_output=True, text=True, check=True).stdout.split()
    with ThreadPoolExecutor(4) as ex:
        partes = dict(zip(nomes + ["fatiar"], ex.map(grupo, nomes + ["fatiar"])))
    fatiar = partes.pop("fatiar")
    manifesto = json.loads((RAIZ / "lake-manifest.json").read_text())
    versao = next(p["rev"] for p in manifesto["packages"] if p["name"] == "legislacao_tributaria")
    regras = sorted((r for p in partes.values() for r in p), key=lambda r: (r["onde"] != "União", r["onde"], r["regra"]))
    saida = {"leis": versao, "regras": regras, "fatiar": sorted(fatiar, key=lambda r: (r["onde"], r["regra"]))}
    (RAIZ / "dados/degraus.json").write_text(json.dumps(saida, ensure_ascii=False, indent=1) + "\n")
    print(f"{len(regras)} regras, {sum(len(r['degraus']) for r in regras)} degraus, {sum(len(r['quedas']) for r in regras)} quedas")


if __name__ == "__main__":
    main()
