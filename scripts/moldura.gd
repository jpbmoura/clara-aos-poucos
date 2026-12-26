class_name Moldura
extends TextureRect
## A moldura de madeira em volta da parede. Também esconde o que passa da borda: a tela que desliza e as manchas submersas.
## O desenho vem de arte-fonte/moldura.py, na grade da arte (320x180).

const ESPESSURA := Vector2(96, 54)     ## em pixels da tela de 1920x1080
const ESCALA := 0.9                    ## o que sobra para a parede: cada bloco ocupa 18 pixels exatos, e a pintura, 6 por pixel
## Os quadros pequenos das outras telas (telas/quadro.gd) usam esta sequência: [até onde vai, da borda de fora (0) para a de dentro (1), cor]
const TONS := [[0.10, "1e0e14"], [0.24, "5e3028"], [0.36, "9c5430"], [0.46, "d69246"], [0.54, "ffd06e"], [0.68, "c4783a"], [0.84, "783c2e"], [0.93, "421e26"], [1.0, "140a10"]]

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	position = -ESPESSURA / ESCALA
	size = Vector2(1920, 1080) / ESCALA
	texture = load("res://arte/moldura.png")

## Da tela para as medidas do mundo, onde a parede vai de (0, 0) a (1920, 1080).
static func para_mundo(p: Vector2) -> Vector2:
	return (p - ESPESSURA) / ESCALA

static func para_tela(p: Vector2) -> Vector2:
	return p * ESCALA + ESPESSURA
