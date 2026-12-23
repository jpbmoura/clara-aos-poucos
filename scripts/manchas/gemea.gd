extends Mancha
## Vem em par, presa a outra por um fio. Se uma estoura sozinha, a outra a refaz: é preciso bater nas duas quase juntas.
## O fio respira com o compasso: comprido nas duas primeiras batidas, curto nas duas últimas, a hora de acertar as duas.
## PROPOSTA, sem aprovação de Jota. Tudo que dá para ajustar está em dados/ondas.json, em tipos.gemea:
##   prazo   segundos para acertar a segunda depois que a primeira cai
##   refaz   parte da vida com que a caída volta
##   fio     [comprido, curto], em unidades do mundo (20 = um bloco)

var _d: Dictionary
var _fio := 0.0

func _init() -> void:
	cor = Manchas.LILAS

func ao_nascer() -> void:
	_d = campo.regras.tipos.gemea
	_fio = _d.fio[0]
	if par:
		return
	var o := campo.criar(tipo, (p + Vector2.from_angle(randf() * TAU) * _fio).clamp(Manchas.TELA.position, Manchas.TELA.end))
	o.nasce = nasce
	o.par = self
	par = o
	o.ao_nascer()

func prazo() -> float:
	return _d.prazo

func mover(dt: float, dir: Vector2, dist: float) -> void:
	if par == null:
		super(dt, dir, dist)
		return
	if caida > 0.0:
		caida -= dt
		if caida <= 0.0:
			_voltar()
	# as duas perseguem juntas: quem mira o cursor é o meio do fio
	var meio := (p + par.p) * 0.5
	var ate := (campo.alvo - meio).normalized().rotated(sin(idade * 1.7) * 0.5)
	var giro_do_par := (p - meio).normalized().orthogonal() * veloz * 0.6
	v = v.lerp(ate * veloz + giro_do_par, minf(1.0, dt * 2.2))
	esticar(_fio, dt, 5.0)

func compasso(tempo: int) -> void:
	_fio = _d.fio[0] if tempo < 2 else _d.fio[1]

## Cai em vez de estourar, enquanto a outra estiver de pé.
func cede() -> bool:
	if par == null or par.morta or par.caida > 0.0:
		return true
	caida = _d.prazo
	ocupa = false
	fere = false
	return false

func _voltar() -> void:
	caida = 0.0
	ocupa = true
	fere = true
	hp = cheio * float(_d.refaz)
	campo.texto(p, tr("RUN_REFEITA"), cor)

## A segunda caiu a tempo: a primeira estoura com ela, e o jogo paga pelas duas.
func ao_estourar(_elo: int) -> void:
	if par and not par.morta:
		par.morta = true
		par.ocupa = true
		campo.raio(p, par.p)
		campo.estourou.emit(par)
