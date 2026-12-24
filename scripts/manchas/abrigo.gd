extends Mancha
## Não sai do lugar: cresce e abriga as pequenas. As que estão por perto entram nela, e lá dentro nada as fere nem elas
## ferem ninguém. Ao estourar, solta todas atordoadas, sofrendo o dobro. Deixada em paz por tempo demais, abre sozinha
## e as solta acordadas. Quem joga escolhe entre cuidar dela cedo, pequena, ou deixar encher.
## PROPOSTA, sem aprovação de Jota. Tudo que dá para ajustar está em dados/ondas.json, em tipos.abrigo:
##   chama     até onde ela atrai as pequenas, em unidades do mundo
##   cabem     quantas guarda
##   cresce    parte do tamanho de nascença que ganha por compasso; o mesmo por hóspede
##   engrossa  parte da vida de nascença que ganha por compasso; o mesmo por hóspede
##   maximo    quantas vezes o tamanho de nascença ela chega a ter
##   dura      compassos até abrir sozinha
##   tonta     segundos em que as soltas ficam atordoadas

const PEQUENAS: Array[String] = ["comum", "farpa"]

var hospedes: Array[Mancha] = []
var _d: Dictionary
var _base := 1.0
var _vida := 1.0
var _compassos := 0

func _init() -> void:
	cor = Manchas.SALMAO
	empilha = true

func ao_nascer() -> void:
	_d = campo.regras.tipos.abrigo
	_base = meia
	_vida = cheio
	vgiro *= 0.2

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	if morta:                      # abriu neste compasso e só sai da lista no fim do passo: não guarda mais ninguém
		return
	v = Vector2.ZERO
	hospedes = hospedes.filter(func(m: Mancha) -> bool: return not m.morta)
	for m in campo.lista:
		if hospedes.size() >= int(_d.cabem):
			break
		if m.tipo not in PEQUENAS or m.abrigo or m.ouro or m.quieta or not campo.alcancavel(m) or m.encalhe > 0.0:
			continue
		var ate := p - m.p
		var longe := ate.length()
		if longe < (meia + m.meia) * 1.2:      # um pouco antes de os corpos se empurrarem
			_guardar(m)
		elif longe < float(_d.chama):
			m.p += ate / longe * m.veloz * 2.2 * dt
			m.mira = Vector2.ZERO
	for k in hospedes.size():              # lá dentro, giram devagar em volta do meio
		var o := hospedes[k]
		o.p = p + Vector2.from_angle(idade * 0.5 + TAU * k / hospedes.size()) * meia * 0.42
		o.v = Vector2.ZERO

func _guardar(m: Mancha) -> void:
	hospedes.append(m)
	m.abrigo = self
	m.fechada = true
	m.fere = false
	_crescer()

func _crescer() -> void:
	meia = minf(meia + _base * float(_d.cresce), _base * float(_d.maximo))
	escala = meia / _base
	cheio += _vida * float(_d.engrossa)
	hp += _vida * float(_d.engrossa)

func compasso(tempo: int) -> void:
	if tempo != 0:
		return
	_compassos += 1
	if _compassos >= int(_d.dura):
		morta = true
		_soltar(0.0)
	else:
		_crescer()

func ao_estourar(_elo: int) -> void:
	_soltar(_d.tonta)

func _soltar(tonta: float) -> void:
	for m in hospedes:
		m.abrigo = null
		m.fechada = false
		m.fere = true
		m.encalhe = tonta
		m.v = (m.p - p).normalized() * 520.0
	hospedes.clear()

func ao_tocar() -> void:
	pass
