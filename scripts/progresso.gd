class_name Progresso
extends RefCounted
## O que fica entre as runs: quadro atual, o que já foi limpo dele, moedas, árvore e pistas.

const ARQUIVO := "user://arvore.json"
const VERSAO := 3
const COPIAS: Array[String] = ["user://arvore.copia1.json", "user://arvore.copia2.json"]
## Quanto os preços cresceram na versão 3, em cada tela: o pigmento de quem já jogava cresce igual.
const CRESCEU: Array[float] = [2.63, 4.09, 4.69, 7.44, 7.28, 8.67, 10.8, 12.2, 15.1, 18.6, 23.3, 27.0, 33.2, 38.9, 45.9, 55.7, 73.2, 84.5, 105.0, 168.0, 236.0, 298.0, 269.0, 499.0, 839.0]
const REJEITADO := "user://arvore.rejeitado.json"   ## o que não deu para ler, guardado para não se perder
const TELAS_V1: Array[String] = ["casamento", "berco", "praia1", "praia2"]   ## a versão 1 guardava as telas só pela ordem

var quadros: Array
var upgrades: Array
var ramos: Array              ## os tipos de pote, na ordem da legenda: nome e cor
var tintas: Array             ## uma por quadro: nome e cor
var _por_id := {}
var _quadros_pt: Dictionary    ## os arquivos como estão, em português
var _arvore_pt: Dictionary
var ondas: Dictionary
var abertura: Dictionary
var atalhos: Dictionary        ## o mesmo, para quem testa a partir de um quadro seguinte
var atalho: Dictionary         ## árvore e moedas de quem começa direto em A Praia

var quadro := 0
var _de_novo := -1            ## tela já pronta que o jogador escolheu jogar outra vez, ou -1; não vai para o arquivo
var _suja := {}                ## a ficha dessa tela coberta de novo, só enquanto dura a rodada
var pixels := 0.0
var anil := 0
var tinta := 0                 ## uma por quadro restaurado; abre as ferramentas
var total := 0.0               ## tudo que já foi recolhido; nunca diminui
var niveis := {}
var fichas: Array = []         ## por quadro: runs, segundos, onda, limpo, pistas, no, no_vida (1, ou 0 para o nó que já caiu), camadas
var frases: Array = []         ## frases dos primeiros minutos já vistas; recomeçar do zero não as apaga
var conquistas: Array = []    ## ids de dados/steam.json já merecidos; recomeçar do zero não os apaga
var grava := true

func _init() -> void:
	_quadros_pt = (load("res://dados/quadros.json") as JSON).data
	var q := _quadros_pt
	quadros = (q.quadros as Array).duplicate(true)      # cópias: traduzir() escreve nelas
	if Demo.ativa:
		quadros = Demo.cortar(quadros)
	abertura = (q.abertura as Dictionary).duplicate()
	atalho = q.atalho
	atalhos = q.atalhos
	_arvore_pt = (load("res://dados/arvore.json") as JSON).data
	var a := _arvore_pt
	upgrades = (a.upgrades as Array).duplicate(true)
	tintas = (a.tintas as Array).duplicate(true)
	ramos = (a.ramos as Array).duplicate(true)
	for x in upgrades:
		_por_id[x.id] = x
		x.cor = (a.ramos as Array).filter(func(r: Dictionary) -> bool: return r.nome == x.ramo)[0].cor
	ondas = (load("res://dados/ondas.json") as JSON).data
	traduzir()
	zerar()

