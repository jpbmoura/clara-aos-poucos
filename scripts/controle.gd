class_name Controle
## O pincel movido pelas alavancas do controle. Só na run; nos menus valem as ações ui_*.

const ZONA := 0.18             ## abaixo disto a alavanca está solta
const VELOZ := 1920.0          ## unidades do mundo por segundo, com a alavanca no fim: cruza o quadro em 1 segundo
const LENTO := 0.25            ## a alavanca direita, para os ajustes finos

## Quanto o pincel anda neste quadro: a alavanca esquerda na velocidade das opções, a direita bem mais devagar.
static func passo(dt: float) -> Vector2:
	var fator := pow(2.0, (Opcoes.velocidade - 5) / 5.0)
	return (alavanca(JOY_AXIS_LEFT_X) * fator + alavanca(JOY_AXIS_RIGHT_X) * LENTO) * VELOZ * dt

## A alavanca que começa neste eixo, somados todos os controles ligados e já com a curva.
static func alavanca(eixo_x: JoyAxis) -> Vector2:
	var a := Vector2.ZERO
	for id in Input.get_connected_joypads():
		a += Vector2(Input.get_joy_axis(id, eixo_x), Input.get_joy_axis(id, (eixo_x + 1) as JoyAxis))
	return curva(a)

## Tira a folga do centro e dá precisão perto dele: meia alavanca anda bem menos que a metade.
static func curva(a: Vector2) -> Vector2:
	var forca := clampf((a.length() - ZONA) / (0.95 - ZONA), 0.0, 1.0)
	return a.normalized() * pow(forca, 1.6)
