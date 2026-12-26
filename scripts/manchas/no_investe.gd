extends "res://scripts/manchas/no.gd"
## O nó de O Casamento, o primeiro chefe: mira no cursor e investe até bater na borda, onde fica tonto e sofre o dobro.
## Números em dados/ondas.json, em tipos.no_investe:
##   cada     compassos entre uma investida e outra: [primeira metade da vida, segunda]
##   corre    velocidade da investida, em unidades por segundo
##   tonta    segundos parado depois de bater
##   tiros    pingos por compasso, menos que os dos outros: é a primeira luta

var _d: Dictionary
var _falta := 0
var _corre := false

func ao_nascer() -> void:
	_d = campo.regras.tipos.no_investe
	_falta = int(_d.cada[0])

func mover(dt: float, dir: Vector2, dist: float) -> void:
	if _corre:
		if not Manchas.TELA.grow(-meia * 0.5 - 2.0).has_point(p):
			_corre = false
			encalhe = float(_d.tonta)
			v = Vector2.ZERO
	elif mira != Vector2.ZERO:
		v *= exp(-6.0 * dt)
	elif v.length() < 1.0:                 # passou a tontura: volta a andar
		v = dir * veloz
	else:
		super(dt, dir, dist)

func compasso(tempo: int) -> void:
	if encalhe > 0.0 or _corre:
		return
	if tempo == 0 and mira != Vector2.ZERO:
		v = mira * float(_d.corre)
		mira = Vector2.ZERO
		_corre = true
		return
	if tempo == 0:
		_falta -= 1
	if tempo == 2 and _falta <= 0:
		_falta = int(_d.cada[0 if hp > cheio * 0.5 else 1])
		mira = (campo.alvo - p).normalized()
		return
	if tempo == 0:
		disparar(int(_d.tiros[0 if hp > cheio * 0.5 else 1]))
