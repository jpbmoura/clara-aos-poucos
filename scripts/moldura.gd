class_name Moldura
extends TextureRect
## A moldura de madeira em volta da parede. Também esconde o que passa da borda: a tela que desliza e as manchas submersas.
## É provisória, desenhada por código na grade da arte (320x180); a definitiva pode ser um PNG com o mesmo buraco no meio.

const ESPESSURA := Vector2(96, 54)     ## em pixels da tela de 1920x1080
const ESCALA := 0.9                    ## o que sobra para a parede: cada bloco ocupa 18 pixels exatos, e a pintura, 6 por pixel
const PIXEL := 6
## [até onde vai, da borda de fora (0) para a de dentro (1), cor]
const TONS := [[0.10, "1e0e14"], [0.24, "5e3028"], [0.36, "9c5430"], [0.46, "d69246"], [0.54, "ffd06e"], [0.68, "c4783a"], [0.84, "783c2e"], [0.93, "421e26"], [1.0, "140a10"]]

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	position = -ESPESSURA / ESCALA
	size = Vector2(1920, 1080) / ESCALA
	texture = _desenhar()

## Da tela para as medidas do mundo, onde a parede vai de (0, 0) a (1920, 1080).
static func para_mundo(p: Vector2) -> Vector2:
	return (p - ESPESSURA) / ESCALA

func _desenhar() -> ImageTexture:
	var larg := 1920 / PIXEL
	var alt := 1080 / PIXEL
	var borda := Vector2i(ESPESSURA) / PIXEL
	var im := Image.create_empty(larg, alt, false, Image.FORMAT_RGBA8)
	for y in alt:
		for x in larg:
			var perto := Vector2(mini(x, larg - 1 - x) / float(borda.x), mini(y, alt - 1 - y) / float(borda.y))
			var k := minf(perto.x, perto.y)
			if k >= 1.0:
				continue
			var cor := Color.BLACK
			for t: Array in TONS:
				if k < t[0]:
					cor = Color(t[1])
					break
			# a luz vem de cima e da esquerda
			var sombra := (y > alt / 2) if perto.y < perto.x else (x > larg / 2)
			im.set_pixel(x, y, Color(cor * 0.78, 1.0) if sombra else cor)
	return ImageTexture.create_from_image(im)
