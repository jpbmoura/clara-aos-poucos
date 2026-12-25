class_name Tela
extends Control
## Base das telas fora da run: menu, abertura, chegada de um quadro, carta, fim, créditos e final.
## Quem abre e fecha é atelie.gd. Nada aqui usa o sorteio global, para as partidas simuladas não mudarem.

signal seguir

const CREME := Color("fff1d6")
const OURO := Color("ffd05c")
const AREIA := Color("d3b492")
const FUNDO := Color(0.035, 0.035, 0.043)
const TINTA := Color("3a2430")         ## tinta da caneta, no papel
const FITA := Color("e5322d")

static var fonte: Font = load("res://fontes/Jersey15-Regular.ttf")
static var letra_de_mao: Font = load("res://fontes/Kalam-Regular.woff2")

var prog: Progresso
var musica: Musica
var idade := 0.0                       ## segundos desde que a tela abriu
var acaso := RandomNumberGenerator.new()

func _init() -> void:
	size = Vector2(1920, 1080)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func abrir() -> void:
	idade = 0.0
	visible = true

func fechar() -> void:
	visible = false

## Uma opção mudou por um atalho, com a tela aberta.
func refletir() -> void:
	pass

## Termina de uma vez a animação em curso. Devolve false quando já não há o que adiantar.
func adiantar() -> bool:
	return false

func clicar(_p: Vector2) -> void:
	if not adiantar():
		seguir.emit()

## Mouse em movimento, com ou sem o botão apertado.
func mover(_p: Vector2, _apertado: bool) -> void:
	pass

## Teclado e controle. Devolve true se a tela usou a tecla.
func tecla(_ev: InputEvent) -> bool:
	return false

func _process(dt: float) -> void:
	if visible:
		idade += dt
		passo(dt)
		queue_redraw()

func passo(_dt: float) -> void:
	pass

# ---------- desenho ----------

func txt(s: String, x: float, y: float, tam: int, cor := CREME, larg := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(fonte, Vector2(x, y), s, al, larg, Letra.linha(fonte, s, tam, larg if larg > 0.0 else size.x - 24.0 - x), cor)

func botao(r: Rect2, s: String, cor := OURO, a := 1.0) -> void:
	var em := r.has_point(get_local_mouse_position())
	draw_rect(Rect2(r.position + Vector2(6, 8), r.size), Color(FUNDO, 0.5 * a))
	draw_rect(r, Color(cor if em else cor.darkened(0.12), a))
	draw_string(fonte, r.position + Vector2(0, r.size.y * 0.5 + 15), s, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 44, Color(FUNDO, a))

## Convite para clicar, pulsando devagar.
func dica(s: String, y: float, desde: float) -> void:
	var a := clampf((idade - desde) * 2.0, 0.0, 1.0)
	txt(s, 0, y, 38, Color(OURO, a * (0.72 + 0.28 * sin(idade * 3.2))), 1920, HORIZONTAL_ALIGNMENT_CENTER)

## 0 a 1 entre os instantes a e b da tela, com começo e fim suaves.
func trecho(a: float, b: float) -> float:
	return smoothstep(a, b, idade)

## Chega ao lugar passando um pouco dele e volta.
static func pousar(k: float) -> float:
	var x := clampf(k, 0.0, 1.0) - 1.0
	return 1.0 + 2.3 * x * x * x + 1.3 * x * x
