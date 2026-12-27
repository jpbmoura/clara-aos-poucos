extends "res://scripts/manchas/no.gd"
## O nó de O Berço: um móbile. Peças giram presas a ele por fios e o protegem; sem nenhuma, ele sofre o dano inteiro até
## elas voltarem. Na segunda metade da vida também chama vernizes, cuja descarga ajuda a derrubar as peças.
## Números em dados/ondas.json, em tipos.no_mobile:
##   pecas      quantas giram em volta
##   raio       distância delas, em unidades do mundo
##   volta      velocidade do giro, em radianos por segundo
##   protege    parte do dano que passa enquanto resta alguma
##   descoberta compassos sem peças até o móbile se refazer

var _d: Dictionary
var _pecas: Array[Mancha] = []
var _espera := 0

func ao_nascer() -> void:
	_d = campo.regras.tipos.no_mobile
	_armar()

func _armar() -> void:
	_espera = 0
	for k in int(_d.pecas):
		var m := campo.criar("peca", p)
		m.nasce = maxf(nasce, 0.8)
		m.dono = self
		m.lugar = TAU * k / float(_d.pecas)
		m.p = m.onde()
		m.pino = p
		_pecas.append(m)
	resguardo = float(_d.protege)

func mover(dt: float, dir: Vector2, dist: float) -> void:
	super(dt, dir, dist)
	_pecas = _pecas.filter(func(m: Mancha) -> bool: return not m.morta)
	resguardo = 1.0 if _pecas.is_empty() else float(_d.protege)

func compasso(tempo: int) -> void:
	super(tempo)
	if tempo != 0:
		return
	if _pecas.is_empty():
		_espera += 1
		if _espera > int(_d.descoberta):
			_armar()
	if hp <= cheio * 0.5:
		_chamar()

## Um verniz por compasso perto dele, até três por vez.
func _chamar() -> void:
	if campo.lista.filter(func(m: Mancha) -> bool: return m.tipo == "verniz").size() < 3:
		campo.criar("verniz", (p + Vector2.from_angle(randf() * TAU) * 260.0).clamp(Manchas.TELA.position, Manchas.TELA.end))
