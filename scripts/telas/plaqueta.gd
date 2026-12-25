class_name Plaqueta
extends Control
## A placa de latão da moldura: o nome do quadro se limpa e o ano corre até o certo.

var _nome := Letreiro.new("", 58, Color("3b2014"), 4.0)
var _baixo := ""
var _de := 0
var _ate := 0
var _t := 0.0
var _y := 0.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	add_child(_nome)

## centro da borda de cima da placa. O ano corre de `de` até `ate`; baixo é uma linha menor, opcional.
func gravar(centro: Vector2, nome: String, de: int, ate: int, baixo := "", espera := 0.0) -> void:
	_nome.tam = 58
	_nome.texto = nome
	_nome.revelar(0.9, espera + 0.3)
	_de = de
	_ate = ate
	_baixo = baixo
	_t = -espera
	var l := maxf(Tela.fonte.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 58).x + 222.0, Tela.fonte.get_string_size(baixo, HORIZONTAL_ALIGNMENT_LEFT, -1, _letra()).x + 90.0)
	size = Vector2(snappedf(l, 6.0), 84.0 if baixo == "" else 120.0)
	position = centro - Vector2(size.x / 2.0, 0)
	_y = position.y
	_nome.position = Vector2(42, 14)
	visible = true
	_process(0.0)

## A letra chinesa é mais alta: se crescesse, encostaria no nome.
func _letra() -> int:
	return 34 if Idioma.atual == "zh" else Letra.alvo(34)

func completar() -> void:
	_t = 10.0
	_nome.completar()

func pronto() -> bool:
	return _t > 2.0

func _process(dt: float) -> void:
	if not visible:
		return
	_t += dt
	var k := clampf(_t / 0.35, 0.0, 1.0)
	modulate.a = k
	position.y = _y + (1.0 - k) * 24.0
	queue_redraw()

func ano() -> int:
	var k := clampf((_t - 0.4) / 1.4, 0.0, 1.0)
	return roundi(lerpf(_de, _ate, 1.0 - pow(1.0 - k, 3.0)))

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(Rect2(6, 9, size.x, size.y), Color(Bancada.BREU, 0.7))
	draw_rect(r, Color("7a4a28"))
	draw_rect(r.grow(-6), Color("d69246"))
	draw_rect(Rect2(6, 6, size.x - 12, 6), Color("ffd98a"))
	draw_rect(Rect2(6, size.y - 12, size.x - 12, 6), Color("a8682f"))
	# um brilho atravessa o latão quando a placa chega
	var x := (_t - 0.2) * 1100.0
	for i in 5:
		var a := x - i * 6.0
		if a > 6.0 and a < size.x - 18.0:
			draw_rect(Rect2(a, 12 + i * (size.y - 24) / 5.0, 12, (size.y - 24) / 5.0), Color(1, 0.95, 0.8, 0.5))
	for c: Vector2 in [Vector2(18, size.y / 2.0 - 5), Vector2(size.x - 28, size.y / 2.0 - 5)]:
		draw_rect(Rect2(c, Vector2(10, 10)), Color("7a4a28"))
		draw_rect(Rect2(c, Vector2(5, 5)), Color("ffd98a"))
	draw_string(Tela.fonte, Vector2(size.x - 150, 60), str(ano()), HORIZONTAL_ALIGNMENT_LEFT, -1, 58, Color("6b3a1c"))
	if _baixo != "":
		draw_string(Tela.fonte, Vector2(0, 100), _baixo, HORIZONTAL_ALIGNMENT_CENTER, size.x, _letra(), Color("5a2f18"))
