class_name Ferramentas
extends Node2D
## As ferramentas que as tintas do quadro 4 em diante abrem: vela, pêndulo, giz, par, trilho, cantiga e obra inteira.
## Todas batem com uma parte da força do cursor. Os números vêm da árvore, por prog.efeito(); aqui fica só o comportamento.
## Manchas debaixo da água só são alcançadas pelos anéis.

signal festa                       ## giro, apito e obra: o jogo toca um som e treme a tela

const PARADO := 60.0               ## abaixo desta velocidade (pixels por segundo) o cursor conta como parado
const T_VELA := 0.45               ## quanto tempo parado para acender uma vela
const R_VELA := 120.0
const R_PENDULO := 200.0
const V_PENDULO := 3.4             ## radianos por segundo
const PASSO_GIZ := 22.0            ## distância entre dois pontos do risco
const T_GIZ := 0.4                 ## a mesma mancha só se fere de novo no risco depois disto
const V_TREM := 2800.0
const MEIO_TREM := 40.0
const V_NOTA := 900.0
const CREME := Color("fff6d0")
const OURO := Color("ffd866")
const ROSA := Color("ffb0d0")

var manchas: Manchas
var prog: Progresso
var suave := false
var forca := 1.0
var meia := 90.0                   ## meio lado do quadrado do cursor
var luzes: Array[Vector2] = []     ## posição das luzes, para a obra inteira
var vel := 0.0                     ## velocidade do cursor, amaciada
var _p := Vector2.ZERO
var _t := 0.0
var _t_parado := 0.0
var _acendeu := false              ## só outra vela depois de o cursor sair do lugar
var _t_risco := 0.0
var _t_giro := 0.0
var _golpes := 0
var _pulso := 0.0
var _tem := {}                     ## níveis e efeitos lidos no começo da run
var _velas: Array = []             ## [pos, segundos]
var _risco: Array = []             ## [pos, hora em que some]
var _trens: Array = []             ## { p, d: direção, ja: atingidas }
var _notas: Array = []             ## { p, alvo, vida, vezes }

func comecar(p: Vector2) -> void:
	_p = p
	_t = 0.0
	vel = 0.0
	_t_parado = 0.0
	_acendeu = false
	_t_giro = 0.0
	_golpes = 0
	for l: Array in [_velas, _risco, _trens, _notas]:
		l.clear()
	_tem = {}
	for id: String in ["vela", "pavio", "chama", "procissao", "pendulo", "peso", "corda", "dois", "giz", "gizgrosso", "traco", "par", "passo", "giro",
			"trilho", "locomotiva", "dupla", "apito", "cantiga", "voz", "refrao", "obra", "luz", "mare"]:
		_tem[id] = prog.efeito(id)
	visible = true

func parar() -> void:
	visible = false

func par() -> Vector2:
	return Vector2(Parede.LARG * Parede.LADO - _p.x, _p.y)

# ---------- a cada quadro ----------

func passo(dt: float, p: Vector2) -> void:
	_t += dt
	_pulso *= exp(-8.0 * dt)
	vel = lerpf(vel, p.distance_to(_p) / maxf(dt, 0.001), minf(1.0, dt * 12.0))
	_p = p
	if _tem.vela:
		_acender(dt)
	if _tem.pendulo:
		_balancar()
	if _tem.giz:
		_riscar(dt)
	if _tem.giro:
		_encontrar(dt)
	_correr_trens(dt)
	_voar_notas(dt)
	manchas._limpar_mortas()
	queue_redraw()

func _acender(dt: float) -> void:
	for v in _velas:
		v[1] -= dt
	_velas = _velas.filter(func(v: Array) -> bool: return v[1] > 0.0)
	if vel > PARADO:
		_t_parado = 0.0
		_acendeu = false
		return
	_t_parado += dt
	if _t_parado > T_VELA and not _acendeu:
		_acendeu = true
		_velas.append([_p, _tem.pavio])
		while _velas.size() > roundi(_tem.procissao):
			_velas.pop_front()

func _raio_vela() -> float:
	return R_VELA + 12.0 * prog.niveis.chama

func _pesos() -> Array[Vector2]:
	var r: Array[Vector2] = []
	var n := roundi(_tem.dois)
	for i in n:
		r.append(_p + Vector2.from_angle(_t * V_PENDULO + TAU * i / n) * R_PENDULO * _tem.corda)
	return r

func _balancar() -> void:
	for q in _pesos():
		for m in _perto(q, 36.0):
			_ferir_de_vez_em_quando(m, "pendulo", 0.4, _tem.peso)

func _riscar(dt: float) -> void:
	if _risco.is_empty() or _p.distance_to(_risco[-1][0]) > PASSO_GIZ:
		_risco.append([_p, _t + _tem.traco])
	while not _risco.is_empty() and _risco[0][1] < _t:
		_risco.pop_front()
	_t_risco -= dt
	if _t_risco > 0.0:
		return
	_t_risco = 0.1
	for m in manchas.lista.duplicate():
		if manchas.alcancavel(m) and _t >= m.espera.get("giz", 0.0) and _no_risco(m):
			_ferir_de_vez_em_quando(m, "giz", T_GIZ, _tem.gizgrosso)

