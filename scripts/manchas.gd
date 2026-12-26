class_name Manchas
extends Node2D
## O campo das manchas que saem da sujeira e atacam o cursor em ondas: ondas, física, dano e desenho.
## O que cada tipo faz de diferente está em scripts/manchas/<tipo>.gd.

signal estourou(m: Mancha)
signal tocou(m: Mancha)
signal onda_nova(n: int)
signal onda_limpa(n: int)

const PERIGO := Color("ff5d4d")
const AGUA := Color("4fcdbf")
const ACIDO := Color("b4ff5c")     ## o verniz: longe do dourado, que é só da mancha que vale mais
const ANIL := Color("6fa8ff")
const COBRE := Color("d9a066")
const ROSA := Color("e88fa8")
const SALMAO := Color("f0a78a")
const GIZ := Color("e8e2c8")
const VERDE := Color("7cc060")
const LILAS := Color("d99adf")
const TINTA := Color("a9cdf0")    ## o azul das manchas simples
const ROXO := Color("b08af0")
const OURO := Color("ffd05c")
const TIROS := 110             ## teto de pingos no ar
const NUCLEO := 9.0            ## meio lado do ponto frágil no centro do cursor
const AO_ALCANCE := 200.0
const PERTO := 420.0           ## alcance do Colo em volta do cursor
const TELA := Rect2(30, 120, 1860, 930)

var lista: Array[Mancha] = []
var regras: Dictionary         ## dados/ondas.json
var parede: Parede
var mare: Mare
var pano: Pano
var onda := 0
var dureza := 1.0
var tipos: Array = []          ## tipos que esta tela sorteia, além da comum; ver dados/quadros.json
var guiada := false            ## a run 1 ensina por passos: as ondas esperam
var estreia := ""              ## mancha nova, que vem sozinha na primeira onda
var sorteio: Array = []        ## chances de cada tipo; a tela pode ter as suas
var batida := 0.0              ## batidas desde o começo da run, com fração
var enxame := 1.0
var alvo := Vector2(960, 540)
var chefe: Mancha
var casa_no := Vector2.ZERO
var ativa := false
var corrente := 0              ## quantas vizinhas cada estouro atinge
var corrente_parte := 0.0
var sal := 1.0                 ## dano a mais em mancha sobre pintura limpa
var chamariz := 0              ## mestras a mais por vez
var pepita := 0                ## quantas manchas douradas cada onda traz
var inteira := 1.0             ## dano na mancha ainda intacta
var metade := 1.0              ## dano na mancha abaixo da metade
var contra_no := 1.0           ## dano no nó
var pingos := 0                ## pingos que cada estouro atira
var pingo_dano := 0.0
var pingo_fura := false
var repassa := 0.0             ## Fila: parte do dano que vai para as outras do mesmo tipo
var recreio := 0               ## ondas boas a cada cinco
var manso := 0.0               ## Colo: quanto as manchas perto do cursor andam mais devagar
var parada := 0.0              ## Apito: segundos em que ninguém se mexe
var _repassando := false
var pistas: Array = []         ## Lupa: [centro, força do brilho]
var _aneis: Array = []         ## anéis que crescem: [centro, raio, dano, já atingidas, alcance, cor]
var _tiros: Array = []         ## pingos: [pos, velocidade, vida, já atingidas]
var suave := false
var desenho := DesenhoManchas.new()
var _t_onda := 0.0
var _fila: Array = []          ## [hora, tipo]
var _raios: Array = []         ## [de, para, vida]
var _textos: Array = []        ## [pos, texto, cor, vida]
var _protegido := 0.0
var _moldes := {}              ## tipo -> script
var _fonte: Font = load("res://fontes/Jersey15-Regular.ttf")

func _init() -> void:
	texture_filter = TEXTURE_FILTER_NEAREST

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
	parada = 0.0
	ativa = true

func parar() -> void:
	ativa = false
	_fila.clear()

func perigosas() -> int:
	var n := 0
	for m in lista:
		if m.inimiga:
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
	elif no_recreio():
		n = roundi(n * float(regras.recreio.manchas))
		texto(alvo + Vector2(0, -130), tr("RUN_RECREIO"), OURO)
	if onda == 1 and estreia != "":
		_fila.append([0.3, estreia, false])
		n = 0
	for i in n:
		var tipo := _sortear(sorteio, onda, randf())
		_fila.append([randf_range(0.0, 1.8), tipo, false])
	if n > 0:
		_dourar()
	if onda % 2 == 0:
		_fila.append([1.0, "gota", false])
	if onda % int(regras.mestre_cada) == 0 and chefe == null:
		for k in 1 + chamariz:
			_fila.append([0.4 + k * 0.5, "mestre", false])
	onda_nova.emit(onda)

