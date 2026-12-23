class_name Manchas
extends Node2D
## As manchas que saem da sujeira e atacam o cursor em ondas. Cuida de movimento, dano e desenho.

signal estourou(m: Mancha)
signal tocou(m: Mancha)
signal onda_nova(n: int)
signal onda_limpa(n: int)

enum { COMUM, BORRAO, FARPA, VERNIZ, GOTA, MESTRE, PINGO, NO }

const PERIGO := Color("ff5d4d")
const AGUA := Color("4fcdbf")
const AMBAR := Color("ffa62e")
const ANIL := Color("6fa8ff")
const OURO := Color("ffd05c")
const LIMITE := 60
const TIROS := 110             ## teto de pingos no ar
const NUCLEO := 9.0            ## meio lado do ponto frágil no centro do cursor
const TELA := Rect2(30, 120, 1860, 930)

class Mancha:
	var tipo := 0
	var p := Vector2.ZERO
	var v := Vector2.ZERO
	var meia := 24.0
	var hp := 1.0
	var cheio := 1.0
	var giro := 0.0
	var vgiro := 0.0
	var clarao := 0.0
	var nasce := 0.8           ## segundos de aviso antes de poder ferir e ser ferida
	var idade := 0.0
	var mira := Vector2.ZERO   ## farpa: direção da investida já anunciada
	var veloz := 80.0
	var valor := 1.0
	var limpa := 1.0           ## quanto do quadro ela limpa ao estourar
	var morta := false
	var molhada := false       ## debaixo da água: não ataca e o golpe não alcança
	var encalhe := 0.0         ## segundos presa na areia depois que a água desce; sofre o dobro
	var ouro := false          ## Pepita: vale vinte

var lista: Array[Mancha] = []
var regras: Dictionary         ## dados/ondas.json
var parede: Parede
var mare: Mare
var onda := 0
var dureza := 1.0
var com_verniz := false
var enxame := 1.0
var alvo := Vector2(960, 540)
var chefe: Mancha
var casa_no := Vector2.ZERO
var ativa := false
var corrente := 0              ## quantas vizinhas cada estouro atinge
var corrente_parte := 0.0
var sal := 1.0                 ## dano a mais em mancha sobre pintura limpa
var chamariz := 0              ## mestras a mais por vez
var pepita := 0.0              ## chance de a mancha nascer dourada
var inteira := 1.0             ## dano na mancha ainda intacta
var metade := 1.0              ## dano na mancha abaixo da metade
var contra_no := 1.0           ## dano no nó
var pingos := 0                ## pingos que cada estouro atira
var pingo_dano := 0.0
var pingo_fura := false
var pistas: Array = []         ## Lupa: [centro, força do brilho]
var _aneis: Array = []         ## anéis que crescem: [centro, raio, dano, já atingidas, alcance, cor]
var _tiros: Array = []         ## pingos: [pos, velocidade, vida, já atingidas]
var suave := false
var _t_onda := 0.0
var _fila: Array = []          ## [hora, tipo]
var _raios: Array = []         ## [de, para, vida]
var _textos: Array = []        ## [pos, texto, cor, vida]
var _protegido := 0.0
var _fonte: Font = load("res://fontes/Jersey15-Regular.ttf")

func comecar() -> void:
	lista.clear()
	_fila.clear()
	_raios.clear()
	_textos.clear()
	_aneis.clear()
	_tiros.clear()
	pistas.clear()
	chefe = null
	onda = 0
	_t_onda = 0.0
	_protegido = 0.0
	ativa = true

func parar() -> void:
	ativa = false
	_fila.clear()

func perigosas() -> int:
	var n := 0
	for m in lista:
		if m.tipo != GOTA and m.tipo != PINGO:
			n += 1
	return n

func texto(p: Vector2, s: String, cor: Color) -> void:
	_textos.append([p, s, cor, 1.0])

# ---------- ondas ----------

