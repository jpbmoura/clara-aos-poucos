class_name Escrita
extends Control
## Texto escrito à mão, letra por letra: pausa na vírgula, respira no ponto, e a tinta chega molhada e seca.

signal riscou                  ## uma letra acabou de sair da caneta

const PAUSA := { ",": 0.14, ";": 0.2, ":": 0.24, ".": 0.38, "?": 0.42, "!": 0.36 }
const T_LETRA := 0.16          ## segundos para a letra assentar
const T_SECA := 0.9            ## segundos para a tinta secar

var tam := 42
var cor := Tela.TINTA
var fresca := Color("2f62a8")
var velocidade := 44.0         ## letras por segundo
var fonte: Font = Tela.fonte
var t := 0.0
var fim := 0.0                 ## instante em que a última letra sai
var altura := 0.0
var _letras: Array = []        ## [letra, posição, instante]
var _saiu := 0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## Escreve os parágrafos na largura dada. Devolve a altura que o texto ocupa.
func escrever(paragrafos: Array, largura: float, espera := 0.0) -> float:
	_letras.clear()
	_saiu = 0
	t = 0.0
	var hora := espera
	var linha := tam * 1.32
	var y := tam * 0.8
	for par: String in paragrafos:
		for l in _quebrar(par, largura):
			for i in l.length():
				_letras.append([l[i], Vector2(fonte.get_string_size(l.left(i), HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x, y), hora])
				hora += 1.0 / velocidade
				# o ponto no meio de um número ou colado a outro sinal não pede pausa
				if PAUSA.has(l[i]) and (i == l.length() - 1 or l[i + 1] == " "):
					hora += PAUSA[l[i]] * minf(1.0, 44.0 / velocidade)
			hora += 1.0 / velocidade
			y += linha
		y += linha * 0.45
		hora += 0.35
	altura = y - linha * 1.45 + tam * 0.4
	fim = hora
	if Opcoes.texto_na_hora:
		completar()
	queue_redraw()
	return altura

func _quebrar(s: String, largura: float) -> Array[String]:
	var linhas: Array[String] = []
	var l := ""
	for palavra in s.split(" "):
		var nova := palavra if l == "" else l + " " + palavra
		if l != "" and fonte.get_string_size(nova, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > largura:
			linhas.append(l)
			nova = palavra
		l = nova
	linhas.append(l)
	return linhas

func completar() -> void:
	t = fim + T_SECA
	_saiu = _letras.size()

func pronto() -> bool:
	return t >= fim

func _process(dt: float) -> void:
	if t > fim + T_SECA:
		return
	t += dt
	var antes := _saiu
	while _saiu < _letras.size() and _letras[_saiu][2] <= t:
		_saiu += 1
	if _saiu > antes and _letras[_saiu - 1][0] != " ":
		riscou.emit()
	queue_redraw()

func _draw() -> void:
	for i in _saiu:
		var l: Array = _letras[i]
		var v := t - float(l[2])
		var k := clampf(v / T_LETRA, 0.0, 1.0)
		var c := fresca.lerp(cor, clampf(v / T_SECA, 0.0, 1.0))
		c.a = k
		draw_char(fonte, (l[1] as Vector2) + Vector2(0, (1.0 - k) * -tam * 0.18), l[0], tam, c)
