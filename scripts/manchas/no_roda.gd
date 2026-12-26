extends "res://scripts/manchas/no.gd"
## O nó de O Baile: gira em torno do clarão da pista e troca de sentido a cada compasso. Na segunda metade da vida,
## duas vezes por compasso (GDD, "O nó"). Atira quando para, na troca. Dança com vultos iguais a ele, que não atiram; de
## tempos em tempos todos se juntam no clarão, trocam de lugar e saem de novo. Números em dados/ondas.json, em tipos.no_roda:
##   raios   [largura, altura] da volta, em unidades do mundo
##   volta   velocidade máxima do giro, em radianos por segundo; a segunda metade usa a segunda
##   vultos  quantos falsos: [primeira metade da vida, segunda]
##   troca   compassos entre uma troca de lugares e outra

const Roda := preload("res://scripts/manchas/roda.gd")
var _d: Dictionary
var _giro := -PI / 2.0
var _abre := 0.0               ## sai do clarão e chega à volta aos poucos
var _lugar := 0
var _postos := 1
var _compassos := 0
var _juntando := false

func ao_nascer() -> void:
	_d = campo.regras.tipos.no_roda
	_sortear()

## Todos no clarão: refaz os vultos que faltam e sorteia o posto de cada um.
func _sortear() -> void:
	var vultos := campo.lista.filter(func(m: Mancha) -> bool: return m.tipo == "vulto" and not m.morta)
	while vultos.size() < int(_d.vultos[0 if hp > cheio * 0.5 else 1]):
		var m := campo.criar("vulto", p)
		m.espelho = self
		m.nasce = nasce
		m.meia = meia
		m.vgiro = vgiro
		m.idade = idade
		vultos.append(m)
	_postos = vultos.size() + 1
	_lugar = randi() % _postos
	for k in vultos.size():
		vultos[k].lugar = (_lugar + k + 1) % _postos
		vultos[k].p = p

func na_roda(posto: int) -> Vector2:
	var g := _giro + TAU * posto / _postos
	return campo.casa_no + Vector2(cos(g) * float(_d.raios[0]), sin(g) * float(_d.raios[1])) * _abre

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	var ferido := hp <= cheio * 0.5
	_abre = move_toward(_abre, 0.0 if _juntando else 1.0, dt * (1.6 if _juntando else 1.0))
	if _juntando and _abre <= 0.0:
		_juntando = false
		_sortear()
	_giro += Roda.compassado(_d.volta[1 if ferido else 0], campo.batida, 2.0 if ferido else 4.0) * dt
	v = ((na_roda(_lugar) - p) / dt).limit_length(1200.0)

func compasso(tempo: int) -> void:
	if tempo == 0:
		disparar(8)
		_compassos += 1
		if _compassos >= int(_d.troca):
			_compassos = 0
			_juntando = true
	elif tempo == 2 and hp <= cheio * 0.5:
		disparar(8)
