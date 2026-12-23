class_name Fim
extends Tela
## Fim do que existe por enquanto: as telas do último quadro lado a lado, na parede da casa, e o convite para o próximo.

signal menu
signal creditos

var _titulo := Letreiro.new("", 90)
var _convite := Letreiro.new("", 50, OURO)
var _telas: Array[Texture2D] = []
var _sala: Texture2D = load("res://arte/sala.png")

func _ready() -> void:
	add_child(_titulo.centrar(40))
	add_child(_convite.centrar(808))

func abrir() -> void:
	super()
	_titulo.texto = tr("FIM_TITULO")
	_convite.texto = tr("FIM_CONVITE")
	_titulo.revelar(0.9, 0.4)
	_convite.revelar(1.4, 2.2)
	_telas.clear()
	for i in 2:
		_telas.append(load(prog.quadros[prog.quadros.size() - 2 + i].verdadeira))

func adiantar() -> bool:
	if _convite.pronto():
		return false
	idade = maxf(idade, 3.6)
	_titulo.completar()
	_convite.completar()
	return true

func _bt_menu() -> Rect2:
	return Rect2(700, 910, 520, 84)

func _bt_creditos() -> Rect2:
	return Rect2(700, 1010, 520, 50)

func clicar(p: Vector2) -> void:
	if adiantar():
		return
	if _bt_menu().has_point(p):
		menu.emit()
	elif _bt_creditos().has_point(p):
		creditos.emit()

func tecla(ev: InputEvent) -> bool:
	if ev.is_action_pressed("ui_accept") or ev.is_action_pressed("ui_cancel"):
		if not adiantar():
			menu.emit()
		return true
	return false

func _draw() -> void:
	draw_texture_rect(_sala, Rect2(0, 0, 1920, 1080), false, Color(0.55, 0.55, 0.6) * trecho(0.0, 0.6))
	var a := trecho(0.5, 1.1)
	Quadro.moldura(self, Rect2(120, 200, 1680, 472), 36, a)
	for i in 2:
		var f: Dictionary = prog.fichas[prog.fichas.size() - 2 + i]
		var r := Rect2(120 + i * 840, 200, 840, 472)
		var l := trecho(0.7 + i * 0.7, 1.5 + i * 0.7)
		draw_texture_rect(_telas[i], r, false, Color(l, l, l))
		txt(tr("FIM_TELA") % [i + 1, f.runs, roundi(f.segundos / 60.0), f.onda], r.position.x, 764, 34, Color(AREIA, l), r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	var b := trecho(3.0, 3.5)
	if b > 0.0:
		botao(_bt_menu(), tr("FIM_MENU"), OURO, b)
		txt(tr("MENU_CREDITOS"), 700, 1046, 36, Color(CREME if _bt_creditos().has_point(get_local_mouse_position()) else AREIA, b), 520, HORIZONTAL_ALIGNMENT_CENTER)