## Põe os textos na língua atual. `unidade` fica em português, porque efeito() a lê; a ficha mostra `medida`.
func traduzir() -> void:
	var q := _quadros_pt
	var a := _arvore_pt
	var t := Idioma.textos
	abertura = Idioma.parte("abertura", q.abertura)
	for i in quadros.size():
		var novo: Dictionary = t.get("quadros", {}).get(quadros[i].id, {})
		for campo: String in ["regra", "carta", "carta_metade"]:
			quadros[i][campo] = novo.get(campo, q.quadros[i][campo])
		quadros[i].nome = t.nomes[int(quadros[i].quadro) - 1] if t.has("nomes") else q.quadros[i].nome
		for p in quadros[i].pistas.size():
			quadros[i].pistas[p].nome = novo.pistas[p] if novo.has("pistas") else q.quadros[i].pistas[p].nome
	for i in tintas.size():
		tintas[i].nome = t.tintas[i] if t.has("tintas") else a.tintas[i].nome
		tintas[i].quadro = t.nomes[i] if t.has("nomes") else a.tintas[i].quadro
	for i in ramos.size():
		ramos[i].nome = t.get("ramos", {}).get(a.ramos[i].nome, a.ramos[i].nome)
	for i in upgrades.size():
		var de: Dictionary = a.upgrades[i]
		var novo: Dictionary = t.get("upgrades", {}).get(de.id, de)
		upgrades[i].nome = novo.nome
		upgrades[i].texto = novo.texto
		upgrades[i].medida = novo.unidade
		upgrades[i].ramo = t.get("ramos", {}).get(de.ramo, de.ramo)

func zerar() -> void:
	quadro = 0
	escolher(-1)
	pixels = 0.0
	anil = 0
	tinta = 0
	total = 0.0
	niveis = {}
	fichas = []
	for u in upgrades:
		niveis[u.id] = 0
	for q in quadros:
		var c := PackedByteArray()
		c.resize(Parede.TOTAL)
		fichas.append({ "runs": 0, "segundos": 0.0, "onda": 0, "limpo": 0.0, "pistas": [], "metade": false, "no": false, "no_vida": 1.0, "camadas": c })

## A tela que se joga agora: a da história ou uma já pronta, escolhida para juntar pigmento.
func qual() -> int:
	return _de_novo if revendo() else mini(quadro, quadros.size() - 1)

func ficha() -> Dictionary:
	return fichas[qual()] if _suja.is_empty() else _suja

func atual() -> Dictionary:
	return quadros[qual()]

# ---------- jogar de novo uma tela pronta ----------
# A história não anda nem volta: a tela é coberta numa ficha à parte, que se joga fora no fim da rodada.

func revendo() -> bool:
	return _de_novo >= 0

## Só vale tela já alcançada; a que está em curso, ou -1, volta para a história.
func escolher(i: int) -> void:
	_de_novo = i if i >= 0 and i < mini(quadro, quadros.size()) else -1
	_suja = {}

## As pistas são as mesmas da ficha guardada: o que se acha agora fica achado.
func cobrir() -> void:
	_suja = fichas[_de_novo].duplicate()
	var c := PackedByteArray()
	c.resize(Parede.TOTAL)
	_suja.merge({ "limpo": 0.0, "camadas": c, "no": false, "no_vida": 1.0, "metade": true }, true)

func descobrir() -> void:
	_suja = {}

## Da rodada que passou, só as contas ficam.
func contar_rodada() -> void:
	if not _suja.is_empty():
		for campo: String in ["runs", "segundos", "onda"]:
			fichas[_de_novo][campo] = _suja[campo]

## O último quadro da história está pronto. Numa versão cortada, como a demo, acabou() não basta.
func terminou() -> bool:
	return acabou() and int(quadros[-1].quadro) == 10

func acabou() -> bool:
	return quadro >= quadros.size()

## Não há mais o que jogar na bancada: é a despedida da demo.
func sem_rodada() -> bool:
	return acabou() and not revendo()

## Pula os dois primeiros quadros, com a árvore típica de quem os terminou.
func ir_para_praia() -> void:
	ir_para(3, atalho)

