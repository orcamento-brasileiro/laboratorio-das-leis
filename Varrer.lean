import Pontos.Regras

/-! `lake env lean --run Varrer.lean <grupo>` varre um grupo de regras (ou `fatiar`) e escreve um JSON
por linha. `scripts/varrer.py` roda todos os grupos ao mesmo tempo. -/

open Pontos in
def main (args : List String) : IO UInt32 := do
  match args with
  | ["grupos"] => for (g, _) in grupos do IO.println g
                  return 0
  | ["fatiar"] =>
    for r in doacoes do
      let (n, e) := fatia r.f 1000000
      if e > 0 then
        IO.println ("{\"onde\":\"" ++ r.onde ++ "\",\"regra\":\"" ++ r.nome ++ "\",\"modulo\":\"" ++ r.modulo ++
          "\",\"pedacos\":" ++ toString n ++ ",\"de_uma_vez\":" ++ reais (r.f 1000000) ++ ",\"economia\":" ++ reais e ++ "}")
    return 0
  | [nome] =>
    match grupos.lookup nome with
    | some rs => for r in rs do IO.println r.json
                 return 0
    | none => IO.eprintln s!"grupo desconhecido: {nome}"
              return 1
  | _ => IO.eprintln "diga o grupo"
         return 1
