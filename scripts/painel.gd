class_name Painel
extends Control
## O que se lê durante a run, encaixado nas faixas de cima e de baixo da moldura: nada cobre a pintura.
## Desenhado na grade da moldura, 6 pixels da tela por pixel. jogo.gd só preenche os valores.

const PX := 6.0
const TOPO := 12.0                      ## onde começa a faixa lisa de cima, de cinco pixels
const BASE := 1038.0                    ## e a de baixo
const LIMPO := Rect2(282, TOPO, 288, 30)      ## à esquerda cabe até "Oleada 128"
const FRASCO := Rect2(690, TOPO, 540, 30)
const NO := Rect2(600, BASE, 720, 30)
const ICONE := Vector2(1794, TOPO + 15)       ## para onde voam os pixels ganhos
const TAM := 42
const TAM_GRANDE := 50                         ## com o texto grande: o que a faixa da moldura comporta
const CREME := Color("fff1d6")
const OURO := Color("ffd05c")
const AGUA := Color("4fcdbf")
const ALERTA := Color("ff8a4a")
const VAZIO := Color("120810")

var limpo := 0.0              ## fração limpa da tela, já suavizada
var limpo_antes := 0.0        ## onde ela estava no começo da run
var porcento := 0
var onda := 1
var com_solvente := true      ## falso nos primeiros passos, quando o tempo ainda não corre
var solvente := 1.0
var evapora := 1.0            ## quantas vezes mais depressa o solvente some
var pouco := false            ## últimos segundos
var ferido := 0.0
var brilho := 0.0             ## pulso da batida
var ganho := 0.0
var pulo := 0.0
var anil := 0
var no := -1.0                ## vida do nó; negativa quando ele não está na tela
var nome_no := ""
var _fonte: Font = load("res://fontes/Jersey15-Regular.ttf")

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(1920, 1080)      # sem tamanho, o Godot deixa de desenhar o painel quando a tela treme

func _draw() -> void:
	if com_solvente:
		_texto(tr("RUN_ONDA") % onda, 108, TOPO, CREME, false, 1.0, LIMPO.position.x - 108.0)
		var cor := AGUA.lerp(Manchas.PERIGO, ferido)
		if pouco:
			cor = ALERTA.lerp(CREME, brilho * 0.6)
		_barra(FRASCO, solvente, cor)
		_bolhas(FRASCO, solvente, cor)
	_barra(LIMPO, limpo, OURO, limpo_antes)
	_texto("%d%%" % porcento, LIMPO.end.x + 18, TOPO, CREME, false, 1.0, FRASCO.position.x - LIMPO.end.x - 18.0)
	_moeda(ICONE, OURO)
	var x := _texto(Progresso.numero(roundf(ganho)), ICONE.x - 24, TOPO, OURO, true, 1.0 + 0.14 * pulo)
	if anil > 0:
		_moeda(Vector2(x - 54, ICONE.y), Manchas.ANIL)
		_texto(str(anil), x - 78, TOPO, Manchas.ANIL, true)
	if no >= 0.0:
		_texto(nome_no, NO.position.x - 18, BASE, Manchas.ANIL, true)
		_barra(NO, no, Manchas.ANIL)

## Escreve na faixa que começa em y e devolve a ponta livre. À direita, x é onde o texto termina.
func _texto(t: String, x: float, y: float, cor: Color, direita := false, escala := 1.0, larg := 460.0) -> float:
	var tam := Letra.linha(_fonte, t, TAM, larg, TAM_GRANDE)
	var l := _fonte.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	draw_set_transform(Vector2(x, y + 15.0), 0.0, Vector2.ONE * escala)
	var p := Vector2(-l if direita else 0.0, tam * 0.31)
	draw_string_outline(_fonte, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 10, VAZIO)
	draw_string(_fonte, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)
	draw_set_transform(Vector2.ZERO)
	return x - l if direita else x + l

func _moeda(c: Vector2, cor: Color) -> void:
	var r := Rect2(c - Vector2(12, 12), Vector2(24, 24))
	draw_rect(r.grow(PX), VAZIO)
	draw_rect(r, cor)
	draw_rect(Rect2(r.position + Vector2(0, 18), Vector2(24, 6)), cor.darkened(0.3))
	draw_rect(Rect2(r.position, Vector2(12, 6)), cor.lightened(0.55))

func _faixa(r: Rect2, x: float, y: int, l: float, alt: int, cor: Color) -> void:
	if l > 0.0:
		draw_rect(Rect2(r.position.x + x, r.position.y + y * PX, l, alt * PX), cor)

## O solvente que ferve: quanto mais depressa ele some, mais bolhas sobem na canaleta.
func _bolhas(r: Rect2, k: float, cor: Color) -> void:
	var l := (r.size.x - 24.0) * k
	for i in mini(ceili((evapora - 1.0) * 4.0), 16):
		var t := Time.get_ticks_msec() * 0.002 + i * 0.37
		var x := snappedf(fposmod((i * 7 + floorf(t) * 3) * 37.0, r.size.x - 30.0), PX)
		if x < l - PX:
			_faixa(r, 12 + x, 3 - int(fposmod(t, 1.0) * 3.0), PX, 1, cor.lerp(CREME, 0.8))

## Canaleta aberta na madeira e cheia de tinta, com ponteiras de latão. A marca é um risco que atravessa.
func _barra(r: Rect2, k: float, cor: Color, marca := -1.0) -> void:
	k = clampf(k, 0.0, 1.0)
	_faixa(r, 0, 0, r.size.x, 5, VAZIO)
	var l := (r.size.x - 24.0) * k
	_faixa(r, 12, 1, l, 3, cor)
	_faixa(r, 12, 1, l, 1, cor.lightened(0.45))
	_faixa(r, 12, 3, l, 1, cor.darkened(0.3))
	for x: float in [0.0, r.size.x - 12.0]:
		_faixa(r, x, 0, 12, 5, Color("d69246"))
		_faixa(r, x, 0, 12, 1, Color("ffd98a"))
		_faixa(r, x, 4, 12, 1, Color("8a5136"))
	if marca >= 0.0:
		var x := snappedf((r.size.x - 24.0) * marca, PX) + 9.0
		_faixa(r, x - 6, 0, 18, 5, VAZIO)
		_faixa(r, x, 0, PX, 5, CREME)