func ir_para(numero: int, partida: Dictionary) -> void:
	zerar()
	while not acabou() and atual().quadro < numero:
		quadro += 1
	pixels = partida.pixels
	anil = int(partida.anil)
	tinta = int(partida.tinta)
	for id in partida.niveis:
		niveis[id] = int(partida.niveis[id])

# ---------- efeitos ----------

func u(id: String) -> Dictionary:
	return _por_id[id]

## Valor cru, na unidade do texto: "soma" = base + passo * nível; "vezes" = base * passo ^ nível;
## "degraus" = como "vezes", mas o passo aumenta a cada nível.
func valor(id: String, n: int = -1) -> float:
	var x := u(id)
	var k: int = niveis[id] if n < 0 else n
	if x.modo == "degraus":
		var v: float = x.base
		for i in k:
			v *= x.passo + x.aumenta * i
		return v
	return x.base * pow(x.passo, k) if x.modo == "vezes" else x.base + x.passo * k

## Valor pronto para a conta: porcentagem vira fração.
func efeito(id: String) -> float:
	var v := valor(id)
	return v / 100.0 if _em_porcento(id) else v

## O que a ficha diz do nível n; com `seguinte`, também do que vem depois dele.
func descreve(id: String, n: int, seguinte := false) -> String:
	return Idioma.medida(_numero_da_medida(id, n), str(u(id).medida), _numero_da_medida(id, n + 1) if seguinte else "")

## O que parte de 100% aparece como a diferença: 120% é "+20%".
func _numero_da_medida(id: String, n: int) -> String:
	var v := valor(id, n)
	if u(id).has("cem"):
		v = roundf((v - u(id).base) * 100.0 / u(id).cem)
	elif u(id).base == 100 and _em_porcento(id):
		v = roundf(absf(v - 100.0))
	return str(roundi(v)) if absf(v - roundf(v)) < 0.05 or v > 40.0 else Idioma.decimal(v)

func _em_porcento(id: String) -> bool:
	return (u(id).unidade as String).contains("%") and not u(id).has("cem")

# ---------- a árvore ----------

## Número do quadro em que o jogador está; passa do último quando tudo está restaurado.
func quadro_num() -> int:
	return int(quadros[mini(quadro, quadros.size() - 1)].quadro) + (1 if acabou() else 0)

func no_teto(x: Dictionary) -> bool:
	return niveis[x.id] >= x.max

## O pote já foi revelado: o anterior foi comprado ou, para as ferramentas, a tinta do quadro chegou.
## O que já tem nível continua à venda, mesmo que o anterior tenha mudado depois que o progresso foi salvo.
func visivel(x: Dictionary) -> bool:
	if niveis[x.id] > 0:
		return true
	if x.moeda == "tinta":
		return quadro_num() >= int(x.faixa)
	return x.pai == "" or niveis[x.pai] > 0

## Já pode ser comprado, se houver saldo. Alguns pedem o anterior cheio.
func aberto(x: Dictionary) -> bool:
	return visivel(x) and (not x.trava or niveis[x.id] > 0 or no_teto(u(x.pai)))

func saldo(x: Dictionary) -> float:
	return pixels if x.moeda == "pixels" else float(anil if x.moeda == "anil" else tinta)

func custo(x: Dictionary) -> int:
	var c: float = x.custo * pow(x.cresce, niveis[x.id])
	if x.moeda != "pixels":
		return roundi(c)
	var casa := pow(10.0, maxf(0.0, floorf(log(c) / log(10.0)) - 1.0))      # dois algarismos, para ler de relance
	return maxi(1, roundi(roundf(c / casa) * casa))

func pode(x: Dictionary) -> bool:
	return aberto(x) and not no_teto(x) and saldo(x) >= custo(x)

## Como o pote aparece: "" escondido, "sombra" ponto de interrogação, "fechado", "aberto", "pode", "tem".
func estado(x: Dictionary) -> String:
	if niveis[x.id] > 0:
		return "pode" if pode(x) else "tem"
	if pode(x):
		return "pode"
	if aberto(x):
		return "aberto"
	if visivel(x) or (x.moeda == "tinta" and niveis[x.pai] > 0):
		return "fechado"
	return "sombra" if x.moeda != "tinta" and visivel(u(x.pai)) else ""

