class_name Pincel
extends Node2D
## O quadrado de luz. Cresce até a batida e contrai no golpe.

var meia_px := 90.0
var fase := 0.0          ## 0 logo após o golpe, 1 no próximo
var forte := false       ## o próximo golpe é o forte do compasso
var brilho := 0.0
var solvente := 1.0      ## 0..1; a linha sob o quadrado encurta com ele
var luzes: Array[Vector2] = []   ## posição de cada segunda luz, na tela
var luz_meia := 50.0
var meio := false        ## há golpe também entre as batidas
var molhado := false     ## o centro está na água: o solvente vaza
var ferido := 0.0        ## 1 logo após encostar numa mancha
var ouro := 0.0          ## 1 no golpe dourado ou no acorde
var claroes := 1.0       ## 0..1: a opção "Clarões"
var brasa := 0.0         ## Embalo: 0..1, o quadrado vai acendendo
var calor := 1.0         ## 1 com a mão em movimento; parado, o quadrado se apaga
var _rastro: Array[Vector2] = []
var _luz: Sprite2D

func _ready() -> void:
	var g := Gradient.new()
	g.colors = [Color(1, 0.93, 0.78, 0.5), Color(1, 0.85, 0.6, 0.14), Color(1, 0.8, 0.5, 0)]
	g.offsets = [0.0, 0.42, 1.0]
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 256
	t.height = 256
	_luz = Sprite2D.new()
	_luz.texture = t
	_luz.show_behind_parent = true
	_luz.material = CanvasItemMaterial.new()
	_luz.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add_child(_luz)

func mover(p: Vector2) -> void:
	_rastro.push_front(position)
	if _rastro.size() > 5:
		_rastro.pop_back()
	position = p

func _process(_dt: float) -> void:
	_luz.scale = Vector2.ONE * (2.5 + brilho * 1.1)
	_luz.modulate.a = 0.22 + brilho * 0.30
	queue_redraw()

func _draw() -> void:
	for i in _rastro.size():
		var r := _rastro[i] - position
		if r.length() > 6.0:
			var m := meia_px * (0.95 - i * 0.04)
			draw_rect(Rect2(r - Vector2(m, m), Vector2(m, m) * 2.0), Color(1, 1, 1, 0.10 - i * 0.017), false, 3.0)
	var contrai := 0.20 * exp(-fase * 7.0)
	var cresce := pow(fase, 3.0) * (0.16 if forte else 0.07)
	var m := meia_px * (1.0 - contrai + cresce)
	var ret := Rect2(-m, -m, m * 2.0, m * 2.0)
	var tom := Color.WHITE.lerp(Color("ff9a3c"), brasa * 0.8).lerp(Color("ffd05c"), ouro)
	if brasa > 0.05:
		draw_rect(ret.grow(10.0 + 6.0 * brilho), Color(1.0, 0.5, 0.18, brasa * 0.5), false, 5.0)
	draw_rect(ret, Color(tom, 0.02 + 0.10 * brilho + 0.22 * ouro * claroes))
	draw_rect(ret, Color(tom.darkened(0.35 * (1.0 - calor)), lerpf(0.75, 0.92, calor)), false, 4.0 + 4.0 * brilho + 6.0 * ouro)
	# o ponto frágil: é ele que não pode encostar nas manchas
	var n := Manchas.NUCLEO * (1.0 + ferido * 1.5)
	draw_rect(Rect2(-n - 4, -n - 4, n * 2 + 8, n * 2 + 8), Color(0.03, 0.03, 0.04, 0.9))
	draw_rect(Rect2(-n, -n, n * 2, n * 2), (Manchas.ANIL if molhado else Color.WHITE).lerp(Manchas.PERIGO, ferido))
	for l in luzes:
		var q := l - position
		var k := luz_meia * (1.0 - contrai + cresce)
		draw_rect(Rect2(q - Vector2(k, k), Vector2(k, k) * 2.0), Color(1, 0.82, 0.36, 0.06 + 0.12 * brilho))
		draw_rect(Rect2(q - Vector2(k, k), Vector2(k, k) * 2.0), Color("ffd05c"), false, 3.0 + 3.0 * brilho)
	var cor := Color("6fa8ff") if molhado else Color("4fcdbf") if solvente > 0.25 else Color("ff8a4a")
	var barra := Rect2(-meia_px * solvente, m + 16, meia_px * 2.0 * solvente, 9)
	draw_rect(Rect2(-meia_px - 4, m + 12, meia_px * 2.0 + 8, 17), Color(Painel.VAZIO, 0.8))
	draw_rect(barra, cor)
	draw_rect(Rect2(barra.position, Vector2(barra.size.x, 3)), cor.lightened(0.45))