## Doura as primeiras comuns da onda, que já vêm em hora e lugar sorteados. Se elas não bastam, vêm outras.
func _dourar() -> void:
	var faltam := pepita
	for q: Array in _fila:
		if faltam > 0 and q[1] == "comum" and not q[2]:
			q[2] = true
			faltam -= 1
	for k in faltam:
		_fila.append([randf_range(0.0, 1.8), "comum", true])

## Recreio: uma, duas ou três ondas boas em cada cinco.
func no_recreio() -> bool:
	return chefe == null and onda % 5 in [4, 2, 0].slice(0, recreio)

## A mancha pode ser ferida agora, por algo que não atravessa a água.
func alcancavel(m: Mancha) -> bool:
	return not m.morta and m.nasce <= 0.0 and not m.molhada and not m.fechada and not m.intocavel and m.caida <= 0.0

func no_limpo(p: Vector2) -> bool:
	var i := clampi(int(p.y / Parede.LADO), 0, Parede.ALT - 1) * Parede.LARG + clampi(int(p.x / Parede.LADO), 0, Parede.LARG - 1)
	return parede.estado[i * 4 + 1] > 1.5

## Tabela em ordem: vale a primeira linha cujo tipo está na tela, já na onda certa e com o número sorteado abaixo de "ate".
func _sortear(tabela: Array, n: int, s: float) -> String:
	for l: Dictionary in tabela:
		if n >= l.desde and s < l.ate and l.tipo in tipos:
			return l.tipo
	return "comum"

func criar(tipo: String, p: Vector2) -> Mancha:
	if not _moldes.has(tipo):
		_moldes[tipo] = load("res://scripts/manchas/%s.gd" % tipo)
	var m: Mancha = _moldes[tipo].new()
	m.campo = self
	var d: Dictionary = regras.tipos[tipo]
	m.tipo = tipo
	m.p = p
	m.meia = d.meia
	m.veloz = d.veloz * randf_range(0.85, 1.15)
	m.cheio = d.vida * dureza * (pow(regras.vida_cresce, maxi(onda, 1) - 1) if not m.firme else 1.0)
	m.normal = d.vida * dureza
	m.valor = d.valor
	if m.inimiga and not m.firme and no_recreio():
		m.cheio *= regras.recreio.vida
		m.normal *= regras.recreio.vida
		m.valor *= regras.recreio.valor
	if m.fragil:
		m.cheio = 0.01
		m.normal = m.cheio
	m.hp = m.cheio
	m.limpa = d.limpa
	m.giro = randf() * TAU
	m.vgiro = randf_range(-1.6, 1.6)
	lista.append(m)
	return m

## resta = parte da vida que ele ainda tem. Toda run começa com ela cheia; só é menor para quem fechou o jogo na vitória.
func soltar_no(p: Vector2, vida: float, tipo := "no", resta := 1.0) -> void:
	chefe = criar(tipo, p)
	casa_no = p
	chefe.cheio = vida
	chefe.hp = vida * resta
	chefe.nasce = 1.4
	chefe.giro = 0.0
	chefe.vgiro = 0.25
	chefe.v = Vector2.from_angle(randf_range(0.5, 1.0)) * chefe.veloz
	chefe.ao_nascer()

## Por onde as manchas andam: a tela, esticada até o cursor quando ele encosta na borda.
func area() -> Rect2:
	return TELA.expand(alvo)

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
		var e := mare.eixo()
		melhor[e] = randf_range(TELA.position[e] if mare.para()[e] > 0.0 else TELA.end[e], mare.beira(melhor, -3.0))
	return melhor.clamp(TELA.position, TELA.end)

## A água entra e traz manchas com ela, já submersas.
func trazer(n: int) -> void:
	for k in n:
		if lista.size() >= int(regras.limite):
			return
		var s := randf()
		var tipo := _sortear(regras.sorteio_mare, mare.voltas, s)
		var ao_longo := randf_range(80, 1840)
		var fora := randf() * 30.0
		var onde := Vector2(ao_longo, 1070.0 + fora)
		if mare.eixo() == 0:
			onde = Vector2(1910.0 + fora, remap(ao_longo, 80, 1840, 140, 1030))
		var m := criar(tipo, onde)
		if mare.lado == Mare.CIMA:
			m.p.y = Parede.ALT * Parede.LADO - m.p.y
		elif mare.lado == Mare.ESQUERDA:
			m.p.x = Parede.LARG * Parede.LADO - m.p.x
		m.nasce = 0.0
		m.molhada = true
		m.ao_nascer()

