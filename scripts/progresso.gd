class_name Progresso
extends RefCounted
## O que fica entre as runs: quadro atual, o que já foi limpo dele, moedas, árvore e pistas.

const ARQUIVO := "user://arvore.json"
const VERSAO := 1

var quadros: Array
var upgrades: Array
var tintas: Array             ## uma por quadro: nome e cor
var _por_id := {}
var ondas: Dictionary
var abertura: Dictionary
var atalho: Dictionary         ## árvore e moedas de quem começa direto em A Praia

var quadro := 0
var pixels := 0.0
var anil := 0
var tinta := 0                 ## uma por quadro restaurado; abre as ferramentas
var total := 0.0               ## tudo que já foi recolhido; nunca diminui
var niveis := {}
var fichas: Array = []         ## por quadro: runs, segundos, onda, limpo, pistas, no, camadas
var grava := true

func _init() -> void:
	var q: Dictionary = (load("res://dados/quadros.json") as JSON).data
	quadros = q.quadros
	abertura = q.abertura
	atalho = q.atalho
	var a: Dictionary = (load("res://dados/arvore.json") as JSON).data
	upgrades = a.upgrades
	tintas = a.tintas
	for x in upgrades:
		_por_id[x.id] = x
	ondas = (load("res://dados/ondas.json") as JSON).data
	zerar()

func zerar() -> void:
	quadro = 0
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
		fichas.append({ "runs": 0, "segundos": 0.0, "onda": 0, "limpo": 0.0, "pistas": [], "metade": false, "no": false, "camadas": c })

func ficha() -> Dictionary:
	return fichas[mini(quadro, fichas.size() - 1)]

func atual() -> Dictionary:
	return quadros[mini(quadro, quadros.size() - 1)]

func acabou() -> bool:
	return quadro >= quadros.size()

## Pula os dois primeiros quadros, com a árvore típica de quem os terminou.
func ir_para_praia() -> void:
	zerar()
	while atual().quadro < 3:
		quadro += 1
	pixels = atalho.pixels
	anil = int(atalho.anil)
	tinta = int(atalho.tinta)
	for id in atalho.niveis:
		niveis[id] = int(atalho.niveis[id])

# ---------- efeitos ----------

func u(id: String) -> Dictionary:
	return _por_id[id]

## Valor cru, na unidade do texto: "soma" = base + passo * nível; "vezes" = base * passo ^ nível.
func valor(id: String, n: int = -1) -> float:
	var x := u(id)
	var k: int = niveis[id] if n < 0 else n
	return x.base * pow(x.passo, k) if x.modo == "vezes" else x.base + x.passo * k

## Valor pronto para a conta: porcentagem vira fração.
func efeito(id: String) -> float:
	var v := valor(id)
	return v / 100.0 if (u(id).unidade as String).begins_with("%") else v

func descreve(id: String, n: int) -> String:
	var v := valor(id, n)
	var s := str(roundi(v)) if absf(v - roundf(v)) < 0.05 or v > 40.0 else ("%.1f" % v).replace(".", ",")
	return s + str(u(id).unidade)

# ---------- a árvore ----------

## Número do quadro em que o jogador está; passa do último quando tudo está restaurado.
func quadro_num() -> int:
	return int(atual().quadro) + (1 if acabou() else 0)

func no_teto(x: Dictionary) -> bool:
	return niveis[x.id] >= x.max

## O pote já foi revelado: o anterior foi comprado ou, para as ferramentas, a tinta do quadro chegou.
func visivel(x: Dictionary) -> bool:
	if x.moeda == "tinta":
		return quadro_num() >= int(x.faixa)
	return x.pai == "" or niveis[x.pai] > 0

## Já pode ser comprado, se houver saldo. Alguns pedem o anterior cheio.
func aberto(x: Dictionary) -> bool:
	return visivel(x) and (not x.trava or no_teto(u(x.pai)))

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
	if x.id == "fita":
		return ""                  # só existe depois do último nó, para não entregar o final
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

func salvar() -> void:
	if not grava:
		return
	var f2 := []
	for f in fichas:
		var c: Dictionary = f.duplicate()
		c.camadas = Marshalls.raw_to_base64((f.camadas as PackedByteArray).compress(FileAccess.COMPRESSION_DEFLATE))
		f2.append(c)
	var texto := JSON.stringify({ "versao": VERSAO, "quadro": quadro, "pixels": pixels, "anil": anil, "tinta": tinta, "total": total, "niveis": niveis, "fichas": f2 })
	var novo := FileAccess.open(ARQUIVO + ".novo", FileAccess.WRITE)
	if novo == null:
		return
	novo.store_string(texto)
	novo.close()
	DirAccess.rename_absolute(ARQUIVO + ".novo", ARQUIVO)

## Devolve true se havia progresso salvo e válido.
func carregar() -> bool:
	if not grava or not FileAccess.file_exists(ARQUIVO):
		return false
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	if not (d is Dictionary) or d.get("versao") != VERSAO or d.get("fichas", []).size() != quadros.size():
		return false
	quadro = clampi(int(d.quadro), 0, quadros.size())
	pixels = maxf(0.0, d.pixels)
	anil = maxi(0, int(d.anil))
	tinta = maxi(0, int(d.tinta))
	total = maxf(pixels, d.total)
	for id in niveis:
		niveis[id] = clampi(int(d.niveis.get(id, 0)), 0, int(u(id).max))
	for i in fichas.size():
		var s: Dictionary = d.fichas[i]
		var c := Marshalls.base64_to_raw(s.camadas).decompress(Parede.TOTAL, FileAccess.COMPRESSION_DEFLATE)
		if c.size() == Parede.TOTAL:
			fichas[i].camadas = c
		fichas[i].runs = int(s.runs)
		fichas[i].segundos = float(s.segundos)
		fichas[i].onda = int(s.onda)
		fichas[i].limpo = float(s.limpo)
		fichas[i].metade = bool(s.metade)
		fichas[i].no = bool(s.no)
		fichas[i].pistas = s.pistas.map(func(x: float) -> int: return int(x))
	return quadro > 0 or fichas[0].runs > 0

static func numero(v: float) -> String:
	var s := str(floori(v))
	var r := ""
	while s.length() > 3:
		r = "." + s.right(3) + r
		s = s.left(-3)
	return s + r
