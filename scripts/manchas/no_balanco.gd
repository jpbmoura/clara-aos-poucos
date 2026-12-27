extends "res://scripts/manchas/no.gd"
## O nó de O Quintal: o próprio balanço, preso ao galho. Quanto mais ferido, mais alto vai, e na segunda metade da vida
## chega ao alto da tela (GDD, "O nó"). Atira nas pontas do arco e, sacudindo o galho, derruba folhas do alto. Números em dados/ondas.json, em tipos.no_balanco:
##   pino     onde a corda se prende, em blocos
##   corda    comprimento, em unidades do mundo
##   angulos  abertura com a vida cheia, na metade e daí em diante, em radianos
##   folhas   quantas caem por compasso: [primeira metade da vida, segunda]

var _d: Dictionary
var _abre := 0.0

func ao_nascer() -> void:
	_d = campo.regras.tipos.no_balanco
	pino = Vector2(_d.pino[0], _d.pino[1]) * Parede.LADO
	p = pino + Vector2(0, _d.corda)

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	var vida := hp / cheio
	var quer: float = lerpf(_d.angulos[1], _d.angulos[0], vida * 2.0 - 1.0) if vida > 0.5 else float(_d.angulos[2])
	_abre = move_toward(_abre, quer, dt * 0.5)
	balancar(_d.corda, _abre, _d.batidas, dt)

func compasso(tempo: int) -> void:
	if tempo == 2:
		disparar(6 if hp > cheio * 0.5 else 10)
	elif tempo == 0:
		chover(int(_d.folhas[0 if hp > cheio * 0.5 else 1]))

func onde_bater() -> Vector2:
	var longe := Vector2(sin(_abre), cos(_abre)) * float(_d.corda)
	return pino + (longe if campo.alvo.x > pino.x else longe * Vector2(-1, 1))