func _meio_giz() -> float:
	return 10.0 + 3.0 * prog.niveis.gizgrosso

func _no_risco(m: Mancha) -> bool:
	var r := pow(m.meia + _meio_giz(), 2.0)
	for q in _risco:
		if m.p.distance_squared_to(q[0]) < r:
			return true
	return false

## Giro: os dois cursores se encontram no meio da tela.
func _encontrar(dt: float) -> void:
	_t_giro -= dt
	if _t_giro <= 0.0 and _p.distance_to(par()) < meia * 2.0:
		_t_giro = 2.5
		manchas.soltar_anel((_p + par()) * 0.5, forca * 2.0, 520.0, ROSA)
		manchas.texto(_p + Vector2(0, -70), tr("RUN_GIRO"), ROSA)
		festa.emit()

func _soltar_trens() -> void:
	_trens.append({ "p": Vector2(-60, _p.y), "d": Vector2.RIGHT, "ja": {} })
	if _tem.dupla > 1.0:
		_trens.append({ "p": Vector2(_p.x, -60), "d": Vector2.DOWN, "ja": {} })

func _correr_trens(dt: float) -> void:
	for t in _trens:
		var de: Vector2 = t.p
		t.p += t.d * V_TREM * dt
		# atinge tudo entre a posição anterior e a de agora, para não pular ninguém em quadro lento
		for m in manchas.lista.duplicate():
			var ao_longo: float = m.p.dot(t.d)
			var ao_lado: float = absf((m.p - t.p).dot(t.d.orthogonal()))
			if manchas.alcancavel(m) and not t.ja.has(m) and ao_lado < m.meia + MEIO_TREM and ao_longo > de.dot(t.d) - m.meia and ao_longo < t.p.dot(t.d) + m.meia:
				t.ja[m] = true
				manchas.ferir(m, forca * _tem.locomotiva, 0)
	_trens = _trens.filter(func(t: Dictionary) -> bool: return t.p.x < 2400.0 and t.p.y < 1560.0)

func _cantar(n: int) -> void:
	for k in n:
		_notas.append({ "p": _p + Vector2(0, -40).rotated(TAU * k / n), "alvo": null, "vida": 3.0, "vezes": roundi(_tem.refrao) })

func _voar_notas(dt: float) -> void:
	for n in _notas:
		n.vida -= dt
		if n.alvo == null or not manchas.alcancavel(n.alvo):
			n.alvo = _mais_perto(n.p)
		if n.alvo == null:
			continue
		var m: Mancha = n.alvo
		n.p = (n.p as Vector2).move_toward(m.p, V_NOTA * dt)
		if m.p.distance_to(n.p) < m.meia:
			manchas.ferir(m, forca * _tem.voz, 0)
			n.vezes -= 1
			if n.vezes <= 0:
				n.vida = 0.0
			else:
				n.p += (n.p - _p).normalized().rotated(0.8) * 160.0      # dá a volta e bate outra vez
	_notas = _notas.filter(func(n: Dictionary) -> bool: return n.vida > 0.0)

# ---------- na batida ----------

## golpe conta os golpes da música, com 0 no forte do compasso. limpo: o cursor está sobre a pintura pronta.
func batida(golpe: int, dano: float, limpo: bool) -> void:
	_golpes += 1
	_pulso = 1.0
	if _tem.par:
		manchas.golpear(par(), meia * 0.9, dano * _tem.passo)
	for v in _velas:
		for m in _perto(v[0], _raio_vela()):
			manchas.ferir(m, forca * _tem.chama, 0)
	if _tem.trilho and golpe == 0:
		_soltar_trens()
	if _tem.cantiga and limpo:
		_cantar(1)
	if _tem.apito and _golpes % 16 == 8:
		manchas.parada = _tem.apito
		manchas.texto(_p + Vector2(0, -70), tr("RUN_APITO"), CREME)
		festa.emit()
	if _tem.obra and _golpes % 16 == 0:
		_obra_inteira()
	manchas._limpar_mortas()

## Tudo o que o jogador já tem bate junto.
func _obra_inteira() -> void:
	manchas.texto(_p + Vector2(0, -110), tr("RUN_OBRA"), OURO)
	if _tem.mare:
		manchas.soltar_anel(_p, forca * prog.efeito("cheia"), 1200.0, OURO)
	if _tem.luz:
		for l in luzes:
			manchas.soltar_anel(l, forca * prog.efeito("luzforte"), 320.0, OURO)
	for v in _velas:
		manchas.soltar_anel(v[0], forca * _tem.chama, 320.0, Color("ffb13b"))
	if _tem.pendulo:
		for q in _pesos():
			manchas.soltar_anel(q, forca * _tem.peso, 260.0, Color("e3ad3c"))
	if _tem.giz:
		for m in manchas.lista.duplicate():
			if manchas.alcancavel(m) and _no_risco(m):
				manchas.ferir(m, forca * _tem.gizgrosso * 3.0, 0)
	if _tem.par:
		manchas.soltar_anel(par(), forca * _tem.passo, 520.0, ROSA)
	if _tem.trilho:
		_soltar_trens()
	if _tem.cantiga:
		_cantar(6)
	festa.emit()

