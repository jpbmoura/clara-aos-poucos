extends "res://scripts/manchas/no.gd"
## O nó de A Estação: corre por trás das janelas do trem e só uma está aberta. Nas fechadas nada o fere. A janela da
## vez acende antes de ele chegar. Na segunda metade da vida, muda a cada compasso (GDD, "O nó").
## Números em dados/ondas.json, em tipos.no_janela:
##   janelas   centro de cada janela na horizontal, em blocos
##   altura    centro delas na vertical, em blocos
##   tamanho   [largura, altura] de cada uma, em blocos
##   viagem    batidas que ele leva até a janela aberta
##   fica      [compassos em cada janela, o mesmo na segunda metade]

var aberta := 2                ## o desenho também usa
var _d: Dictionary
var _de := Vector2.ZERO
var _saiu := 0.0
var _resta := 0

func ao_nascer() -> void:
	_d = campo.regras.tipos.no_janela
	p = janela(aberta).get_center()
	_de = p
	_saiu = campo.batida
	_resta = int(_d.fica[0])

func janela(k: int) -> Rect2:
	var t := Vector2(_d.tamanho[0], _d.tamanho[1]) * Parede.LADO
	return Rect2(Vector2(_d.janelas[k], _d.altura) * Parede.LADO - t * 0.5, t)

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	var k := clampf((campo.batida - _saiu) / float(_d.viagem), 0.0, 1.0)
	var quer := _de.lerp(janela(aberta).get_center(), smoothstep(0.0, 1.0, k))
	fechada = k < 0.9
	fere = not fechada
	v = ((quer - p) / dt).limit_length(3000.0)

func compasso(tempo: int) -> void:
	if tempo == 2 and not fechada:
		disparar(8 if hp > cheio * 0.5 else 12)
	if tempo != 0:
		return
	_resta -= 1
	if _resta > 0:
		return
	_resta = int(_d.fica[0 if hp > cheio * 0.5 else 1])
	_de = p
	_saiu = campo.batida
	aberta = (aberta + 1 + randi() % (_d.janelas.size() - 1)) % int(_d.janelas.size())