func _proxima() -> void:
	onda += 1
	_t_onda = 0.0
	var n := roundi(minf(regras.quantas + regras.quantas_cresce * (onda - 1), 26.0) * enxame)
	if chefe:
		n = roundi(regras.quantas * 0.8)
	for i in n:
		var tipo := COMUM
		var s := randf()
		if onda >= 3 and s < 0.16:
			tipo = BORRAO
		elif onda >= 4 and s < 0.34:
			tipo = FARPA
		elif com_verniz and onda >= 2 and s < 0.50:
			tipo = VERNIZ
		_fila.append([randf_range(0.0, 1.8), tipo, tipo == COMUM and randf() < pepita])
	if onda % 2 == 0:
		_fila.append([1.0, GOTA, false])
	if onda % int(regras.mestre_cada) == 0 and chefe == null:
		for k in 1 + chamariz:
			_fila.append([0.4 + k * 0.5, MESTRE, false])
	onda_nova.emit(onda)

func criar(tipo: int, p: Vector2) -> Mancha:
	var m := Mancha.new()
	var d: Dictionary = regras.tipos[tipo]
	m.tipo = tipo
	m.p = p
	m.meia = d.meia
	m.veloz = d.veloz * randf_range(0.85, 1.15)
	m.cheio = d.vida * dureza * (pow(regras.vida_cresce, maxi(onda, 1) - 1) if tipo != NO else 1.0)
	m.hp = m.cheio
	m.valor = d.valor
	m.limpa = d.limpa
	m.giro = randf() * TAU
	m.vgiro = randf_range(-1.6, 1.6)
	lista.append(m)
	return m

func soltar_no(p: Vector2, vida: float) -> void:
	chefe = criar(NO, p)
	casa_no = p
	chefe.cheio = vida
	chefe.hp = vida
	chefe.nasce = 1.4
	chefe.giro = 0.0
	chefe.vgiro = 0.25
	chefe.v = Vector2.from_angle(randf_range(0.5, 1.0)) * chefe.veloz

## A mancha sai de onde ainda há sujeira, longe do cursor.
func _nascedouro() -> Vector2:
	var melhor := Vector2(randf_range(120, 1800), randf_range(160, 980))
	for k in 60:
		var i := randi() % Parede.TOTAL
		if parede.estado[i * 4 + 1] > 1.5 or mare.fundo(i % Parede.LARG, i / Parede.LARG) > -2.0:
			continue
		var c := Vector2(i % Parede.LARG + 0.5, i / Parede.LARG + 0.5) * Parede.LADO
		c = c.clamp(TELA.position, TELA.end)
		if c.distance_to(alvo) > 300.0:
			return c
	if melhor.distance_to(alvo) < 300.0:
		melhor = alvo + (melhor - alvo).normalized() * 340.0
	if mare.molha(melhor):
		var seca := mare.beira(melhor.x / Parede.LADO, -3.0) * Parede.LADO
		melhor.y = randf_range(TELA.position.y if mare.lado == Mare.BAIXO else TELA.end.y, seca)
	return melhor.clamp(TELA.position, TELA.end)

## A água entra e traz manchas com ela, já submersas.
func trazer(n: int) -> void:
	for k in n:
		if lista.size() >= LIMITE:
			return
		var s := randf()
		var tipo := COMUM
		if mare.voltas > 1:
			tipo = BORRAO if s < 0.2 else (VERNIZ if s < 0.4 and com_verniz else COMUM)
		var m := criar(tipo, Vector2(randf_range(80, 1840), 1070.0 + randf() * 30.0))
		if mare.lado == Mare.CIMA:
			m.p.y = Parede.ALT * Parede.LADO - m.p.y
		m.nasce = 0.0
		m.molhada = true

## Onda do upgrade Maré: sai do cursor e atinge até o que está debaixo da água.
func soltar_anel(centro: Vector2, dano: float, alcance: float, c := Color(0.75, 0.92, 1.0)) -> void:
	_aneis.append([centro, 60.0, dano, {}, alcance, c])

func _girar_aneis(dt: float) -> void:
	for a in _aneis:
		a[1] += dt * 900.0
		if a[2] <= 0.0:
			continue
		for m in lista.duplicate():
			if not m.morta and m.nasce <= 0.0 and not a[3].has(m) and m.p.distance_to(a[0]) < a[1] + m.meia:
				a[3][m] = true
				_ferir(m, a[2], 0)
	_aneis = _aneis.filter(func(a: Array) -> bool: return a[1] < a[4])

