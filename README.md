# Pontos a conferir nas leis (experimental)

Um laboratório que procura pontos a conferir nas leis de impostos do Brasil: casos em que receber
R$ 0,01 a mais deixa a pessoa com menos dinheiro, artigos que se contradizem, texto que a Justiça já derrubou e
continua na lei, regras que parecem contrariar a Constituição.

A lista está em [LISTA.md](LISTA.md) e na [página](https://orcamento-brasileiro.github.io/pontos-a-conferir-nas-leis/).
Uma vez por dia a rotina busca as leis novas e abre uma issue com o que mudou.

As leis não ficam aqui. Elas estão escritas em Lean em
[legislacao-tributaria-em-lean](https://github.com/orcamento-brasileiro/legislacao-tributaria-em-lean),
e este projeto só as usa como dependência. Nada aqui muda nada lá. Faz parte do
[Orçamento Brasileiro](https://orcamento.com.br).

**Leia com cuidado.** É um teste. Estar na lista não é prova de erro: pode ser escolha de quem fez a lei. O
Lean confere a conta; a leitura do texto é nossa, e nenhum advogado conferiu.

## Como funciona

| Arquivo | O que faz |
|---|---|
| [Pontos/Motor.lean](Pontos/Motor.lean) | o caçador: varre uma regra e acha cada degrau, no centavo |
| [Pontos/Regras.lean](Pontos/Regras.lean) | as regras que ele vigia, uma por linha |
| [tipos.json](tipos.json) | o tipo de cada caso que já estava escrito nas leis (contradição, conflito, brecha...) |
| [releitura.json](releitura.json) | o que a releitura do texto oficial disse de cada caso, e por que alguns saíram da lista |
| [scripts/rotina.py](scripts/rotina.py) | a rodada: busca as leis novas, varre, refaz a lista e diz só o que mudou |

```bash
python3 scripts/rotina.py      # precisa do elan (o instalador do Lean)
lake env lean Testes.lean      # testa o caçador com regras inventadas
```

Para vigiar mais uma regra, acrescente uma linha em `Pontos/Regras.lean`. Quando a rotina avisar de um
achado sem tipo, dê o tipo dele em `tipos.json`.

Achou um engano, ou sabe de um caso que falta? Abra uma issue.

## O que ele ainda não vê

- **Degraus por característica.** Potência, cilindrada, idade do carro, quilowatt-hora. Os que estão
  na lista foram achados lendo a lei, não pelo caçador.
- **Contradição entre artigos.** Também vem da leitura. O caçador só olha contas.
- **Degraus muito pequenos.** Numa herança de R$ 1 milhão, um salto de menos de R$ 16 pode escapar.
- **Projeto de lei antes de ser votado.** A rodada só olha a lei em vigor.
- **Mudança na lei de um estado.** O robô do repositório das leis acompanha só o Congresso. Se um
  estado muda a lei, a lista só fica sabendo quando alguém atualizar o Lean.

## Licença

MIT. Veja [LICENSE](LICENSE).
