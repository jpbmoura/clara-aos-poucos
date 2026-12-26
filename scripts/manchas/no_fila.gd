extends "res://scripts/manchas/no.gd"
## O nó de A Escola: a última de uma fila longa (GDD, "O nó"). A fila o leva pela tela; sem a líder, ele para até outra
## se formar. Na segunda metade da vida a fila se solta e corre, e ele corre junto. Copia o caminho do
## pincel: por onde ele passou, nasce uma borra que fere. Números em dados/ondas.json:
##   quantas   tamanho da fila que o leva
##   espaco    distância até a da frente, em unidades do mundo
##   parado    compassos que ele fica parado quando perde a líder

const Fila := preload("res://scripts/manchas/fila.gd")
var frente: Mancha
var _d: Dictionary
var _espera := 0
var _solto := false

func ao_nascer() -> void:
	_d = campo.regras.tipos.no_fila
	if hp > cheio * 0.5:
		_formar()

func _formar() -> void:
	_espera = 0
	frente = campo.criar("fila", p)
	frente.nasce = 0.6
	frente.rota = true
	frente.entrar(null)
	for k in int(_d.quantas) - 1:
		frente = frente.atras_de(frente, 0.6)

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	if not _solto and hp <= cheio * 0.5:
		_solto = true
		if frente:
			for m in campo.lista:
				if m.tipo == "fila" and m.papel != Fila.SOLTA:
					m.soltar()
		frente = null
	if _solto:
		v = v.lerp((Fila.volta(idade * 1.6) - p).limit_length(veloz * 1.6), minf(1.0, dt * 3.0))
		return
	while frente and frente.morta:
		frente = frente.frente if frente.papel != Fila.LIDER else null
	if frente and frente.papel == Fila.SOLTA:
		frente = null
	if frente:
		frente._seguida = 0.1
		v = Fila.seguir(self, frente, _d.espaco).limit_length(veloz)
	else:
		v *= exp(-5.0 * dt)

func compasso(tempo: int) -> void:
	lembrar()
	if _solto or tempo % 2 == 1:
		copiar()
	if tempo == 0:
		disparar(10 if _solto else 6)
	if tempo != 2 or _solto:
		return
	if frente == null:
		_espera += 1
		if _espera >= int(_d.parado):
			_formar()
	elif campo.lista.filter(func(m: Mancha) -> bool: return m.tipo == "fila").size() < int(_d.quantas):
		frente = frente.atras_de(frente, 0.3)
