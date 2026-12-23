extends Mancha
## Par que dança em roda, sem fio: as duas giram em volta de um centro e trocam de sentido a cada compasso, parando um
## instante na batida forte. A roda procura passar por cima do cursor; dentro dela, no meio, nenhuma alcança o centro.
## Derrubar as duas quase juntas paga mais. Quem fica sem par larga a roda e persegue.
## PROPOSTA, sem aprovação de Jota. Tudo que dá para ajustar está em dados/ondas.json, em tipos.roda:
##   raio    do centro da roda a cada uma, em unidades do mundo
##   volta   velocidade máxima do giro, em radianos por segundo
##   junto   segundos para a segunda valer mais depois que a primeira cai
##   premio  quantas vezes ela vale nesse tempo

var _d: Dictionary
var _centro := Vector2.ZERO
var _giro := 0.0
var _guia := false             ## uma das duas leva o centro; a outra copia
var _junto := 0.0

func _init() -> void:
	cor = Manchas.ROSA
	empilha = true

func ao_nascer() -> void:
	_d = campo.regras.tipos.roda
	if par:
		return
	_guia = true
	_centro = p
	_giro = giro
	par = campo.criar(tipo, p)
	par.nasce = nasce
	par.par = self
	par.ao_nascer()
	p = (_centro + _braco()).clamp(Manchas.TELA.position, Manchas.TELA.end)
	par.p = (_centro - _braco()).clamp(Manchas.TELA.position, Manchas.TELA.end)

func _braco() -> Vector2:
	return Vector2.from_angle(_giro) * float(_d.raio)

func mover(dt: float, dir: Vector2, dist: float) -> void:
	if par == null:
		if _junto > 0.0:
			_junto -= dt
			if _junto <= 0.0:
				valor /= float(_d.premio)
		super(dt, dir, dist)
		return
	if _guia:
		_giro += compassado(float(_d.volta), campo.batida, 4.0) * dt
		# o centro fica a um raio do cursor, para que uma delas passe por cima dele
		var ate := campo.alvo - _centro
		var falta := ate.length() - float(_d.raio)
		_centro += ate.normalized() * clampf(falta * 2.0, -veloz, veloz) * dt
		_centro = _centro.clamp(Manchas.TELA.position, Manchas.TELA.end)
		v = ((_centro + _braco() - p) / dt).limit_length(900.0)
	else:
		v = ((par._centro - par._braco() - p) / dt).limit_length(900.0)

func ao_estourar(_elo: int) -> void:
	if par == null:
		return
	par._junto = _d.junto
	par.valor *= float(_d.premio)
	par.veloz *= 1.3
	par.v = Vector2.ZERO
	par.par = null
	par = null

func ao_tocar() -> void:
	if par == null:
		super()

## Giro que troca de sentido a cada tantas batidas e passa por zero na troca.
static func compassado(maximo: float, batida: float, batidas: float) -> float:
	return maximo * sin(PI * batida / batidas)