## Anel de dano, como o do Tambor (id "mare"): sai do centro e atinge até o que está debaixo da água.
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
				ferir(m, a[2], 0)
	_aneis = _aneis.filter(func(a: Array) -> bool: return a[1] < a[4])

func _mover_tiros(dt: float) -> void:
	for t in _tiros:
		t[0] += t[1] * dt
		t[2] -= dt
		for m in lista.duplicate():
			if t[2] <= 0.0:
				break
			if m.morta or m.nasce > 0.0 or m.molhada or not m.ocupa or t[3].has(m):
				continue
			var d: Vector2 = (m.p - t[0]).abs()
			if maxf(d.x, d.y) < m.meia + 6.0:
				t[3][m] = true
				ferir(m, pingo_dano, 0)
				if not pingo_fura:
					t[2] = 0.0
	_tiros = _tiros.filter(func(t: Array) -> bool: return t[2] > 0.0)

## Reflexo: o cursor revida quem encostou e empurra todas em volta.
func revidar(centro: Vector2, dano: float) -> void:
	soltar_anel(centro, dano, 300.0, Color("ffd0a0"))
	for m in lista:
		var d := m.p.distance_to(centro)
		if not m.firme and not m.molhada and d < 340.0:
			m.v = (m.p - centro) / maxf(d, 1.0) * 900.0
			m.mira = Vector2.ZERO

# ---------- movimento ----------

func passo(dt: float) -> void:
	for r in _raios: r[2] -= dt * 4.0
	for t in _textos: t[3] -= dt * 1.1
	_raios = _raios.filter(func(r: Array) -> bool: return r[2] > 0.0)
	_textos = _textos.filter(func(t: Array) -> bool: return t[3] > 0.0)
	_protegido -= dt
	parada -= dt
	if ativa and not guiada:
		_t_onda += dt
		if onda == 0 or _t_onda > regras.duracao:
			_proxima()
		elif _fila.is_empty() and _t_onda > 2.0 and perigosas() - (1 if chefe else 0) == 0:
			onda_limpa.emit(onda)
			_proxima()
		for i in range(_fila.size() - 1, -1, -1):
			if _fila[i][0] <= _t_onda and lista.size() < int(regras.limite):
				var nova := criar(_fila[i][1], _nascedouro())
				nova.ouro = _fila[i][2]
				nova.ao_nascer()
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
			if parada <= 0.0 or not m.ocupa:
				_mover(m, dt)
			_encostar(m)
	if ativa:
		_girar_aneis(dt)
		_mover_tiros(dt)
	_limpar_mortas()
	queue_redraw()

func _molhar(m: Mancha, dt: float) -> void:
	m.encalhe -= dt
	if not mare.ativa() or not m.ocupa:
		return
	var antes := m.molhada
	m.molhada = mare.molha(m.p, m.folga_agua)
	if antes and not m.molhada and mare.estado == Mare.DESCE:
		m.encalhe = m.tempo_encalhe
		m.v = Vector2.ZERO
		m.mira = Vector2.ZERO