func _mover_tiros(dt: float) -> void:
	for t in _tiros:
		t[0] += t[1] * dt
		t[2] -= dt
		for m in lista.duplicate():
			if t[2] <= 0.0:
				break
			if m.morta or m.nasce > 0.0 or m.molhada or m.tipo == PINGO or t[3].has(m):
				continue
			var d: Vector2 = (m.p - t[0]).abs()
			if maxf(d.x, d.y) < m.meia + 6.0:
				t[3][m] = true
				_ferir(m, pingo_dano, 0)
				if not pingo_fura:
					t[2] = 0.0
	_tiros = _tiros.filter(func(t: Array) -> bool: return t[2] > 0.0)

## Reflexo: o cursor revida quem encostou e empurra todas em volta.
func revidar(centro: Vector2, dano: float) -> void:
	soltar_anel(centro, dano, 300.0, Color("ffd0a0"))
	for m in lista:
		var d := m.p.distance_to(centro)
		if m.tipo != NO and not m.molhada and d < 340.0:
			m.v = (m.p - centro) / maxf(d, 1.0) * 900.0
			m.mira = Vector2.ZERO

# ---------- movimento ----------

func passo(dt: float) -> void:
	for r in _raios: r[2] -= dt * 4.0
	for t in _textos: t[3] -= dt * 1.1
	_raios = _raios.filter(func(r: Array) -> bool: return r[2] > 0.0)
	_textos = _textos.filter(func(t: Array) -> bool: return t[3] > 0.0)
	_protegido -= dt
	if ativa:
		_t_onda += dt
		if onda == 0 or _t_onda > regras.duracao:
			_proxima()
		elif _fila.is_empty() and _t_onda > 2.0 and perigosas() - (1 if chefe else 0) == 0:
			onda_limpa.emit(onda)
			_proxima()
		for i in range(_fila.size() - 1, -1, -1):
			if _fila[i][0] <= _t_onda and lista.size() < LIMITE:
				criar(_fila[i][1], _nascedouro()).ouro = _fila[i][2]
				_fila.remove_at(i)
	for m in lista:
		m.idade += dt
		m.clarao *= exp(-9.0 * dt)
		m.giro += m.vgiro * dt
		if m.nasce > 0.0:
			m.nasce -= dt
			continue
		if ativa:
			_molhar(m, dt)
			_mover(m, dt)
			_encostar(m)
	if ativa:
		_girar_aneis(dt)
		_mover_tiros(dt)
	_limpar_mortas()
	queue_redraw()

func _molhar(m: Mancha, dt: float) -> void:
	if not mare.ativa() or m.tipo == PINGO:
		return
	var antes := m.molhada
	m.molhada = mare.molha(m.p, 0.4 if m.tipo != NO else -1.0)
	m.encalhe -= dt
	if antes and not m.molhada and mare.estado == Mare.DESCE:
		m.encalhe = 3.4 if m.tipo != NO else 0.0
		m.v = Vector2.ZERO
		m.mira = Vector2.ZERO