func cor_tinta(x: Dictionary) -> Dictionary:
	return tintas[clampi(int(x.faixa) - 2, 0, tintas.size() - 1)]

func comprar(x: Dictionary) -> bool:
	if not pode(x):
		return false
	match x.moeda:
		"anil": anil -= custo(x)
		"tinta": tinta -= custo(x)
		_: pixels -= custo(x)
	niveis[x.id] += 1
	return true

# ---------- arquivo ----------
# As telas são guardadas pelo id, nunca pela posição: assim dá para acrescentar ou mudar a ordem delas sem perder o progresso.
# Se o formato mudar, suba VERSAO, acrescente um passo em _converter() e um caso em testes/teste_save.gd.

## O caminho de um dos arquivos nesta versão do jogo.
func _onde(arquivo: String) -> String:
	return Demo.arquivo(arquivo) if Demo.ativa else arquivo

func salvar() -> void:
	if not grava:
		return
	var principal := _onde(ARQUIVO)
	var copia1 := _onde(COPIAS[0])
	var telas := {}
	for i in fichas.size():
		var c: Dictionary = fichas[i].duplicate()
		c.camadas = Marshalls.raw_to_base64((fichas[i].camadas as PackedByteArray).compress(FileAccess.COMPRESSION_DEFLATE))
		telas[quadros[i].id] = c
	var prontas := []
	for i in mini(quadro, quadros.size()):
		prontas.append(quadros[i].id)
	var texto := JSON.stringify({ "versao": VERSAO, "prontas": prontas, "pixels": pixels, "anil": anil, "tinta": tinta, "total": total, "niveis": niveis, "telas": telas, "frases": frases, "conquistas": conquistas })
	var novo := FileAccess.open(principal + ".novo", FileAccess.WRITE)
	if novo == null:
		return
	var gravou := novo.store_string(texto)
	novo.close()
	if not gravou:                 # disco cheio: melhor manter o arquivo anterior
		return
	if FileAccess.file_exists(copia1):
		DirAccess.rename_absolute(copia1, _onde(COPIAS[1]))
	if FileAccess.file_exists(principal):
		DirAccess.rename_absolute(principal, copia1)
	DirAccess.rename_absolute(principal + ".novo", principal)

## Devolve true se havia progresso salvo e válido. Tenta o arquivo principal e depois as duas cópias.
func carregar() -> bool:
	if not grava:
		return false
	for arquivo: String in [ARQUIVO] + COPIAS:
		var caminho := _onde(arquivo)
		if not FileAccess.file_exists(caminho):
			continue
		var d := _converter(_ler(caminho))
		if not d.is_empty():
			_aplicar(d)
			return comecou()
		if arquivo == ARQUIVO:
			DirAccess.rename_absolute(caminho, _onde(REJEITADO))
	return false

func comecou() -> bool:
	return quadro > 0 or fichas[0].runs > 0

# ---------- o que veio da demo ----------

## O jogo completo ainda não tem arquivo próprio: nem partida, nem uma que o jogador mandou apagar.
func _nunca_jogou() -> bool:
	return not ([ARQUIVO] + COPIAS).any(func(c: String) -> bool: return FileAccess.file_exists(c))

## Lê o progresso da demo sem mexer nos arquivos dela. Devolve false se não houver.
func _ler_da_demo() -> bool:
	for arquivo: String in [ARQUIVO] + COPIAS:
		var caminho := Demo.arquivo(arquivo)
		var d := _converter(_ler(caminho)) if FileAccess.file_exists(caminho) else {}
		if not d.is_empty():
			_aplicar(d)
			return comecou()
	return false

