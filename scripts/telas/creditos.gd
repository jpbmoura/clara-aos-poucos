class_name Creditos
extends Tela
## Créditos rolando sobre a parede da casa. Quem está neles e com que palavras: dados/creditos.json.

const VELOCIDADE := 78.0       ## pixels por segundo

var _linhas: Array = []        ## [texto, y, tamanho, cor]
var _total := 0.0
var _y := 0.0
var _segura := false
var _sala: Texture2D = load("res://arte/sala.png")

func abrir() -> void:
	super()
	_linhas.clear()
	_y = 0.0
	var y := 0.0
	var d: Dictionary = (load("res://dados/creditos.json") as JSON).data
	_linhas.append([tr("TITULO"), y, 120, CREME])
	y += 190.0
	for parte: Dictionary in d.partes:
		_linhas.append([parte.titulo, y, 34, OURO])
		y += 62.0
		for l: String in parte.linhas:
			for pedaco in _caber(l, 46):
				_linhas.append([pedaco, y, 46, CREME])
				y += 58.0
		y += 66.0
	_linhas.append([tr("CREDITOS_LICENCA_GODOT"), y, 34, OURO])
	y += 56.0
	for l in Engine.get_license_text().split("\n"):
		_linhas.append([l, y, 26, AREIA])
		y += 32.0
	y += 420.0
	_linhas.append([tr("CREDITOS_OBRIGADO"), y, 64, CREME])
	_total = y

func _caber(s: String, tam: int) -> Array:
	var r := []
	var l := ""
	for p in s.split(" "):
		if l != "" and fonte.get_string_size(l + " " + p, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > 1300.0:
			r.append(l)
			l = p
		else:
			l = p if l == "" else l + " " + p
	return r + [l]

func passo(dt: float) -> void:
	_segura = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_action_pressed("ui_accept")
	# a última linha para no meio da tela
	_y = minf(_y + dt * VELOCIDADE * (6.0 if _segura and idade > 0.5 else 1.0), _total + 560.0)

func acabou() -> bool:
	return _y >= _total + 560.0

## Segurar acelera; só sai pelo Esc, pelo aviso no canto ou no fim.
func clicar(p: Vector2) -> void:
	if acabou() or Rect2(1500, 990, 400, 80).has_point(p):
		seguir.emit()

func tecla(ev: InputEvent) -> bool:
	if ev.is_action_pressed("ui_cancel") or (acabou() and ev.is_action_pressed("ui_accept")):
		seguir.emit()
		return true
	return ev.is_action("ui_accept")

func _draw() -> void:
	draw_texture_rect(_sala, Rect2(0, 0, 1920, 1080), false, Color(0.32, 0.32, 0.36))
	for l: Array in _linhas:
		var y: float = 1100.0 + l[1] - _y
		if y < -60.0 or y > 1160.0:
			continue
		var a := clampf(minf(y / 220.0, (1080.0 - y) / 200.0), 0.0, 1.0)
		if acabou():
			a = 1.0
		txt(l[0], 0, y, l[2], Color(l[3], a), 1920, HORIZONTAL_ALIGNMENT_CENTER)
	txt(tr("CREDITOS_SAIR"), 1500, 1040, 34, Color(AREIA, 0.8), 360, HORIZONTAL_ALIGNMENT_RIGHT)
