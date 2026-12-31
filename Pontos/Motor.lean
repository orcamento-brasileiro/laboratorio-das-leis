/-!
# O caçador de degraus

Recebe uma regra (quanto se paga em função de um valor) e procura, centavo a centavo, dois defeitos:

- **degrau:** R$ 0,01 a mais de valor aumenta o que se paga em mais de R$ 0,01. Quem passa do ponto
  fica com menos dinheiro do que quem ficou nele. A **armadilha** diz até onde é preciso subir para
  voltar a ter o mesmo dinheiro;
- **queda:** R$ 0,01 a mais de valor diminui o que se paga em mais de R$ 0,01.

**Como ele acha.** Anda em passos de 0,02% do valor (no mínimo R$ 1) e guarda a maior alíquota que
já viu (`m`). Se num passo o imposto sobe mais do que `m` vezes o passo, há ali dentro um degrau ou
uma alíquota maior; a bisseção acha o centavo e diz qual dos dois é. Comparar com a alíquota, e não
com o tamanho do passo, é o que deixa ver degraus pequenos em valores grandes.

**O que ainda escapa.** Um degrau menor que a folga do passo (a diferença entre a maior alíquota e a
do trecho, vezes 0,02% do valor): numa herança de R$ 1 milhão com alíquotas de até 8%, no máximo
R$ 16. Por isso "nenhum" quer dizer "nenhum acima disso".
-/

namespace Pontos

/-- `n` centavos em reais. -/
def cent (n : Nat) : Rat := (n : Rat) / 100

structure Achado where
  /-- O último centavo antes do salto. -/
  ponto : Nat
  /-- Quanto muda com o centavo seguinte (sempre positivo). -/
  salto : Rat
  /-- Só nos degraus: até onde vai a armadilha. -/
  fim : Nat

/-- O centavo mais íngreme de `[a, b]`, escolhendo sempre a metade em que `g` sobe mais por real. Uma
das metades sobe pelo menos tanto quanto o trecho inteiro, então o centavo também. -/
partial def centavo (g : Nat → Rat) (a b : Nat) : Nat :=
  if b ≤ a + 1 then a
  else
    let c := (a + b) / 2
    let gc := g c
    if (gc - g a) * ((b - c : Nat) : Rat) ≥ (g b - gc) * ((c - a : Nat) : Rat) then centavo g a c
    else centavo g c b

/-- O primeiro centavo acima de `t` em que sobra tanto quanto sobrava em `t`. -/
partial def fimArmadilha (g : Nat → Rat) (t : Nat) : Nat :=
  let sobra n := cent n - g n
  let alvo := sobra t
  let rec dobra (k : Nat) : Nat := if sobra (t + k) ≥ alvo || k > 10 ^ 15 then k else dobra (2 * k)
  let rec bis (a b : Nat) : Nat :=
    if b ≤ a + 1 then b
    else
      let c := (a + b) / 2
      if sobra (t + c) ≥ alvo then bis a c else bis c b
  let k := dobra 1
  t + bis (k / 2) k

/-- Varre `g` (em centavos) de 1 até `ate` e devolve cada salto de mais de R$ 0,01. -/
partial def varre (g : Nat → Rat) (ate : Nat) (armadilha : Bool) : List Achado :=
  let rec anda (x : Nat) (gx m : Rat) (acc : List Achado) : List Achado :=
    if x ≥ ate then acc.reverse
    else
      let y := min ate (x + max 100 (x / 5000))
      let gy := g y
      if gy - gx > m * (cent y - cent x) then
        let t := centavo g x y
        let depois := g (t + 1)
        let salto := depois - g t
        if salto > 1 / 100 then
          anda (t + 1) depois m ({ ponto := t, salto, fim := if armadilha then fimArmadilha g t else t } :: acc)
        else
          -- Não é degrau. Ou a alíquota subiu (guarda a nova e olha o mesmo trecho outra vez), ou é um
          -- arredondamento de centavo (segue adiante).
          let aqui := salto * 100
          let seguinte := (g (t + 2) - depois) * 100
          let maior := max aqui seguinte
          if maior > m && 2 * seguinte ≥ aqui then anda x gx maior acc
          else anda (t + 1) depois m acc
      else anda y gy m acc
  anda 1 (g 1) 0 []

structure Regra where
  /-- "União" ou a sigla do estado. -/
  onde : String
  nome : String
  /-- O módulo da lei, no repositório das leis. -/
  modulo : String
  f : Rat → Rat
  /-- Até quantos reais procurar. -/
  ate : Nat

def Regra.degraus (r : Regra) : List Achado := varre (fun n => r.f (cent n)) (r.ate * 100) true
def Regra.quedas (r : Regra) : List Achado := varre (fun n => - r.f (cent n)) (r.ate * 100) false

/-- O melhor número de pedaços (de 1 a 12) para o valor `x` e quanto ele economiza. -/
def fatia (f : Rat → Rat) (x : Rat) : Nat × Rat :=
  (List.range 12).foldl (fun acc k =>
    let q : Rat := (k + 1 : Nat)
    let e := f x - q * f (x / q)
    if e > acc.2 then (k + 1, e) else acc) (1, 0)

/-! ## Saída em JSON, uma regra por linha -/

/-- Reais arredondados ao centavo, como "1234.56". -/
def reais (q : Rat) : String :=
  let c : Nat := (q.num.toNat * 100 * 2 + q.den) / (2 * q.den)
  let cc := c % 100
  toString (c / 100) ++ "." ++ (if cc < 10 then "0" else "") ++ toString cc

def Achado.json (a : Achado) : String :=
  "{\"em\":" ++ reais (cent a.ponto) ++ ",\"salto\":" ++ reais a.salto ++ ",\"ate\":" ++ reais (cent a.fim) ++ "}"

def Regra.json (r : Regra) : String :=
  let lista (as : List Achado) := "[" ++ ",".intercalate (as.map Achado.json) ++ "]"
  "{\"onde\":\"" ++ r.onde ++ "\",\"regra\":\"" ++ r.nome ++ "\",\"modulo\":\"" ++ r.modulo ++
    "\",\"procurou_ate\":" ++ toString r.ate ++
    ",\"degraus\":" ++ lista r.degraus ++ ",\"quedas\":" ++ lista r.quedas ++ "}"

end Pontos
