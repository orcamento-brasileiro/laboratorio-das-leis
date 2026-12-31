import Legislacao
import Furos.Motor

/-!
# As regras que o caçador varre

Cada linha aponta para a função do repositório das leis; a regra não é copiada. Se a lei mudar lá, a
varredura muda aqui. Regra nova para vigiar: acrescente uma linha.

Nos estados que olham o monte inteiro (AP, DF, PI, TO e o AM numa das leituras), a varredura supõe um
herdeiro só.
-/

namespace Furos

def uniao : List Regra := [
  ⟨"União", "IR do mês, com o desconto simplificado", "Legislacao/ImpostoRenda.lean", fun r => ImpostoRenda.devido r ImpostoRenda.simplificado, 60000⟩,
  ⟨"União", "IR do ano, declaração simplificada", "Legislacao/DeclaracaoAnual.lean", DeclaracaoAnual.simplificada, 600000⟩,
  ⟨"União", "Retenção sobre dividendos do mês", "Legislacao/Dividendos.lean", Dividendos.retencaoMensal, 1000000⟩,
  ⟨"União", "IR sobre ganho de capital", "Legislacao/Investimentos.lean", Investimentos.ganhoCapital, 50000000⟩,
  ⟨"União", "IR da venda de ações no mês, com lucro de 25% do preço", "Legislacao/Investimentos.lean", fun v => Investimentos.acoes false v (v / 4), 100000⟩,
  ⟨"União", "IR da venda do único imóvel, com lucro de metade do preço", "Legislacao/Investimentos.lean", fun p => Investimentos.vendaDeBem true p (p / 2), 2000000⟩,
  ⟨"União", "IOF do VGBL (aporte no ano)", "Legislacao/Iof.lean", Iof.iofVgbl, 5000000⟩,
  ⟨"União", "IOF do empréstimo de um ano a empresa do Simples", "Legislacao/Iof.lean", fun v => Iof.iof (Iof.diariaSimples v) [(v, 365)], 200000⟩,
  ⟨"União", "IRPJ e CSLL no lucro real (lucro do ano)", "Legislacao/LucroEmpresas.lean", LucroEmpresas.real, 5000000⟩,
  ⟨"União", "IRPJ e CSLL no lucro presumido, serviço (receita do ano)", "Legislacao/LucroEmpresas.lean", LucroEmpresas.presumido (32/100) (32/100), 50000000⟩,
  ⟨"União", "IRPJ e CSLL no lucro presumido, comércio (receita do ano)", "Legislacao/LucroEmpresas.lean", LucroEmpresas.presumido (8/100) (12/100), 50000000⟩,
  ⟨"União", "Simples Nacional, Anexo I (receita do ano)", "Legislacao/Simples.lean", Simples.imposto Simples.anexoI, 4800000⟩,
  ⟨"União", "Simples Nacional, Anexo II (receita do ano)", "Legislacao/Simples.lean", Simples.imposto Simples.anexoII, 4800000⟩,
  ⟨"União", "Simples Nacional, Anexo III (receita do ano)", "Legislacao/Simples.lean", Simples.imposto Simples.anexoIII, 4800000⟩,
  ⟨"União", "Simples Nacional, Anexo IV (receita do ano)", "Legislacao/Simples.lean", Simples.imposto Simples.anexoIV, 4800000⟩,
  ⟨"União", "Simples Nacional, Anexo V (receita do ano)", "Legislacao/Simples.lean", Simples.imposto Simples.anexoV, 4800000⟩,
  ⟨"União", "INSS do empregado", "Legislacao/Inss.lean", Inss.empregado, 20000⟩,
  ⟨"União", "Previdência do servidor (salário)", "Legislacao/Rpps.lean", Rpps.ativoAntigo, 100000⟩,
  ⟨"União", "Previdência do aposentado", "Legislacao/Rpps.lean", Rpps.aposentado, 100000⟩,
  ⟨"União", "Previdência do aposentado, na outra leitura da lei", "Legislacao/Rpps.lean", Rpps.aposentadoOutraLeitura, 100000⟩]