func _mover(m: Mancha, dt: float) -> void:
	var ate := alvo - m.p
	var dist := maxf(1.0, ate.length())
	var dir := ate / dist
	if m.encalhe > 0.0:
		m.v *= exp(-8.0 * dt)
		return
	if m.molhada and m.tipo != PINGO and m.tipo != NO:
		# nada logo abaixo da beira, à espera
		var beira := mare.beira(m.p.x / Parede.LADO, 3.0) * Parede.LADO
		var quer := Vector2(signf(ate.x) * 40.0 * clampf(absf(ate.x) / 200.0, 0.0, 1.0) + sin(m.idade * 1.3 + m.vgiro * 6.0) * 60.0, clampf((beira - m.p.y) * 2.0, -330.0, 330.0))
		if m.p.distance_to(alvo) < 170.0:
			quer = dir * m.veloz * 1.6        # dentro da água, quem entra é o alvo
		m.v = m.v.lerp(quer, minf(1.0, dt * 4.0))
		m.mira = Vector2.ZERO
		if m.tipo == GOTA and m.idade > 12.0:
			m.morta = true
		# entra por fora da tela, mas na hora de encalhar já está dentro dela
		var fora := 0.0 if mare.estado == Mare.DESCE else 60.0
		m.p = (m.p + m.v * dt).clamp(Vector2(TELA.position.x, 40.0 - fora), Vector2(TELA.end.x, 1040.0 + fora))
		return
	match m.tipo:
		GOTA:
			# foge devagar; quem a persegue contra a borda alcança
			var fuga := -dir if dist < 360.0 else Vector2.from_angle(m.idade * 0.9 + m.vgiro * 4.0)
			m.v = m.v.lerp(fuga * m.veloz, minf(1.0, dt * 3.0))
			if m.idade > 9.0:
				m.morta = true
		FARPA:
			# a investida vem de farpa_investir(), na batida forte
			m.v *= exp(-2.4 * dt)
			if m.v.length() < 60.0 and m.mira == Vector2.ZERO:
				m.v = m.v.lerp(dir * m.veloz, minf(1.0, dt * 2.0))
		PINGO:
			if not TELA.grow(80).has_point(m.p):
				m.morta = true
		NO when mare.ativa():
			# fica no lugar dele, na parte que a água cobre
			m.v = m.v.lerp(Vector2(sin(m.idade * 0.55) * 210.0, (casa_no.y - m.p.y) * 1.2 + sin(m.idade * 1.1) * 40.0), minf(1.0, dt * 2.0))
			m.v.x += (casa_no.x - m.p.x) * 0.25 * dt
		NO:
			m.v = (m.v + dir * 26.0 * dt).normalized() * m.veloz
		_:
			var desvio := dir.rotated(sin(m.idade * 1.7 + m.vgiro * 5.0) * 0.7)
			m.v = m.v.lerp(desvio * m.veloz, minf(1.0, dt * 2.2))
	# não se empilham: assim o quadrado precisa escolher onde bater
	if m.tipo != PINGO and m.tipo != NO:
		for o in lista:
			if o == m or o.tipo == PINGO:
				continue
			var d := m.p - o.p
			var falta := (m.meia + o.meia) * 1.15 - d.length()
			if falta > 0.0:
				m.p += (d.normalized() if d.length() > 0.1 else Vector2.from_angle(randf() * TAU)) * falta * minf(1.0, dt * 5.0)
	m.p += m.v * dt
	if m.tipo != PINGO:
		var r := TELA.grow(-m.meia * 0.5)
		if m.p.x < r.position.x or m.p.x > r.end.x: m.v.x = absf(m.v.x) * (1.0 if m.p.x < r.position.x else -1.0)
		if m.p.y < r.position.y or m.p.y > r.end.y: m.v.y = absf(m.v.y) * (1.0 if m.p.y < r.position.y else -1.0)
		m.p = m.p.clamp(r.position, r.end)

func _encostar(m: Mancha) -> void:
	if m.tipo == GOTA or m.morta or _protegido > 0.0:
		return
	var d := (alvo - m.p).abs()
	if maxf(d.x, d.y) < m.meia * 0.85 + NUCLEO:
		_protegido = 0.7
		m.v = (m.p - alvo).normalized() * 420.0 if m.tipo != NO else m.v
		m.mira = Vector2.ZERO
		if m.tipo == PINGO:
			m.morta = true
		tocou.emit(m)

## Chamado a cada batida: as farpas miram na terceira e investem na primeira do compasso.
func compasso(tempo: int) -> void:
	if not ativa:
		return
	for m in lista:
		if m.nasce > 0.0 or m.molhada or m.encalhe > 0.0:
			continue
		if m.tipo == FARPA:
			if tempo == 2:
				m.mira = (alvo - m.p).normalized()
				m.v = Vector2.ZERO
			elif tempo == 0 and m.mira != Vector2.ZERO:
				m.v = m.mira * 1500.0
				m.mira = Vector2.ZERO
	if chefe and chefe.nasce <= 0.0 and tempo == 0:
		var n := 6 if chefe.hp > chefe.cheio * 0.5 else 10
		var ini := randf() * TAU
		var volta := TAU
		if chefe.molhada:                # submerso, só cospe para o lado seco
			n = 5
			ini = -PI * 0.83 if mare.lado == Mare.BAIXO else PI * 0.17
			volta = PI * 0.82
		for k in n:
			var g := criar(PINGO, chefe.p)
			g.nasce = 0.0
			g.v = Vector2.from_angle(ini + volta * k / n) * g.veloz

