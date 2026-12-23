extends Mancha
## Trem de manchas: uma locomotiva e vagões, só na horizontal. O trilho acende antes; na batida forte ele parte, cruza a
## tela depressa e, do outro lado, escolhe outro trilho. Saia da linha e bata nos vagões que passam.
## Sem a locomotiva, os vagões que sobram andam devagar.
## PROPOSTA, sem aprovação de Jota. Tudo que dá para ajustar está em dados/ondas.json, em tipos.trem:
##   vagoes    quantos vão atrás da locomotiva
##   espaco    distância entre um e outro, em unidades do mundo
##   lider     quantas vezes a vida dos vagões, para a locomotiva
##   desvio    até onde o trilho pode ficar da altura do cursor, em unidades do mundo
##   manco     parte da velocidade, sem a locomotiva

enum { LOCOMOTIVA, VAGAO }

const FORA := 70.0             ## quanto para lá da borda o trem espera

var papel := LOCOMOTIVA        ## o desenho também usa
var frente: Mancha             ## quem puxa esta
var parado := 1                ## compassos com o trilho aceso antes de partir; 0 = andando
var lado := 1.0                ## 1 = da esquerda para a direita
var _d: Dictionary

func _init() -> void:
	cor = Manchas.COBRE
	empilha = true
	livre = true

func ao_nascer() -> void:
	_d = campo.regras.tipos.trem
	if frente:
		return
	cheio *= _d.lider
	hp = cheio
	nasce = 0.0
	lado = 1.0 if vgiro > 0.0 else -1.0
	var antes: Mancha = self
	for k in int(_d.vagoes):
		var w := campo.criar(tipo, p)
		w.nasce = 0.0
		w.papel = VAGAO
		w.frente = antes
		w.ao_nascer()
		antes = w
	_escolher_trilho()
	for m in campo.lista:              # todos já nascem fora da tela, na ordem
		if m.tipo == tipo and m.papel == VAGAO and m.puxada_por(self):
			m.p = m.frente.p - Vector2(lado * float(_d.espaco), 0)

func puxada_por(quem: Mancha) -> bool:
	return frente == quem or (frente != null and frente.papel == VAGAO and frente.puxada_por(quem))

func puxa() -> bool:
	return frente == null

func _escolher_trilho() -> void:
	var ocupados := campo.lista.filter(func(m: Mancha) -> bool: return m.tipo == tipo and m != self and m.puxa())
	var y := 0.0
	for k in 8:                        # longe dos outros trilhos, se houver lugar
		y = campo.alvo.y + randf_range(-1.0, 1.0) * float(_d.desvio) * (1.0 + k * 0.4)
		y = clampf(y, Manchas.TELA.position.y + 40.0, Manchas.TELA.end.y - 40.0)
		if ocupados.all(func(m: Mancha) -> bool: return absf(m.p.y - y) > meia * 3.0):
			break
	p = Vector2(-FORA if lado > 0.0 else Parede.LARG * Parede.LADO + FORA, y)
	parado = 1
	v = Vector2.ZERO

func compasso(tempo: int) -> void:
	if puxa() and tempo == 0 and parado > 0:
		parado -= 1

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	while frente and frente.morta:
		if frente.frente == null:      # a da frente do trem caiu: esta assume, já andando
			lado = frente.lado
			parado = frente.parado
		frente = frente.frente
	if frente:
		lado = frente.lado
		v = Vector2(lado * veloz, 0)
		p = frente.p - Vector2(lado * float(_d.espaco), 0) - v * dt
		return
	if parado > 0:
		v = Vector2.ZERO
		return
	v = Vector2(lado * veloz * (1.0 if papel == LOCOMOTIVA else float(_d.manco)), 0)
	var largura := Parede.LARG * Parede.LADO
	var cauda := FORA + float(_d.espaco) * float(_d.vagoes)
	if (p.x - largura if lado > 0.0 else -p.x) > cauda:
		lado = -lado
		_escolher_trilho()

func ao_tocar() -> void:
	pass

func onde_bater() -> Vector2:
	return Vector2(clampf(p.x, 200.0, Parede.LARG * Parede.LADO - 200.0), p.y)
