class_name Conquistas
extends RefCounted
## As conquistas da Steam: o que cada uma pede está em dados/steam.json. As de quadro, pote e pista saem do progresso, então um save
## antigo, o da demo ou o que veio da nuvem as recebe ao abrir. As da run são contadas aqui, na hora em que acontecem.

var prog: Progresso
var ponte := PonteSteam.new()
var lista: Array
var _tocada := false           ## algo encostou no pincel nesta onda
var _leves := 0                ## ondas seguidas sem encostar em nada
var _limpou := false           ## a onda acabou antes de a próxima chegar
var _limpas := 0
var _acordou := false          ## o nó acordou nesta run

func _init() -> void:
	lista = (load("res://dados/steam.json") as JSON).data.conquistas

func comecar(p: Progresso) -> void:
	prog = p
	if ligadas():
		ponte.ligar()
	retomar()

## Depois de ler um save: entrega de novo tudo o que ele guarda, porque a Steam pode não ter recebido.
func retomar() -> void:
	conferir()
	_entregar(prog.conquistas)

## Na demo elas só ficam anotadas no save: quem as entrega é o jogo completo. Testes e atalhos do editor não contam.
func ligadas() -> bool:
	return prog.grava and not OS.has_feature("demo")

## Anota o que o progresso já merece. Não grava o save: no meio da run ele ficaria pela metade.
func conferir() -> void:
	_dar(func(c: Dictionary) -> bool: return _merece(c))

## Algo aconteceu na run, com esta quantidade.
func fez(o_que: String, quanto: int) -> void:
	_dar(func(c: Dictionary) -> bool: return c.quando == o_que and quanto >= int(c.valor))

func _dar(serve: Callable) -> void:
	var novas := []
	for c: Dictionary in lista:
		if not (c.id in prog.conquistas) and serve.call(c):
			novas.append(c.id)
	if novas.is_empty():
		return
	prog.conquistas.append_array(novas)
	_entregar(novas)

func _entregar(ids: Array) -> void:
	if ligadas():
		ponte.entregar(ids)

func _merece(c: Dictionary) -> bool:
	var n := int(c.valor)
	match c.quando:
		"quadro": return Quadro.pronto(prog, n)
		"potes": return _comprados(func(_u: Dictionary) -> bool: return true) >= n
		"pote_cheio": return _comprados(func(u: Dictionary) -> bool: return int(u.max) == n and prog.no_teto(u)) > 0
		"ferramentas": return _comprados(func(u: Dictionary) -> bool: return u.moeda == "tinta") >= n
		"pistas": return _pistas() >= n
	return false

func _comprados(serve: Callable) -> int:
	return prog.upgrades.filter(func(u: Dictionary) -> bool: return prog.niveis[u.id] > 0 and serve.call(u)).size()

func _pistas() -> int:
	var s := 0
	for f: Dictionary in prog.fichas:
		s += f.pistas.size()
	return s

# ---------- a run ----------

func nova_run() -> void:
	_tocada = false
	_leves = 0
	_limpou = false
	_limpas = 0
	_acordou = false

func tocou() -> void:
	_tocada = true

func onda_limpa() -> void:
	_limpou = true

## Chegou a onda n: a anterior passou.
func onda_nova(n: int) -> void:
	if n > 1:
		_leves = 0 if _tocada else _leves + 1
		_limpas = _limpas + 1 if _limpou else 0
		fez("ondas_leves", _leves)
		fez("ondas_limpas", _limpas)
	_tocada = false
	_limpou = false

func golpe(estouros: int) -> void:
	fez("golpe", estouros)

func no_acordou() -> void:
	_acordou = true

func no_caiu() -> void:
	if _acordou:
		fez("folego", 1)
