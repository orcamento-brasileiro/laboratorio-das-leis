import Pontos.Motor

/-! Testes do caçador com regras inventadas, em que se sabe onde está o defeito.
Rode com `lake env lean Testes.lean`: sem erro, passou. -/

open Pontos

def pontos (as : List Achado) : List Nat := as.map (·.ponto)
def g (f : Rat → Rat) : Nat → Rat := fun n => f (cent n)

/-- Faixas sem degrau: 4%, depois 8% só no que passa de R$ 100 mil. -/
def limpa (v : Rat) : Rat := if v ≤ 100000 then 4/100 * v else 4000 + 8/100 * (v - 100000)
#guard pontos (varre (g limpa) 1000000000 true) == []

/-- O mesmo com 8% sobre tudo: um degrau de R$ 4.000 em R$ 100 mil. -/
def sobreTudo (v : Rat) : Rat := if v ≤ 100000 then 4/100 * v else 8/100 * v
#guard pontos (varre (g sobreTudo) 1000000000 true) == [10000000]

/-- Um degrau de só R$ 20 em R$ 411.757,49, como o de Mato Grosso, mas dez vezes menor. -/
def pequeno (v : Rat) : Rat := limpa v + (if v > 41175749/100 then 20 else 0)
#guard pontos (varre (g pequeno) 1000000000 true) == [41175749]

/-- Alíquota que sobe aos poucos, sem salto. -/
def curva (v : Rat) : Rat := if v ≤ 600000 then 0 else if v ≤ 1200000 then (v - 600000) / 6000000 * v else v / 10
#guard pontos (varre (g curva) 200000000 true) == []

/-- Queda: a partir de R$ 50 mil o imposto cai R$ 300. -/
def cai (v : Rat) : Rat := 10/100 * v - (if v > 50000 then 300 else 0)
#guard pontos (varre (fun n => - g cai n) 20000000 false) == [5000000]
#guard pontos (varre (g cai) 20000000 true) == []

-- Armadilha: em `sobreTudo`, quem passa de R$ 100 mil só volta a ter R$ 96 mil em R$ 104.347,83.
#guard (varre (g sobreTudo) 1000000000 true).map (·.fim) == [10434783]