# ---------- dano ----------

func golpear(centro: Vector2, meia: float, dano: float) -> int:
	var n := 0
	for m in lista.duplicate():
		if m.nasce > 0.0 or m.morta or m.molhada:
			continue
		var d: Vector2 = (m.p - centro).abs()
		if maxf(d.x, d.y) < meia + m.meia * 0.6:
			n += 1
			_ferir(m, dano, 0)
	_limpar_mortas()
	return n

func _ferir(m: Mancha, dano: float, elo: int) -> void:
	if m.tipo == NO:
		dano *= contra_no
	elif m.hp >= m.cheio * 0.999:
		dano *= inteira
	elif m.hp < m.cheio * 0.5:
		dano *= metade
	if m.encalhe > 0.0:
		dano *= 2.0
	if sal > 1.0 and m.tipo != NO:
		var i := clampi(int(m.p.y / Parede.LADO), 0, Parede.ALT - 1) * Parede.LARG + clampi(int(m.p.x / Parede.LADO), 0, Parede.LARG - 1)
		if parede.estado[i * 4 + 1] > 1.5:
			dano *= sal
	m.hp -= dano
	m.clarao = 1.0
	if m.hp > 0.001 or m.morta:
		return
	m.morta = true
	estourou.emit(m)
	if m.tipo == BORRAO:
		for k in 3:
			var f := criar(COMUM, m.p + Vector2.from_angle(TAU * k / 3.0 + m.giro) * 30.0)
			f.nasce = 0.15
			f.v = (f.p - m.p).normalized() * 380.0
	if m.tipo == VERNIZ:
		for o in lista.duplicate():
			if not o.morta and o.nasce <= 0.0 and not o.molhada and o.p.distance_to(m.p) < 230.0:
				_raios.append([m.p, o.p, 1.0])
				_ferir(o, m.cheio * 0.9, elo)
	if pingos > 0 and m.tipo != PINGO and m.tipo != GOTA:
		for k in mini(pingos, TIROS - _tiros.size()):
			_tiros.append([m.p, Vector2.from_angle(TAU * k / pingos + m.giro) * 820.0, 0.42, { m: true }])
	if corrente > 0 and elo < 3 and m.tipo != PINGO:
		var perto := lista.filter(func(o: Mancha) -> bool: return not o.morta and o.nasce <= 0.0 and not o.molhada and o.p.distance_to(m.p) < 300.0)
		perto.sort_custom(func(a: Mancha, b: Mancha) -> bool: return a.p.distance_squared_to(m.p) < b.p.distance_squared_to(m.p))
		for o in perto.slice(0, corrente):
			if o.morta:
				continue
			_raios.append([m.p, o.p, 1.0])
			_ferir(o, dano * corrente_parte, elo + 1)

func _limpar_mortas() -> void:
	for i in range(lista.size() - 1, -1, -1):
		if lista[i].morta:
			if lista[i] == chefe:
				chefe = null
			lista.remove_at(i)

# ---------- desenho ----------

static func cor(tipo: int) -> Color:
	match tipo:
		GOTA: return AGUA
		VERNIZ: return AMBAR
		MESTRE, NO, PINGO: return ANIL
	return PERIGO

func _quad(p: Vector2, m: float, ang: float, c: Color, borda := 0.0) -> void:
	draw_set_transform(p, ang)
	var r := Rect2(-m, -m, m * 2.0, m * 2.0)
	if borda > 0.0:
		draw_rect(r, c, false, borda)
	else:
		draw_rect(r, c)