def taxas : List Regra := [
  ⟨"União", "Condecine do vídeo sob demanda (receita do ano)", "Legislacao/TaxasFederais.lean", fun r => TaxasFederais.condecineInternet .videoSobDemanda r 0 false, 200000000⟩,
  ⟨"União", "Taxa ambiental (TCFA), alto potencial (receita do ano)", "Legislacao/TaxasFederais.lean", TaxasFederais.tcfaAno .alto, 50000000⟩,
  ⟨"União", "Taxa da CVM, companhia aberta (patrimônio)", "Legislacao/Fiscalizacao.lean", Fiscalizacao.cvmCompanhia, 100000000000⟩,
  ⟨"União", "Taxa da CVM, fundo (patrimônio)", "Legislacao/Fiscalizacao.lean", Fiscalizacao.cvmFundo, 20000000000⟩,
  ⟨"União", "Taxa da Anvisa, remédio novo (receita do ano)", "Legislacao/Fiscalizacao.lean", Fiscalizacao.taxaAnvisa 80000, 200000000⟩,
  ⟨"União", "Taxa da Susep, seguro de danos (margem de solvência)", "Legislacao/Fiscalizacao.lean", Fiscalizacao.susepDanos, 1000000000⟩,
  ⟨"União", "Imposto Seletivo do carro flex da pessoa com deficiência (base de 75% do preço)", "Legislacao/Seletivo.lean", fun p => Seletivo.isCarro .pessoaComDeficiencia (7623/100000) p (3/4 * p), 1000000⟩,
  ⟨"União", "IBS e CBS do restaurante numa conta de R$ 100 (gorjeta, leitura literal)", "Legislacao/RegimesServicos.lean", fun g => RegimesServicos.impostoConta RegimesServicos.tIl ⟨100, 0, g, 0⟩, 1000⟩,
  ⟨"São Paulo (cidade)", "IPTU de casa simples", "Legislacao/Municipais.lean", fun v => Municipais.spResidencial (Municipais.baseSimples v), 3000000⟩,
  ⟨"BA", "IPVA do carro elétrico", "Legislacao/Estados/BA.lean", fun v => Estados.BA.ipva .eletrico v 0, 2000000⟩,
  ⟨"PE", "IPVA do carro a gás em 2028", "Legislacao/Estados/PE.lean", fun v => Estados.PE.ipvaLei 2028 .gnv v 3, 2000000⟩,
  ⟨"PE", "IPVA do carro elétrico em 2028", "Legislacao/Estados/PE.lean", fun v => Estados.PE.ipvaLei 2028 .carroEletrico v 1, 2000000⟩]