## O nome do quadro em que o jogador parou na demo, ou "" se não há o que trazer.
func parou_na_demo() -> String:
	if Demo.ativa or not grava or not _nunca_jogou():
		return ""
	var p := Progresso.new()
	if not p._ler_da_demo():
		return ""
	var comecado: bool = not p.acabou() and p.ficha().runs > 0
	return p.quadros[p.quadro if comecado else p.quadro - 1].nome

func trazer_da_demo() -> void:
	if _ler_da_demo():
		salvar()

func _ler(caminho: String) -> Dictionary:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(caminho)) != OK or not (j.data is Dictionary):
		return {}
	return j.data

## Traz um arquivo de qualquer versão antiga para o formato atual. Vazio = não serve.
func _converter(d: Dictionary) -> Dictionary:
	if not (d.get("versao") is float):
		return {}
	if int(d.versao) == 1:
		if not (d.get("fichas") is Array) or not (d.get("quadro") is float):
			return {}
		var telas := {}
		for i in mini(d.fichas.size(), TELAS_V1.size()):
			telas[TELAS_V1[i]] = d.fichas[i]
		d.telas = telas
		d.prontas = TELAS_V1.slice(0, int(d.quadro))
		d.versao = 2.0
	if not int(d.versao) in [2, VERSAO] or not (d.get("telas") is Dictionary) or not (d.get("prontas") is Array) or not (d.get("niveis") is Dictionary):
		return {}
	for campo: String in ["pixels", "anil", "tinta", "total"]:
		if not (d.get(campo) is float):
			return {}
	if int(d.versao) == 2:
		var tela := 0
		for i in quadros.size():
			if quadros[i].id in d.prontas:
				tela = i + 1
		var vezes := CRESCEU[mini(tela, CRESCEU.size() - 1)]
		d.pixels = roundf(d.pixels * vezes)
		d.total = roundf(d.total * vezes)
		d.versao = float(VERSAO)
	return d

func _aplicar(d: Dictionary) -> void:
	zerar()
	var vistas: Variant = d.get("frases")
	frases = vistas if vistas is Array else []
	var ganhas: Variant = d.get("conquistas")
	conquistas = ganhas if ganhas is Array else []
	for i in quadros.size():       # continua depois da última tela pronta, na ordem de hoje
		if quadros[i].id in d.prontas:
			quadro = i + 1
	pixels = maxf(0.0, d.pixels)
	anil = maxi(0, int(d.anil))
	tinta = maxi(0, int(d.tinta))
	total = maxf(pixels, d.total)
	for id in niveis:
		niveis[id] = clampi(int(d.niveis.get(id, 0)), 0, int(u(id).max))
	for i in fichas.size():
		var s: Variant = d.telas.get(quadros[i].id)
		if not (s is Dictionary):
			continue                 # tela que ainda não existia quando o jogador salvou
		var bruto := Marshalls.base64_to_raw(str(s.get("camadas", "")))
		var c := bruto.decompress(Parede.TOTAL, FileAccess.COMPRESSION_DEFLATE) if bruto.size() > 0 else PackedByteArray()
		if c.size() == Parede.TOTAL:
			fichas[i].camadas = c
		fichas[i].runs = int(s.get("runs", 0))
		fichas[i].segundos = float(s.get("segundos", 0.0))
		fichas[i].onda = int(s.get("onda", 0))
		fichas[i].limpo = float(s.get("limpo", 0.0))
		fichas[i].metade = bool(s.get("metade", false))
		fichas[i].no = bool(s.get("no", false))
		fichas[i].no_vida = 1.0 if float(s.get("no_vida", 1.0)) > 0.0 else 0.001      # 0: já caiu, falta ver a vitória. Saves antigos guardavam o dano
		for x in s.get("pistas", []):
			fichas[i].pistas.append(int(x))

static func numero(v: float) -> String:
	return Idioma.curto(v)
