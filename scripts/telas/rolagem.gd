class_name Rolagem
extends Tela
## Texto que sobe sobre a parede da casa. Créditos e licenças só montam as linhas.

const VELOCIDADE := 78.0       ## pixels por segundo

var _linhas: Array = []        ## [texto, y, tamanho, cor]
var _total := 0.0              ## y da última linha
var _parada := 540.0           ## altura da tela em que a última linha para
var _y := 0.0
var _segura := false
var _sala: Texture2D = load("res://arte/sala.png")

func abrir() -> void:
	super()
	_linhas.clear()
	_y = 0.0
	_montar()
	_total = _linhas.back()[1]

func _montar() -> void:
	pass

func _fim() -> float:
	return _total + 1100.0 - _parada

func passo(dt: float) -> void:
	_segura = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_action_pressed("ui_accept")
	_y = minf(_y + dt * VELOCIDADE * (6.0 if _segura and idade > 0.5 else 1.0), _fim())

func acabou() -> bool:
	return _y >= _fim()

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
		txt(l[0], 0, y, l[2], Color(l[3], a), 1920, HORIZONTAL_ALIGNMENT_CENTER)
	txt(tr("CREDITOS_SAIR"), 1500, 1040, 34, Color(AREIA, 0.8), 360, HORIZONTAL_ALIGNMENT_RIGHT)
