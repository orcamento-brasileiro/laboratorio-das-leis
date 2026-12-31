#!/usr/bin/env python3
"""Diz o que mudou entre duas rodadas, em português simples."""
import json, sys


def reais(x):
    return "R$ " + f"{x:,.2f}".replace(",", "_").replace(".", ",").replace("_", ".")


def saltos(antes, depois, o_que):
    """Compara os degraus (ou quedas) de uma regra. Com o mesmo número deles, os que mudaram andaram de
    lugar (é o que acontece quando a UFESP ou o salário mínimo sobe); se não, um nasceu ou acabou."""
    linhas, um = [], {"degraus": "degrau", "quedas": "queda"}[o_que]
    a, d = antes[o_que], depois[o_que]
    if len(a) == len(d):
        for x, y in zip(a, d):
            if x != y:
                linhas.append(f"{um} mudou: em {reais(x['em'])} custava {reais(x['salto'])}; agora em {reais(y['em'])} custa {reais(y['salto'])}")
        return linhas
    pa, pd = {x["em"]: x for x in a}, {x["em"]: x for x in d}
    linhas += [f"**{um} novo**: em {reais(p)}, R$ 0,01 a mais muda a conta em {reais(pd[p]['salto'])}" for p in sorted(pd.keys() - pa.keys())]
    linhas += [f"{um} acabou: era em {reais(p)} e custava {reais(pa[p]['salto'])}" for p in sorted(pa.keys() - pd.keys())]
    linhas += [f"{um} mudou em {reais(p)}: de {reais(pa[p]['salto'])} para {reais(pd[p]['salto'])}" for p in sorted(pa.keys() & pd.keys()) if pa[p]["salto"] != pd[p]["salto"]]
    return linhas


def comparar(da, dd, fa, fd):
    """`da`, `dd`: degraus.json de antes e de depois; `fa`, `fd`: pontos.json. Devolve as linhas do aviso."""
    chave = lambda r: (r["onde"], r["regra"])
    antes, depois = {chave(r): r for r in da["regras"]}, {chave(r): r for r in dd["regras"]}
    o = []
    for k in sorted(antes.keys() & depois.keys()):
        for q in ("degraus", "quedas"):
            o += [f"{k[0]}, {k[1]}: {l}" for l in saltos(antes[k], depois[k], q)]
    o += [f"{k[0]}, {k[1]}: regra nova na varredura, com {len(depois[k]['degraus'])} degraus" for k in sorted(depois.keys() - antes.keys())]
    o += [f"{k[0]}, {k[1]}: saiu da varredura" for k in sorted(antes.keys() - depois.keys())]
    a, d = fa["pontos"], fd["pontos"]
    o += [f"**caso novo** ({d[k]['tipo']}) em `{k}`: {d[k]['texto']}" for k in sorted(d.keys() - a.keys())]
    o += [f"caso saiu da lista: `{k}`: {a[k]['texto']}" for k in sorted(a.keys() - d.keys())]
    o += [f"o texto do caso mudou, conferir: `{k}`: {d[k]['texto']}" for k in sorted(a.keys() & d.keys()) if a[k]["texto"] != d[k]["texto"]]
    o += [f"achado novo, ainda sem tipo: `{k}`" for k in fd["sem_tipo"] if k not in fa["sem_tipo"]]
    return o


if __name__ == "__main__":
    print("\n".join("- " + l for l in comparar(*(json.load(open(p)) for p in sys.argv[1:5]))) or "nada mudou")