def heranca1 : List Regra := [
  ⟨"AC", "herança", "Legislacao/Estados/AC.lean", Estados.AC.heranca, 10000000⟩,
  ⟨"AC", "herança da casa única", "Legislacao/Estados/AC.lean", Estados.AC.herancaCasaUnica, 10000000⟩,
  ⟨"AC", "doação", "Legislacao/Estados/AC.lean", Estados.AC.doacao, 10000000⟩,
  ⟨"AL", "herança", "Legislacao/Estados/AL.lean", Estados.AL.heranca, 10000000⟩,
  ⟨"AL", "doação", "Legislacao/Estados/AL.lean", Estados.AL.doacao, 10000000⟩,
  ⟨"AM", "herança, pelo quinhão", "Legislacao/Estados/AM.lean", Estados.AM.herancaA, 10000000⟩,
  ⟨"AM", "herança, pelo espólio, um herdeiro", "Legislacao/Estados/AM.lean", fun v => Estados.AM.herancaB v v, 10000000⟩,
  ⟨"AM", "doação", "Legislacao/Estados/AM.lean", Estados.AM.doacao, 10000000⟩,
  ⟨"AP", "herança, um herdeiro", "Legislacao/Estados/AP.lean", fun v => Estados.AP.heranca v v, 10000000⟩,
  ⟨"AP", "herança da casa", "Legislacao/Estados/AP.lean", Estados.AP.herancaCasa, 10000000⟩,
  ⟨"AP", "doação", "Legislacao/Estados/AP.lean", Estados.AP.doacao, 10000000⟩,
  ⟨"BA", "herança", "Legislacao/Estados/BA.lean", Estados.BA.heranca, 10000000⟩,
  ⟨"BA", "doação", "Legislacao/Estados/BA.lean", Estados.BA.doacao, 10000000⟩,
  ⟨"CE", "herança", "Legislacao/Estados/CE.lean", Estados.CE.heranca, 10000000⟩,
  ⟨"CE", "doação", "Legislacao/Estados/CE.lean", Estados.CE.doacao, 10000000⟩,
  ⟨"DF", "herança, um herdeiro", "Legislacao/Estados/DF.lean", fun v => Estados.DF.heranca 2026 v 1, 10000000⟩,
  ⟨"DF", "doação", "Legislacao/Estados/DF.lean", Estados.DF.itcd, 10000000⟩,
  ⟨"ES", "herança", "Legislacao/Estados/ES.lean", Estados.ES.itcmd, 10000000⟩,
  ⟨"ES", "doação", "Legislacao/Estados/ES.lean", Estados.ES.doacao, 10000000⟩,
  ⟨"GO", "herança e doação", "Legislacao/Estados/GO.lean", Estados.GO.itcd false, 10000000⟩,
  ⟨"GO", "herança do imóvel único", "Legislacao/Estados/GO.lean", Estados.GO.itcd true, 10000000⟩,
  ⟨"MA", "herança", "Legislacao/Estados/MA.lean", Estados.MA.heranca, 10000000⟩,
  ⟨"MA", "doação", "Legislacao/Estados/MA.lean", Estados.MA.doacao, 10000000⟩,
  ⟨"MG", "doação", "Legislacao/Estados/MG.lean", Estados.MG.itcdDoacao, 10000000⟩,
  ⟨"MS", "herança, até 31/3/2027", "Legislacao/Estados/MS.lean", Estados.MS.heranca, 10000000⟩,
  ⟨"MS", "herança, a partir de 1º/4/2027", "Legislacao/Estados/MS.lean", Estados.MS.heranca2027, 10000000⟩,
  ⟨"MS", "doação, até 31/3/2027", "Legislacao/Estados/MS.lean", Estados.MS.doacaoUnica, 10000000⟩,
  ⟨"MS", "doação, a partir de 1º/4/2027", "Legislacao/Estados/MS.lean", Estados.MS.doacao2027, 10000000⟩]

