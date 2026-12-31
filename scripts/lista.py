#!/usr/bin/env python3
"""Gera LISTA.md: junta os degraus do caçador com os casos escritos como teorema nas leis.

O texto de cada caso vem do comentário do teorema, no repositório das leis; aqui só fica o tipo
(tipos.json). Se um caso da lista some da lei, ou aparece um "Achado" sem tipo, o script avisa."""
import json, pathlib, re, sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
LEIS = RAIZ / ".lake/packages/legislacao_tributaria"
SITE = "https://github.com/orcamento-brasileiro/legislacao-tributaria-em-lean/blob"

TIPOS = {
    "contradicao": ("A lei não fecha", "Dois artigos dizem coisas opostas, um caso cabe em duas faixas ou em nenhuma, ou o número não bate com o que está por extenso."),
    "conflito": ("Pode contrariar uma lei maior", "A regra parece bater de frente com a Constituição ou com uma lei nacional. É leitura nossa: quem decide é a Justiça."),
    "texto-morto": ("Texto que não vale mais e continua na lei", "A Justiça ou outra lei já derrubou, mas quem lê o texto oficial ainda encontra."),
    "brecha": ("Dá para pagar menos mudando só a forma", "Dividir em pedaços ou trocar o formato reduz o imposto, com o mesmo dinheiro."),
    "leituras": ("A lei aceita duas leituras", "As duas dão valores diferentes e o texto não diz qual vale."),
    "degrau": ("Degraus em dinheiro, provados", "Um pouco a mais de valor muda a conta de uma vez."),
    "detalhe": ("Degraus por característica", "Uma cilindrada, um ano de idade ou um quilowatt-hora muda a conta de uma vez. Muitos são escolha do legislador, não erro."),
}
# comparações e contas públicas ficam nas leis, não entram na lista; "saiu" é o que não se sustentou na releitura
FORA = {"curiosidade", "contas", "saiu"}

BLOCO = re.compile(r"/--((?:(?!-/).)*)-/\s*(theorem|def|abbrev)\s+([^\s:({\[]+)", re.S)
CARACTERISTICA = re.compile(r"cc$|_cv|_hp|anos|kwh|cilindrada|potencia|luz|moto|frota|veiculo")


def ler_leis():
    achados = {}
    for p in sorted((LEIS / "Legislacao").rglob("*.lean")):
        texto, modulo = p.read_text(), str(p.relative_to(LEIS))
        for m in BLOCO.finditer(texto):
            achados[modulo, m[3]] = {"texto": " ".join(m[1].split()), "linha": texto.count("\n", 0, m.start(2)) + 1}
    return achados


def classificar(leis, tipos):
    """Devolve os casos com tipo, os que sumiram da lei e os "Achado" ainda sem tipo."""
    casos, sumiram, sem_tipo = [], [], []
    for modulo, nomes in tipos.items():
        for nome, tipo in nomes.items():
            if (modulo, nome) not in leis:
                sumiram.append(f"{modulo} · {nome}")
            elif tipo not in FORA:
                casos.append((modulo, nome, tipo))
    for (modulo, nome), a in leis.items():
        if nome in tipos.get(modulo, {}):
            continue
        if re.match(r"degraus?(_|$)", nome):
            casos.append((modulo, nome, "detalhe" if CARACTERISTICA.search(nome) else "degrau"))
        elif "**Achado" in a["texto"]:
            sem_tipo.append(f"{modulo} · {nome}")
    return casos, sumiram, sem_tipo


def limpo(texto):
    """Tira o negrito e a palavra "Achado" do começo; "nossa leitura" fica."""
    t = re.sub(r"^Achado\s*(\(([^)]*)\))?\s*[:.]?\s*", lambda m: f"({m[2]}) " if m[2] else "", texto.replace("**", ""))
    return t[:1].upper() + t[1:]


def relidos(tipos):
    """O que a releitura do texto oficial disse de cada caso (releitura.json): {(modulo, nome): nota}, a
    data, e os que saíram da lista com o motivo. Quem saiu tem de estar como "saiu" em tipos.json."""
    r = json.loads((RAIZ / "releitura.json").read_text())
    casos = {(m, n): v for m, d in r["casos"].items() for n, v in d.items()}
    saiu = {k: v["saiu"] for k, v in casos.items() if isinstance(v, dict)}
    marcados = {(m, n) for m, d in tipos.items() for n, t in d.items() if t == "saiu"}
    if saiu.keys() != marcados:
        sys.exit(f"releitura.json e tipos.json não batem: {sorted(saiu.keys() ^ marcados)}")
    return {k: v for k, v in casos.items() if k not in saiu}, r["data"], saiu


def reais(x):
    return "R$ " + f"{x:,.2f}".replace(",", "_").replace(".", ",").replace("_", ".")


def onde(modulo):
    m = re.search(r"Estados/(\w\w)", modulo)
    return m[1] if m else "União"