func _mover(m: Mancha, dt: float) -> void:
	var ate := alvo - m.p
	var dist := maxf(1.0, ate.length())
	var dir := ate / dist
	if m.quieta or m.abrigo:
		return
	if m.encalhe > 0.0:
		m.v *= exp(-8.0 * dt)
		return
	if m.molhada and not m.firme:
		# nada logo abaixo da beira, à espera
		var e := mare.eixo()
		var lado := 1 - e
		var quer := Vector2.ZERO
		quer[lado] = signf(ate[lado]) * 40.0 * clampf(absf(ate[lado]) / 200.0, 0.0, 1.0) + sin(m.idade * 1.3 + m.vgiro * 6.0) * 60.0
		quer[e] = clampf((mare.beira(m.p, 3.0) - m.p[e]) * 2.0, -330.0, 330.0)
		if m.p.distance_to(alvo) < 170.0:
			quer = dir * m.veloz * 1.6        # dentro da água, quem entra é o alvo
		m.v = m.v.lerp(quer, minf(1.0, dt * 4.0))
		m.mira = Vector2.ZERO
		if m.idade > m.validade_agua:
			m.morta = true
		# entra por fora da tela, mas na hora de encalhar já está dentro dela
		var fora := Vector2.ZERO
		fora[e] = 0.0 if mare.estado == Mare.DESCE else 60.0
		m.p = (m.p + m.v * dt).clamp(Vector2(TELA.position.x, 40.0) - fora, Vector2(TELA.end.x, 1040.0) + fora)
		return
	m.mover(dt, dir, dist)
	if m.idade > m.validade and (m.fere or dist > AO_ALCANCE):      # a gota não seca na frente de quem a alcançou
		m.morta = true
	# não se empilham: assim o quadrado precisa escolher onde bater
	if not m.empilha:
		for o in lista:
			if o == m or not o.ocupa or o.abrigo:
				continue
			var d := m.p - o.p
			var folga := (m.meia + o.meia) * 1.15
			if absf(d.x) >= folga or absf(d.y) >= folga:      # longe: com a tela cheia, é quase sempre o caso
				continue
			var falta := folga - d.length()
			if falta > 0.0:
				m.p += (d.normalized() if d.length() > 0.1 else Vector2.from_angle(randf() * TAU)) * falta * minf(1.0, dt * 5.0)
	m.p += m.v * dt * (1.0 - manso if manso > 0.0 and m.fere and m.ocupa and dist < PERTO else 1.0)
	if m.ocupa and not m.livre:
		var r := TELA.grow(-m.meia * 0.5).expand(alvo)      # colado na borda, o pincel também é alcançado
		if m.p.x < r.position.x or m.p.x > r.end.x: m.v.x = absf(m.v.x) * (1.0 if m.p.x < r.position.x else -1.0)
		if m.p.y < r.position.y or m.p.y > r.end.y: m.v.y = absf(m.v.y) * (1.0 if m.p.y < r.position.y else -1.0)
		m.p = m.p.clamp(r.position, r.end)

func _encostar(m: Mancha) -> void:
	if m.tipo == "gota" and alcancavel(m) and m.p.distance_to(alvo) < m.meia + NUCLEO * 2.0:
		ferir(m, m.cheio * 2.0, 0)        # basta encostar
		return
	if not m.fere or m.quieta or m.morta or _protegido > 0.0:
		return
	var d := (alvo - m.p).abs()
	if maxf(d.x, d.y) < m.meia * 0.85 + NUCLEO:
		_protegido = 0.7
		m.ao_tocar()
		m.mira = Vector2.ZERO
		tocou.emit(m)

## O cursor está sobre uma poça do nó de A Praia.
func em_poca() -> bool:
	return lista.any(func(m: Mancha) -> bool: return m.tipo == "poca" and m.nasce <= 0.0 and m.p.distance_to(alvo) < m.meia * m.escala)

## Chamado a cada batida, com 0 a 3 dentro do compasso.
func compasso(tempo: int) -> void:
	if not ativa or parada > 0.0:
		return
	for m in lista.duplicate():
		if m.nasce <= 0.0:
			m.compasso(tempo)

# ---------- dano ----------

func golpear(centro: Vector2, meia: float, dano: float) -> int:
	var n := 0
	for m in lista.duplicate():
		if not alcancavel(m):
			continue
		var d: Vector2 = (m.p - centro).abs()
		if maxf(d.x, d.y) < meia + m.meia * 0.6:
			n += 1
			ferir(m, dano, 0)
	_limpar_mortas()
	return n

func ferir(m: Mancha, dano: float, elo: int) -> void:
	if m.caida > 0.0 or m.fechada or m.intocavel:
		return
	dano = m.sofrer(dano)
	if m.encalhe > 0.0:
		dano *= 2.0
	if sal > 1.0 and not m.firme and no_limpo(m.p):
		dano *= sal
	m.hp -= dano
	m.clarao = 1.0
	if repassa > 0.0 and not _repassando and m.ocupa:
		_repassar(m, dano * repassa)
	if m.hp > 0.001 or m.morta or not m.cede():
		return
	m.morta = true
	estourou.emit(m)
	m.ao_estourar(elo)
	if pingos > 0 and m.inimiga:
		for k in mini(pingos, TIROS - _tiros.size()):
			_tiros.append([m.p, Vector2.from_angle(TAU * k / pingos + m.giro) * 820.0, 0.42, { m: true }])
	if corrente > 0 and elo < 3 and m.ocupa:
		var perto := lista.filter(func(o: Mancha) -> bool: return not o.morta and o.nasce <= 0.0 and not o.molhada and o.p.distance_to(m.p) < 300.0)
		perto.sort_custom(func(a: Mancha, b: Mancha) -> bool: return a.p.distance_squared_to(m.p) < b.p.distance_squared_to(m.p))
		for o in perto.slice(0, corrente):
			if o.morta:
				continue
			raio(m.p, o.p)
			ferir(o, descarga(o, dano * corrente_parte), elo + 1)