func _draw() -> void:
	for q in pistas:
		# Lupa: o lugar da pista pisca quando o cursor chega perto
		var k: float = q[1] * (0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.009))
		draw_rect(Rect2(q[0] - Vector2(34, 3) * k, Vector2(68, 6) * k), Color(1, 0.94, 0.66, k))
		draw_rect(Rect2(q[0] - Vector2(3, 34) * k, Vector2(6, 68) * k), Color(1, 0.94, 0.66, k))
		draw_rect(Rect2(q[0] - Vector2(44, 44), Vector2(88, 88)), Color(OURO, k * 0.7), false, 4.0)
	for m in lista:
		var c := OURO if m.ouro else cor(m.tipo)
		if m.nasce > 0.0:
			# aviso: a sujeira treme e um contorno fecha sobre o lugar
			var k := clampf(m.nasce / 0.8, 0.0, 1.5)
			_quad(m.p, m.meia * (1.0 + k * 1.3), m.giro * k, Color(c, 0.75 * (1.0 - k * 0.6)), 3.0)
			continue
		if m.mira != Vector2.ZERO:
			draw_set_transform(Vector2.ZERO)
			for k in 14:
				var q := m.p + m.mira * (50.0 + k * 40.0)
				draw_rect(Rect2(q - Vector2(5, 5), Vector2(10, 10)), Color(c, 0.8 - k * 0.05))
		if m.encalhe > 0.0:
			# encalhada: contorno claro que se fecha enquanto dura
			_quad(m.p, m.meia * (1.25 + 0.25 * m.encalhe), 0.0, Color(0.75, 0.92, 1.0, 0.9), 4.0)
		var esc := 1.0 - 0.16 * m.clarao
		var g := m.giro
		if m.tipo == FARPA:
			g = (m.mira if m.mira != Vector2.ZERO else alvo - m.p).angle() + PI / 4.0
		_quad(m.p, m.meia * esc + 7.0, g, Color(0.02, 0.02, 0.03, 0.85))
		_quad(m.p, m.meia * esc, g, c.darkened(0.72).lerp(Color.WHITE, m.clarao * 0.8))
		# o miolo aceso é a vida que falta
		_quad(m.p, m.meia * esc * 0.78 * sqrt(clampf(m.hp / m.cheio, 0.0, 1.0)), g, Color(c, 0.85).lerp(Color.WHITE, m.clarao * 0.6))
		_quad(m.p, m.meia * esc, g, c.lerp(Color.WHITE, m.clarao), 4.0)
		if m.tipo == NO or m.tipo == MESTRE or m.ouro:
			_quad(m.p, m.meia * esc * 1.12, -g * 1.5, Color(c, 0.7), 3.0)
	draw_set_transform(Vector2.ZERO)
	for a in _aneis:
		var n := int(a[1] * 0.16)
		for k in n:
			var q: Vector2 = a[0] + Vector2.from_angle(TAU * k / n) * a[1]
			draw_rect(Rect2(q - Vector2(7, 7), Vector2(14, 14)), Color(a[5], clampf(1.6 - a[1] / a[4] * 1.4, 0.1, 0.9)))
	for t in _tiros:
		var g := 9.0 if pingo_fura else 6.0
		draw_rect(Rect2(t[0] - t[1] * 0.022 - Vector2(g, g) * 0.6, Vector2(g, g) * 1.2), Color(0.56, 0.71, 1.0, 0.5))
		draw_rect(Rect2(t[0] - Vector2(g, g), Vector2(g, g) * 2.0), Color(0.87, 0.94, 1.0))
	for r in _raios:
		_raio(r[0], r[1], r[2])
	for t in _textos:
		var a: float = minf(1.0, t[3] * 2.0)
		var q: Vector2 = t[0] + Vector2(-250, -40.0 - (1.0 - t[3]) * 60.0)
		draw_string_outline(_fonte, q, t[1], HORIZONTAL_ALIGNMENT_CENTER, 500, 40, 14, Color(0.03, 0.03, 0.04, a))
		draw_string(_fonte, q, t[1], HORIZONTAL_ALIGNMENT_CENTER, 500, 40, Color(t[2], a))

func _raio(a: Vector2, b: Vector2, vida: float) -> void:
	var n := maxi(2, int(a.distance_to(b) / 22.0))
	var lado := (b - a).normalized().orthogonal()
	for k in n + 1:
		var p := a.lerp(b, k / float(n)) + lado * randf_range(-9, 9)
		var t := 4.0 + 6.0 * vida
		draw_rect(Rect2(p - Vector2(t, t), Vector2(t, t) * 2.0), Color(1, 0.95, 0.8, vida))