# ---------- apoio ----------

func _perto(c: Vector2, r: float) -> Array:
	return manchas.lista.filter(func(m: Mancha) -> bool: return manchas.alcancavel(m) and m.p.distance_to(c) < r + m.meia)

func _mais_perto(c: Vector2) -> Mancha:
	var bom: Mancha = null
	var menor := INF
	for m in manchas.lista:
		var d := m.p.distance_squared_to(c)
		if manchas.alcancavel(m) and m.ocupa and m.inimiga and d < menor:
			menor = d
			bom = m
	return bom

func _ferir_de_vez_em_quando(m: Mancha, quem: String, intervalo: float, parte: float) -> void:
	if _t < m.espera.get(quem, 0.0):
		return
	m.espera[quem] = _t + intervalo
	manchas.ferir(m, forca * parte, 0)

# ---------- desenho ----------

func _quadrado(p: Vector2, m: float, c: Color) -> void:
	draw_rect(Rect2(p - Vector2(m, m), Vector2(m, m) * 2.0), c)

## Pó solto em vez de faixa cheia: marca onde o risco fere e deixa ver a pintura.
func _po_de_giz(c: Vector2, vida: float) -> void:
	var g := _meio_giz() * 0.8
	var lugar := Vector2i(c)
	for k in 5:
		var h := hash(Vector3i(lugar.x, lugar.y, k))
		var p := c + Vector2((h % 200) / 100.0 - 1.0, ((h >> 9) % 200) / 100.0 - 1.0) * g
		_quadrado(p.snappedf(6.0), 3.0, Color(0.96, 0.94, 0.89, 0.42 * vida))

func _draw() -> void:
	for q in _risco:
		_po_de_giz(q[0], clampf(q[1] - _t, 0.0, 1.0))
	for v in _velas:
		_vela(v[0], minf(1.0, v[1]))
	for t in _trens:
		_trem(t.p, t.d)
	if _tem.get("pendulo", 0.0):
		for q in _pesos():
			for k in 9:
				_quadrado(_p.lerp(q, (k + 1) / 10.0), 4.0, Color(0.9, 0.82, 0.67, 0.55))
			_quadrado(q, 36.0, Color("120c12"))
			_quadrado(q, 30.0, Color("e3ad3c"))
			_quadrado(q - Vector2(14, 14), 9.0, Color("fff0a8"))
	if _tem.get("par", 0.0):
		var m := meia * 0.9 * (1.0 + 0.1 * _pulso)
		draw_rect(Rect2(par() - Vector2(m, m), Vector2(m, m) * 2.0), Color(ROSA, 0.05 + 0.1 * _pulso))
		draw_rect(Rect2(par() - Vector2(m, m), Vector2(m, m) * 2.0), ROSA, false, 4.0 + 3.0 * _pulso)
		_quadrado(par(), 7.0, ROSA)
	for n in _notas:
		var p: Vector2 = n.p + Vector2(0, sin(n.vida * 14.0) * 6.0)
		draw_rect(Rect2(p + Vector2(-14, 0), Vector2(24, 18)), Color("ffe9a8"))
		draw_rect(Rect2(p + Vector2(4, -42), Vector2(6, 48)), Color("ffe9a8"))
		draw_rect(Rect2(p + Vector2(10, -42), Vector2(16, 12)), Color("ffe9a8"))

func _vela(p: Vector2, k: float) -> void:
	draw_circle(p, _raio_vela(), Color(1.0, 0.75, 0.35, (0.08 + 0.18 * _pulso) * k))
	draw_rect(Rect2(p + Vector2(-12, 0), Vector2(24, 44)), Color("f3e6cb"))
	draw_rect(Rect2(p + Vector2(-12, -30), Vector2(24, 24)), Color("ffb13b"))
	var sobe := 6.0 if not suave and fmod(_t * 8.0, 2.0) < 1.0 else 0.0
	draw_rect(Rect2(p + Vector2(-6, -38 - sobe), Vector2(12, 26)), Color("fff3b0"))

func _trem(p: Vector2, d: Vector2) -> void:
	draw_set_transform(p, d.angle())
	for y in [-MEIO_TREM, MEIO_TREM - 10.0]:
		draw_rect(Rect2(-2400, y, 2400, 10), Color(1.0, 0.94, 0.66, 0.3))
	for i in 4:
		draw_rect(Rect2(-90 - i * 112, -32, 94, 64), CREME if i == 0 else OURO)
		draw_rect(Rect2(-64 - i * 112, -14, 34, 28), Color("7a4d0c"))
	draw_set_transform(Vector2.ZERO)