## No nó, o dano que vem de outra mancha tem teto. A descarga do verniz cresce com a onda e passa pela corrente:
## sem isso, uma onda alta acabava a luta em um instante.
func descarga(o: Mancha, dano: float) -> float:
	return minf(dano, o.cheio * float(regras.teto_no)) if o.firme else dano

## Fila: o que acontece por causa do repasse não é repassado de novo.
func _repassar(m: Mancha, dano: float) -> void:
	_repassando = true
	for o in lista.duplicate():
		if o != m and o.tipo == m.tipo and alcancavel(o):
			if _raios.size() < 24:
				raio(m.p, o.p)
			ferir(o, dano, 9)
	_repassando = false

## Faísca entre duas manchas, só desenho.
func raio(de: Vector2, para: Vector2) -> void:
	_raios.append([de, para, 1.0])

func _limpar_mortas() -> void:
	for i in range(lista.size() - 1, -1, -1):
		if lista[i].morta:
			if lista[i] == chefe:
				chefe = null
			lista.remove_at(i)

# ---------- desenho ----------

func _draw() -> void:
	for q in pistas:
		# Lupa: o lugar da pista pisca quando o cursor chega perto
		var k: float = q[1] * (0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.009))
		draw_rect(Rect2(q[0] - Vector2(34, 3) * k, Vector2(68, 6) * k), Color(1, 0.94, 0.66, k))
		draw_rect(Rect2(q[0] - Vector2(3, 34) * k, Vector2(6, 68) * k), Color(1, 0.94, 0.66, k))
		draw_rect(Rect2(q[0] - Vector2(44, 44), Vector2(88, 88)), Color(OURO, k * 0.7), false, 4.0)
	for m in lista:
		if m.tipo == "poca":               # no chão, embaixo de tudo
			desenho.desenhar(self, m)
	for m in lista:
		if m.tipo == "trem" and m.puxa():
			desenho.trilho(self, m)
		if m.tipo == "no_janela":
			for k in 4:
				desenho.janela(self, m.janela(k), k == m.aberta, m.fechada)
		if m.tipo == "no_colo" and m.nasce <= 0.0:
			desenho.calma(self, m)
		if m.pino != Vector2.INF:
			desenho.pendurar(self, m)
		if m.par and m.tipo == "roda" and m.nasce <= 0.0:
			desenho.rastro(self, m)
		if m.par and m.tipo != "roda" and m.get_instance_id() < m.par.get_instance_id():
			desenho.ligar(self, m, m.par)
	for m in lista:
		if not m.abrigo and m.tipo != "poca":
			desenho.desenhar(self, m)
	for m in lista:                    # os guardados, por cima de quem os guarda
		if m.abrigo:
			desenho.desenhar(self, m)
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
	var tam := Letra.alvo(40, 52)
	for t in _textos:
		var a: float = minf(1.0, t[3] * 2.0)
		var q: Vector2 = t[0] + Vector2(-320, -40.0 - (1.0 - t[3]) * 60.0)
		draw_string_outline(_fonte, q, t[1], HORIZONTAL_ALIGNMENT_CENTER, 640, tam, 14, Color(0.03, 0.03, 0.04, a))
		draw_string(_fonte, q, t[1], HORIZONTAL_ALIGNMENT_CENTER, 640, tam, Color(t[2], a))

func _raio(a: Vector2, b: Vector2, vida: float) -> void:
	var n := maxi(2, int(a.distance_to(b) / 22.0))
	var lado := (b - a).normalized().orthogonal()
	for k in n + 1:
		var p := a.lerp(b, k / float(n)) + lado * randf_range(-9, 9)
		var t := 4.0 + 6.0 * vida
		draw_rect(Rect2(p - Vector2(t, t), Vector2(t, t) * 2.0), Color(1, 0.95, 0.8, vida))
