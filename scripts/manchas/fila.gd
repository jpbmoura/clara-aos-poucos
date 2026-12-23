extends Mancha
## Fila: uma líder e as outras atrás, cada uma seguindo a da frente. Sem a líder, as outras se espalham correndo.
## Enquanto a fila anda, a última vale mais: a escolha é desfazer do fim para o começo ou acertar logo a líder.
## PROPOSTA, sem aprovação de Jota. Tudo que dá para ajustar está em dados/ondas.json, em tipos.fila:
##   ponta    meia da líder e da última, que são maiores que as outras
##   quantas  tamanho da fila, com a líder
##   espaco   distância entre uma e outra, em unidades do mundo
##   lider    quantas vezes a vida das outras
##   fim      quantas vezes o valor, para a última
##   corre    quantas vezes a velocidade, depois que se espalham

enum { LIDER, MEIO, ULTIMA, SOLTA }

var papel := LIDER             ## o desenho também usa
var frente: Mancha             ## quem ela segue
var rota := false              ## a líder da fila do nó não persegue: dá voltas pela tela
var _seguida := 0.1            ## acima de zero enquanto alguém vem logo atrás
var _d: Dictionary
var _base := 0.0
var _foge := 0.0

func _init() -> void:
	cor = Manchas.GIZ
	empilha = true

func ao_nascer() -> void:
	entrar(null)
	var antes: Mancha = self
	for k in int(_d.quantas) - 1:
		antes = atras_de(antes, nasce)

## Põe mais uma no fim da fila.
func atras_de(quem: Mancha, aviso: float) -> Mancha:
	var lado := 1.0 if quem.p.x < Manchas.TELA.get_center().x else -1.0
	var m := campo.criar("fila", quem.p - Vector2(lado * campo.regras.tipos.fila.espaco, 0))
	m.nasce = aviso
	m.entrar(quem)
	return m

func entrar(quem: Mancha) -> void:
	_d = campo.regras.tipos.fila
	_base = valor
	frente = quem
	papel = MEIO if quem else LIDER
	if papel == LIDER:
		cheio *= _d.lider
		hp = cheio
		meia = _d.ponta

func mover(dt: float, dir: Vector2, dist: float) -> void:
	_seguida -= dt
	while papel in [MEIO, ULTIMA] and frente.morta:
		if frente.papel == LIDER:
			soltar()
		else:
			frente = frente.frente
	match papel:
		LIDER:
			if rota:
				v = v.lerp((volta(idade) - p).limit_length(veloz * 3.0), minf(1.0, dt * 3.0))
			else:
				v = v.lerp(dir.rotated(sin(idade * 0.9 + vgiro * 5.0) * 1.1) * veloz, minf(1.0, dt * 2.0))
		SOLTA:
			_foge -= dt
			if _foge > 0.0:
				v = Vector2.from_angle(giro) * veloz * float(_d.corre) * 1.6
			else:
				super(dt, dir, dist)
				v = v.limit_length(veloz * float(_d.corre))
		_:
			if frente.papel == SOLTA:
				soltar()
				return
			frente._seguida = 0.1
			papel = MEIO if _seguida > 0.0 else ULTIMA
			meia = _d.ponta if papel == ULTIMA else _d.meia
			valor = _base * (float(_d.fim) if papel == ULTIMA else 1.0)
			v = seguir(self, frente, _d.espaco)

func soltar() -> void:
	papel = SOLTA
	meia = _d.meia
	valor = _base
	veloz *= float(_d.corre)
	vgiro *= 0.3
	_foge = 0.8

## Velocidade de quem anda atrás de outra, mantendo a distância.
static func seguir(quem: Mancha, outra: Mancha, espaco: float) -> Vector2:
	var d := quem.p - outra.p
	return ((outra.p + d.normalized() * espaco - quem.p) * 9.0).limit_length(620.0)

## O caminho da fila do nó: um oito deitado que passa pela tela toda.
static func volta(t: float) -> Vector2:
	return Manchas.TELA.get_center() + Vector2(cos(t * 0.45) * 760.0, sin(t * 0.9) * 330.0)
