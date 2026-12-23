extends "res://scripts/manchas/no.gd"
## O nó de O Baile: gira em torno do clarão da pista e troca de sentido a cada compasso. Na segunda metade da vida,
## duas vezes por compasso (GDD, "O nó"). Atira quando para, na troca. Números em dados/ondas.json, em tipos.no_roda:
##   raios   [largura, altura] da volta, em unidades do mundo
##   volta   velocidade máxima do giro, em radianos por segundo; a segunda metade usa a segunda

const Roda := preload("res://scripts/manchas/roda.gd")
var _d: Dictionary
var _giro := -PI / 2.0
var _abre := 0.0               ## sai do clarão e chega à volta aos poucos

func ao_nascer() -> void:
	_d = campo.regras.tipos.no_roda

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	var ferido := hp <= cheio * 0.5
	_abre = move_toward(_abre, 1.0, dt)
	_giro += Roda.compassado(_d.volta[1 if ferido else 0], campo.batida, 2.0 if ferido else 4.0) * dt
	var quer: Vector2 = campo.casa_no + Vector2(cos(_giro) * float(_d.raios[0]), sin(_giro) * float(_d.raios[1])) * _abre
	v = ((quer - p) / dt).limit_length(1200.0)

func compasso(tempo: int) -> void:
	if tempo == 0:
		disparar(8)
	elif tempo == 2 and hp <= cheio * 0.5:
		disparar(8)