def main():
    leis = ler_leis()
    dados = json.loads((RAIZ / "dados/degraus.json").read_text())
    tipos = json.loads((RAIZ / "tipos.json").read_text())
    casos, sumiram, sem_tipo = classificar(leis, tipos)
    notas, data, saiu = relidos(tipos)
    nota = lambda k: f" **Relido em {data}:** {notas[k]}" if k in notas else ""
    versao = dados["leis"]
    link = lambda modulo, linha=None: f"{SITE}/{versao}/{modulo}" + (f"#L{linha}" if linha else "")
    por_tipo = {t: sorted((f for f in casos if f[2] == t), key=lambda f: (onde(f[0]) != "União", f[0], leis[f[0], f[1]]["linha"])) for t in TIPOS}
    regras = dados["regras"]
    n_degraus = sum(len(r["degraus"]) for r in regras)

    o = ["<!-- Gerado por scripts/lista.py. Não edite à mão. -->", "", "# Lista de pontos a conferir", "",
         "**Laboratório.** Nada aqui foi conferido por um advogado, e estar na lista não é prova de erro: pode ser escolha de quem fez a lei. "
         "O Lean confere a conta; a leitura do texto é nossa.", "",
         "| O que é | Quantos |", "|---|---|",
         f"| [Degraus que o caçador achou sozinho](#degraus-que-o-caçador-achou-sozinho) | {n_degraus} em {sum(bool(r['degraus']) for r in regras)} de {len(regras)} regras |"]
    for t, (titulo, _) in TIPOS.items():
        ancora = re.sub(r"[^\w -]", "", titulo.lower()).replace(" ", "-")
        o.append(f"| [{titulo}](#{ancora}) | {len(por_tipo[t])} |")
    o.append(f"| [Saíram da lista depois da releitura](#saíram-da-lista-depois-da-releitura) | {len(saiu)} |")
    if sumiram or sem_tipo:
        o += ["", "## Precisa de atenção", ""]
        o += [f"- sumiu ou mudou de nome na lei: `{s}`" for s in sumiram] + [f"- achado novo, ainda sem tipo: `{s}`" for s in sem_tipo]
    for t in ("contradicao", "conflito", "texto-morto", "brecha", "leituras"):
        titulo, explica = TIPOS[t]
        o += ["", f"## {titulo}", "", explica, ""]
        for modulo, nome, _ in por_tipo[t]:
            a = leis[modulo, nome]
            o.append(f"- **{onde(modulo)}** · {limpo(a['texto'])}{nota((modulo, nome))} [ver na lei]({link(modulo, a['linha'])})")
    o += ["", "## Saíram da lista depois da releitura", "", f"Em {data} relemos o texto oficial, e estes casos não se sustentaram ou uma lei nova os resolveu.", ""]
    for k in sorted(saiu.keys() & leis.keys()):
        o.append(f"- **{onde(k[0])}** · {limpo(leis[k]['texto'])} **Por que saiu:** {saiu[k]} [ver na lei]({link(k[0], leis[k]['linha'])})")
    o += ["", "## Degraus que o caçador achou sozinho", "",
          "Quem passa do ponto por R$ 0,01 paga o salto de uma vez e só volta a ter o mesmo dinheiro no fim da armadilha.", "",
          "| Onde | Regra | Ponto | R$ 0,01 a mais custa | Armadilha até |", "|---|---|---|---|---|"]
    for r in regras:
        for d in r["degraus"]:
            o.append(f"| {r['onde']} | [{r['regra']}]({link(r['modulo'])}) | {reais(d['em'])} | {reais(d['salto'])} | {reais(d['ate'])} |")
    o += ["", "**Quedas** (R$ 0,01 a mais e o imposto cai):", ""]
    o += [f"- {r['onde']}, {r['regra']}: em {reais(d['em'])}, cai {reais(d['salto'])}" for r in regras for d in r["quedas"]]
    o += ["", "**Doar R$ 1 milhão em pedaços.** Só é brecha se a lei não somar as doações; isso é preciso ler em cada estado.", "",
          "| Onde | De uma vez | Em pedaços | Economia |", "|---|---|---|---|"]
    o += [f"| {f['onde']}, {f['regra']} | {reais(f['de_uma_vez'])} | {f['pedacos']} | {reais(f['economia'])} |" for f in dados["fatiar"]]
    for t in ("degrau", "detalhe"):
        titulo, explica = TIPOS[t]
        o += ["", f"## {titulo}", "", explica, ""]
        for modulo, nome, _ in por_tipo[t]:
            a = leis[modulo, nome]
            o.append(f"- **{onde(modulo)}** · {limpo(a['texto'])} [ver na lei]({link(modulo, a['linha'])})")
    (RAIZ / "LISTA.md").write_text("\n".join(o) + "\n")
    indice = {f"{m} · {n}": {"tipo": t, "texto": limpo(leis[m, n]["texto"])} for m, n, t in sorted(casos)}
    (RAIZ / "dados/pontos.json").write_text(json.dumps({"pontos": indice, "sumiram": sumiram, "sem_tipo": sem_tipo}, ensure_ascii=False, indent=1) + "\n")
    print({t: len(v) for t, v in por_tipo.items()}, "| sumiram:", sumiram, "| sem tipo:", sem_tipo)
    return 1 if "--rigido" in sys.argv and (sumiram or sem_tipo) else 0


if __name__ == "__main__":
    sys.exit(main())
