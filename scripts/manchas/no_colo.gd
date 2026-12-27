extends "res://scripts/manchas/no.gd"
## O nó de O Colo: fechado, nada o fere e ele não fere. Abre quando o cursor fica parado perto dele, e volta a se fechar
## um tempo depois. Na segunda metade da vida, fica aberto por mais tempo (GDD, "O nó"). Só atira aberto,
## e o que ele atira vai e volta para o colo dele (laco.gd).
## Números em dados/ondas.json, em tipos.no_colo:
##   perto    distância máxima do cursor, em unidades do mundo
##   parado   velocidade do cursor que ainda conta como parado, em unidades por segundo
##   calma    segundos parado até abrir
##   aberto   [batidas aberto, o mesmo na segunda metade]

var calma := 0.0               ## de 0 a 1: quanto falta para abrir; o desenho também usa
var _d: Dictionary
var _antes := Vector2.INF
var _ate := 0.0                ## batida em que se fecha

func ao_nascer() -> void:
	_d = campo.regras.tipos.no_colo
	fechada = true
	fere = false
	_antes = campo.alvo

func mover(dt: float, _dir: Vector2, dist: float) -> void:
	var quer := campo.casa_no + Vector2(sin(idade * 0.5) * 46.0, sin(idade * 0.9) * 16.0)
	v = (quer - p) * 3.0
	var mexeu := campo.alvo.distance_to(_antes) / dt
	_antes = campo.alvo
	if not fechada:
		if campo.batida >= _ate:
			fechada = true
			fere = false
			calma = 0.0
		return
	# mexer não zera: só devolve aos poucos, para uma mão que treme também conseguir
	var quieto := mexeu < float(_d.parado) and dist < float(_d.perto)
	calma = clampf(calma + (dt if quieto else -dt * 0.6) / float(_d.calma), 0.0, 1.0)
	if calma >= 1.0:
		fechada = false
		fere = true
		_ate = campo.batida + float(_d.aberto[0 if hp > cheio * 0.5 else 1])

func compasso(tempo: int) -> void:
	if tempo == 0 and not fechada:
		disparar(6 if hp > cheio * 0.5 else 8, "laco")