def heranca2 : List Regra := [
  ⟨"MT", "herança", "Legislacao/Estados/MT.lean", Estados.MT.heranca, 10000000⟩,
  ⟨"MT", "doação", "Legislacao/Estados/MT.lean", Estados.MT.doacao, 10000000⟩,
  ⟨"PA", "herança", "Legislacao/Estados/PA.lean", Estados.PA.heranca, 10000000⟩,
  ⟨"PA", "doação", "Legislacao/Estados/PA.lean", Estados.PA.doacao, 10000000⟩,
  ⟨"PB", "herança", "Legislacao/Estados/PB.lean", Estados.PB.heranca, 10000000⟩,
  ⟨"PB", "herança, pela tabela publicada", "Legislacao/Estados/PB.lean", Estados.PB.herancaTabela, 10000000⟩,
  ⟨"PB", "doação", "Legislacao/Estados/PB.lean", Estados.PB.doacao, 10000000⟩,
  ⟨"PE", "herança e doação", "Legislacao/Estados/PE.lean", Estados.PE.itcmd, 10000000⟩,
  ⟨"PI", "herança, um herdeiro", "Legislacao/Estados/PI.lean", Estados.PI.heranca 1, 10000000⟩,
  ⟨"PI", "doação", "Legislacao/Estados/PI.lean", Estados.PI.doacao, 10000000⟩,
  ⟨"PR", "herança e doação", "Legislacao/Estados/PR.lean", Estados.PR.itcmd, 10000000⟩,
  ⟨"RJ", "herança e doação", "Legislacao/Estados/RJ.lean", Estados.RJ.itd, 10000000⟩,
  ⟨"RJ", "herança, com a isenção", "Legislacao/Estados/RJ.lean", Estados.RJ.itdHeranca, 10000000⟩,
  ⟨"RN", "herança e doação", "Legislacao/Estados/RN.lean", Estados.RN.itcd, 10000000⟩,
  ⟨"RO", "herança e doação", "Legislacao/Estados/RO.lean", Estados.RO.itcd, 10000000⟩,
  ⟨"RR", "herança e doação", "Legislacao/Estados/RR.lean", Estados.RR.itcd, 10000000⟩,
  ⟨"RS", "herança", "Legislacao/Estados/RS.lean", Estados.RS.herancaLei, 10000000⟩,
  ⟨"RS", "herança de imóvel urbano", "Legislacao/Estados/RS.lean", Estados.RS.herancaImovelUrbano, 10000000⟩,
  ⟨"RS", "doação", "Legislacao/Estados/RS.lean", Estados.RS.doacaoLei, 10000000⟩,
  ⟨"SC", "herança e doação", "Legislacao/Estados/SC.lean", Estados.SC.itcmd false, 10000000⟩,
  ⟨"SC", "herança do imóvel de moradia", "Legislacao/Estados/SC.lean", Estados.SC.itcmd true, 10000000⟩,
  ⟨"SE", "herança", "Legislacao/Estados/SE.lean", Estados.SE.heranca, 10000000⟩,
  ⟨"SE", "doação de imóvel", "Legislacao/Estados/SE.lean", Estados.SE.doacaoImovel, 10000000⟩,
  ⟨"SE", "doação de dinheiro", "Legislacao/Estados/SE.lean", Estados.SE.doacaoMovel, 10000000⟩,
  ⟨"SP", "doação", "Legislacao/Estados/SP.lean", Estados.SP.itcmdDoacao, 10000000⟩,
  ⟨"SP", "herança de imóvel único", "Legislacao/Estados/SP.lean", Estados.SP.itcmdHerancaImovelUnico, 10000000⟩,
  ⟨"SP", "herança da casa da família", "Legislacao/Estados/SP.lean", Estados.SP.itcmdHerancaResidencia, 10000000⟩,
  ⟨"TO", "herança, um herdeiro", "Legislacao/Estados/TO.lean", fun v => Estados.TO.heranca v v, 10000000⟩,
  ⟨"TO", "doação", "Legislacao/Estados/TO.lean", Estados.TO.doacao, 10000000⟩]

