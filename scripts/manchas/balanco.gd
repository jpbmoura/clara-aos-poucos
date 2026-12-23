extends Mancha
## Balança presa por uma corda ao alto. Passa depressa no meio do arco, na batida forte, e para um instante em cada
## ponta, duas batidas depois: é ali que se acerta. O pino anda devagar na direção do cursor.
## PROPOSTA, sem aprovação de Jota. Tudo que dá para ajustar está em dados/ondas.json, em tipos.balanco:
##   corda    [curta, comprida], em unidades do mundo (20 = um bloco)
##   angulo   quanto abre para cada lado, em radianos
##   batidas  duração da ida e volta; múltiplo de 8 para as pontas caírem na batida
## veloz é a velocidade do pino.

const ALTO := 20.0             ## o pino fica logo abaixo da moldura
var _d: Dictionary
var _corda := 0.0
var _lado := 1.0
var _abre := 0.0               ## começa parada embaixo e abre o arco aos poucos

func _init() -> void:
	cor = Manchas.VERDE
	empilha = true

func ao_nascer() -> void:
	_d = campo.regras.tipos.balanco
	_corda = clampf(p.y - ALTO, _d.corda[0], _d.corda[1])
	_lado = 1.0 if vgiro > 0.0 else -1.0
	pino = Vector2(p.x, ALTO)
	p = pino + Vector2(0, _corda)

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	_abre = move_toward(_abre, _d.angulo, dt * float(_d.angulo) / 1.5)
	pino.x = move_toward(pino.x, campo.alvo.x, veloz * dt)
	balancar(_corda, _abre * _lado, _d.batidas, dt)

## A ponta do arco mais perto do cursor.
func onde_bater() -> Vector2:
	var longe := Vector2(sin(_abre), cos(_abre)) * _corda
	return pino + (longe if campo.alvo.x > pino.x else longe * Vector2(-1, 1))
