---
title: Pontos a conferir nas leis
---

# Pontos a conferir nas leis

**Página experimental.** Um laboratório do [Orçamento Brasileiro](https://orcamento.com.br) que usa o
computador para procurar pontos a conferir nas leis de impostos do Brasil.

**[Ver a lista](LISTA.md)**

## O que entra na lista

- **Um centavo que custa caro.** Em Sergipe, quem herda R$ 215.282,19 e passa a herdar um centavo a
  mais paga R$ 6.458,47 a mais de imposto.
- **A lei não fecha.** Um artigo da lei do Rio diz "4,0% (quatro e meio por cento)". No Tocantins, uma
  doação de R$ 10 mil não é isenta, mas a tabela não tem alíquota para ela.
- **Texto que já caiu.** A Justiça derrubou a regra, mas ela continua no texto oficial.
- **Pode contrariar uma lei maior.** A regra do estado parece bater de frente com a Constituição.

## Leia com cuidado

Estar na lista não é prova de erro: pode ser escolha de quem fez a lei. O computador confere a conta; a
leitura do texto é nossa, e nenhum advogado conferiu. Quem decide se uma lei contraria a Constituição é
a Justiça.

Os 47 casos que pareciam contrariar uma lei maior foram relidos no texto da lei em 31/12/2026. Ficaram
33, com o artigo de cada um; 3 eram texto que não vale mais, e 11
[saíram da lista](LISTA.md#saíram-da-lista-depois-da-releitura), com o motivo.

Achou um engano, ou sabe de um caso que falta?
[Conte aqui](https://github.com/orcamento-brasileiro/pontos-a-conferir-nas-leis/issues).

## Como funciona

As leis estão escritas em Lean, uma linguagem em que o computador confere cada conta, em
[outro projeto](https://github.com/orcamento-brasileiro/legislacao-tributaria-em-lean). Uma vez por
dia, este laboratório busca a versão nova delas, procura de novo e avisa o que mudou nas
[issues](https://github.com/orcamento-brasileiro/pontos-a-conferir-nas-leis/issues).
[Ver o código](https://github.com/orcamento-brasileiro/pontos-a-conferir-nas-leis).