def previdencia : List Regra := [
  ⟨"AC", "previdência do aposentado", "Legislacao/Estados/AC.lean", Estados.AC.aposentado false, 100000⟩,
  ⟨"AL", "previdência do aposentado", "Legislacao/Estados/AL.lean", Estados.AL.aposentado, 100000⟩,
  ⟨"AM", "previdência do aposentado", "Legislacao/Estados/AM.lean", Estados.AM.aposentado false, 100000⟩,
  ⟨"AP", "previdência do aposentado", "Legislacao/Estados/AP.lean", Estados.AP.aposentado false, 100000⟩,
  ⟨"BA", "previdência do servidor", "Legislacao/Estados/BA.lean", Estados.BA.contribuicao, 100000⟩,
  ⟨"BA", "previdência do aposentado", "Legislacao/Estados/BA.lean", Estados.BA.aposentado, 100000⟩,
  ⟨"CE", "previdência do aposentado", "Legislacao/Estados/CE.lean", Estados.CE.aposentado, 100000⟩,
  ⟨"DF", "previdência do aposentado", "Legislacao/Estados/DF.lean", Estados.DF.aposentado, 100000⟩,
  ⟨"ES", "previdência do aposentado", "Legislacao/Estados/ES.lean", Estados.ES.aposentado, 100000⟩,
  ⟨"GO", "previdência do aposentado", "Legislacao/Estados/GO.lean", Estados.GO.aposentado, 100000⟩,
  ⟨"MA", "previdência do servidor", "Legislacao/Estados/MA.lean", Estados.MA.servidor, 100000⟩,
  ⟨"MA", "previdência do aposentado", "Legislacao/Estados/MA.lean", Estados.MA.aposentado, 100000⟩,
  ⟨"MG", "previdência do aposentado", "Legislacao/Estados/MG.lean", Estados.MG.aposentadoA, 100000⟩,
  ⟨"MS", "previdência do aposentado", "Legislacao/Estados/MS.lean", Estados.MS.aposentado false, 100000⟩,
  ⟨"MT", "previdência do aposentado", "Legislacao/Estados/MT.lean", Estados.MT.aposentado, 100000⟩,
  ⟨"PA", "previdência do aposentado", "Legislacao/Estados/PA.lean", Estados.PA.aposentado, 100000⟩,
  ⟨"PB", "previdência do aposentado", "Legislacao/Estados/PB.lean", Estados.PB.aposentado, 100000⟩,
  ⟨"PI", "previdência do aposentado", "Legislacao/Estados/PI.lean", Estados.PI.aposentado, 100000⟩,
  ⟨"PR", "previdência do aposentado", "Legislacao/Estados/PR.lean", Estados.PR.aposentado, 100000⟩,
  ⟨"RJ", "previdência do servidor", "Legislacao/Estados/RJ.lean", Estados.RJ.ativo, 100000⟩,
  ⟨"RJ", "previdência do aposentado", "Legislacao/Estados/RJ.lean", Estados.RJ.aposentado, 100000⟩,
  ⟨"RN", "previdência do servidor", "Legislacao/Estados/RN.lean", Estados.RN.servidor, 100000⟩,
  ⟨"RN", "previdência do aposentado", "Legislacao/Estados/RN.lean", Estados.RN.aposentado, 100000⟩,
  ⟨"RO", "previdência do aposentado, com déficit", "Legislacao/Estados/RO.lean", Estados.RO.aposentado true, 100000⟩,
  ⟨"RR", "previdência do servidor", "Legislacao/Estados/RR.lean", Estados.RR.servidor, 100000⟩,
  ⟨"RR", "previdência do aposentado", "Legislacao/Estados/RR.lean", Estados.RR.aposentadoA, 100000⟩,
  ⟨"RS", "previdência do servidor", "Legislacao/Estados/RS.lean", Estados.RS.ativo, 100000⟩,
  ⟨"RS", "previdência do aposentado, com déficit", "Legislacao/Estados/RS.lean", Estados.RS.aposentado true, 100000⟩,
  ⟨"SE", "previdência do aposentado", "Legislacao/Estados/SE.lean", Estados.SE.aposentado, 100000⟩,
  ⟨"SP", "previdência do aposentado", "Legislacao/Estados/SP.lean", Estados.SP.aposentadoA, 100000⟩,
  ⟨"SP", "previdência do servidor, lida sobre a totalidade", "Legislacao/Estados/SP.lean", Estados.SP.totalidade, 100000⟩,
  ⟨"TO", "previdência do aposentado", "Legislacao/Estados/TO.lean", Estados.TO.aposentado false, 100000⟩]

def grupos : List (String × List Regra) := [("uniao", uniao), ("taxas", taxas), ("heranca1", heranca1), ("heranca2", heranca2), ("previdencia", previdencia)]

/-- As doações, para medir quanto se economiza dividindo em pedaços. -/
def doacoes : List Regra :=
  (heranca1 ++ heranca2).filter (fun r => (r.nome.splitOn "doação").length > 1)

end Furos
