class_name Controle
## O pincel movido pela alavanca esquerda ou pelas setas do controle. Só na run; nos menus valem as ações ui_*.

const ZONA := 0.18             ## abaixo disto a alavanca está solta
const VELOZ := 1500.0          ## unidades do mundo por segundo, com a alavanca no fim

## Quanto o pincel anda neste quadro.
static func passo(dt: float) -> Vector2:
	var a := Vector2.ZERO
	for id in Input.get_connected_joypads():
		a += Vector2(Input.get_joy_axis(id, JOY_AXIS_LEFT_X), Input.get_joy_axis(id, JOY_AXIS_LEFT_Y))
		a += Vector2(
			float(Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_RIGHT)) - float(Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_LEFT)),
			float(Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_DOWN)) - float(Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_UP)))
	return curva(a) * VELOZ * dt

## Tira a folga do centro e dá precisão perto dele: meia alavanca anda bem menos que a metade.
static func curva(a: Vector2) -> Vector2:
	var forca := clampf((a.length() - ZONA) / (0.95 - ZONA), 0.0, 1.0)
	return a.normalized() * pow(forca, 1.6)
