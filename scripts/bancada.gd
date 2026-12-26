class_name Bancada
extends Control
## A árvore de upgrades na bancada do ateliê: potes de tinta ligados por fio, com câmera, compra e animação.
## Posições, preços e textos vêm de dados/arvore.json; as regras de compra estão em progresso.gd.

signal comprou(u: Dictionary)

const CEL := 158.0             ## distância entre potes, com zoom 1
const LADO_POTE := 28          ## o pote é desenhado em 28x28 e ampliado em número inteiro
const PAPEL := Color("e8d9bd")
const BREU := Color("24121f")
const MESA := Color("3a1c27")
const TABUA := Color("57302e")
const AREIA := Color("d3b492")
const CREME := Color("fff1d6")
const OURO := Color("ffd05c")
const ANIL := Color("cbb4ff")
const LEGENDA := 60.0         ## altura da faixa com os tipos, embaixo da árvore
const PODE := Color("7fe05a")       ## borda e luz dos potes que o saldo já paga

var prog: Progresso
var sel := "forca"             ## pote descrito na ficha
var margem_baixo := 0.0        ## espaço ocupado pelo bilhete de Helena
var pelo_mouse := true         ## a ficha segue o mouse; as setas e o controle desligam até ele se mexer
var tempo := 0.0
var _z := 1.0
var _v := Vector2.ZERO         ## onde fica a Força, na bancada
var _alvo_z := 1.0
var _alvo_v := Vector2.ZERO
var _solta := false            ## o jogador mexeu na câmera: não reenquadrar sozinho
var _arrasta := false
var _segura := 0.0             ## botão apertado sobre um pote: compra em sequência
var _apertado := ""
var _nasceu := {}              ## id: hora em que o pote apareceu
var _pulo := {}                ## id: força do salto de compra
var _nega := 0.0               ## treme quando não dá para comprar
var _gotas: Array = []         ## [pos, vel, vida, cor]
var _potes := {}
var _fundo: Texture2D = load("res://arte/bancada.png")
var _fonte: Font = load("res://fontes/Jersey15-Regular.ttf")

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## Prepara a árvore para ser mostrada. Os potes novos desde a última visita nascem na tela.
func abrir() -> void:
	_solta = false
	_apertado = ""
	_gotas.clear()
	_marcar_novos(0.35)
	_enquadrar()
	if _nasceu.size() <= 2:
		_z = _alvo_z
		_v = _alvo_v

func esquecer() -> void:
	_nasceu.clear()

func _marcar_novos(espera: float) -> bool:
	var primeiro := _nasceu.is_empty()
	var novos := false
	for u in prog.upgrades:
		if prog.estado(u) == "":
			_nasceu.erase(u.id)
		elif not _nasceu.has(u.id):
			_nasceu[u.id] = -10.0 if primeiro else tempo + espera
			novos = true
	return novos

# ---------- câmera ----------

func _enquadrar() -> void:
	var r := Rect2()
	var tem := false
	for u in prog.upgrades:
		if prog.estado(u) == "":
			continue
		var p := Vector2(u.x, u.y) * CEL
		r = r.expand(p) if tem else Rect2(p, Vector2.ZERO)
		tem = true
	r = r.grow_individual(95, 95, 95, 125)
	var cabe := size - Vector2(0, margem_baixo + LEGENDA)
	_alvo_z = clampf(minf(cabe.x / r.size.x, cabe.y / r.size.y), 0.3, 1.0)
	_alvo_v = cabe / 2.0 - r.get_center() * _alvo_z

func zoom(f: float, em: Vector2) -> void:
	var z := clampf(_alvo_z * f, 0.35, 1.4)
	_alvo_v = em - (em - _alvo_v) * z / _alvo_z
	_alvo_z = z
	_solta = true

func arrastar(d: Vector2) -> void:
	_alvo_v += d
	_v += d
	_solta = true

func _lugar(u: Dictionary) -> Vector2:
	return _v + Vector2(u.x, u.y) * CEL * _z

func _escala() -> int:
	return clampi(roundi(4.0 * _z), 2, 4)

## Pote sob o ponto p (na bancada), ou "".
func em(p: Vector2) -> String:
	for u in prog.upgrades:
		if prog.estado(u) != "" and _lugar(u).distance_to(p) < maxf(LADO_POTE * _escala() * 0.5, 30.0):
			return u.id
	return ""

# ---------- compra ----------

func apertar(p: Vector2) -> void:
	_apertado = em(p)
	_segura = 0.42
	if _apertado != "":
		sel = _apertado
		tentar(_apertado)

## Compra o pote da ficha; segurar compra em sequência.
func apertar_escolhido() -> void:
	_apertado = sel
	_segura = 0.42
	tentar(sel)

## Leva a ficha ao pote mais próximo naquela direção.
func andar(d: Vector2) -> void:
	pelo_mouse = false
	var de := prog.u(sel)
	var nota := INF
	for u in prog.upgrades:
		var v := Vector2(u.x - de.x, u.y - de.y)
		var frente := v.dot(d)
		if frente <= 0.0 or prog.estado(u) == "":
			continue
		var n := frente + absf(v.cross(d)) * 2.5
		if n < nota:
			nota = n
			sel = u.id
	_seguir_escolhido()

## Move a câmera só o bastante para o pote da ficha aparecer.
func _seguir_escolhido() -> void:
	var u := prog.u(sel)
	var p := _alvo_v + Vector2(u.x, u.y) * CEL * _alvo_z
	_alvo_v += p.clamp(Vector2(95, 95), size - Vector2(95, 125.0 + margem_baixo + LEGENDA)) - p

func aproximar(f: float) -> void:
	pelo_mouse = false
	var u := prog.u(sel)
	zoom(f, _alvo_v + Vector2(u.x, u.y) * CEL * _alvo_z)

func soltar() -> void:
	_apertado = ""

func tentar(id: String) -> bool:
	var u := prog.u(id)
	if not prog.comprar(u):
		_nega = 1.0
		_apertado = ""
		return false
	_pulo[id] = 1.0
	for i in 14:
		_gotas.append([_lugar(u), Vector2.from_angle(randf() * TAU) * randf_range(160, 520), 1.0, _cor(u)])
	if _marcar_novos(0.12) and not _solta:
		_enquadrar()
	comprou.emit(u)
	return true

func _process(dt: float) -> void:
	tempo += dt
	var k := 1.0 - exp(-7.0 * dt)
	_z = lerpf(_z, _alvo_z, k)
	_v = _v.lerp(_alvo_v, k)
	_nega *= exp(-7.0 * dt)
	for id in _pulo:
		_pulo[id] *= exp(-7.0 * dt)
	for g in _gotas:
		g[0] += g[1] * dt
		g[1] = g[1] * exp(-3.0 * dt) + Vector2(0, 500.0 * dt)
		g[2] -= dt * 1.6
	_gotas = _gotas.filter(func(g: Array) -> bool: return g[2] > 0.0)
	if not visible:
		return
	if _apertado != "":
		_segura -= dt
		if _segura <= 0.0:
			_segura = 0.09
			tentar(_apertado)
	var sobre := em(get_local_mouse_position()) if pelo_mouse else ""
	if sobre != "" and Rect2(Vector2.ZERO, size).has_point(get_local_mouse_position()):
		sel = sobre
	queue_redraw()

# ---------- desenho ----------

## A cor diz o tipo do pote; as ferramentas de cada quadro levam a cor da tinta que as abre.
func _cor(u: Dictionary) -> Color:
	return Color(prog.cor_tinta(u).cor if u.moeda == "tinta" else u.cor)

func _draw() -> void:
	draw_texture_rect_region(_fundo, Rect2(Vector2.ZERO, size), Rect2(position / 4.0, size / 4.0))
	for u in prog.upgrades:
		_fio(u)
	if prog.sem_rodada():
		_acender(prog.u(Demo.dados.pote))
	for u in prog.upgrades:      # todos antes dos potes, para a luz não cobrir o preço do vizinho
		if prog.pode(u) and _idade(u.id) > 0.2:
			_brilho(u)
	for u in prog.upgrades:
		_pote(u)
	if not prog.sem_rodada():
		_legenda()
	for g in _gotas:
		var m: float = 5.0 + 5.0 * g[2]
		draw_rect(Rect2(g[0] - Vector2(m, m), Vector2(m, m) * 2.0), Color(g[3], minf(1.0, g[2] * 2.0)))

## Os tipos que já apareceram, com a cor de cada um e quantos potes dele o saldo paga.
func _legenda() -> void:
	var tipos := []
	var soma := 0.0
	for r: Dictionary in prog.ramos:
		var dele := prog.upgrades.filter(func(u: Dictionary) -> bool: return u.ramo == r.nome and prog.estado(u) != "")
		if dele.is_empty():
			continue
		tipos.append([r, dele.filter(prog.pode).size()])
		soma += _fonte.get_string_size(r.nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	var faixa := Rect2(20, size.y - margem_baixo - LEGENDA, size.x - 40.0, 48)
	draw_rect(faixa, Color(BREU, 0.72))
	draw_rect(Rect2(faixa.position, Vector2(faixa.size.x, 4)), TABUA)
	var folga := minf(56.0, (faixa.size.x - 24.0 - soma) / tipos.size() - 84.0)
	var x := faixa.position.x + 32.0
	var y := faixa.position.y + 26.0
	for t: Array in tipos:
		_disco_de_luz(Vector2(x, y), 14.0, PAPEL)
		_disco_de_luz(Vector2(x, y), 10.0, Color(t[0].cor))
		draw_string(_fonte, Vector2(x + 24.0, y + 11.0), t[0].nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, CREME)
		x += 24.0 + _fonte.get_string_size(t[0].nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
		if t[1] > 0:
			_disco_de_luz(Vector2(x + 26.0, y), 16.0, PODE.darkened(0.45))
			draw_string(_fonte, Vector2(x + 6.0, y + 10.0), str(t[1]), HORIZONTAL_ALIGNMENT_CENTER, 40, 28, CREME)
		x += 60.0 + folga

## A luz do pote que espera no jogo completo: a mesa escurece e ele fica aceso, tremendo como chama.
func _acender(u: Dictionary) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(BREU, 0.45))
	var c := _lugar(u).snappedf(4.0)
	var treme := 0.0 if Opcoes.suave else 5.0 * sin(tempo * 7.0) + 4.0 * sin(tempo * 11.3)
	for i in 6:
		_disco_de_luz(c, (190.0 - i * 24.0 + treme) * maxf(_z, 0.7), Color(OURO, 0.11))

## Círculo em faixas de 4 pixels, para combinar com o resto do desenho.
func _disco_de_luz(c: Vector2, r: float, cor: Color) -> void:
	for y in range(-int(r / 4.0), int(r / 4.0) + 1):
		var meia := snappedf(sqrt(maxf(0.0, r * r - y * y * 16.0)), 4.0)
		draw_rect(Rect2(c + Vector2(-meia, y * 4.0), Vector2(meia * 2.0, 4.0)), cor)

func _idade(id: String) -> float:
	return tempo - float(_nasceu.get(id, tempo))

func _fio(u: Dictionary) -> void:
	if u.pai == "" or prog.estado(u) == "" or prog.estado(prog.u(u.pai)) == "":
		return
	var viva: bool = prog.niveis[u.id] > 0
	var de := _lugar(prog.u(u.pai))
	var ate := _lugar(u)
	var n := maxi(2, roundi(de.distance_to(ate) / 7.0))
	var cor := Color("7d5244")
	if viva:
		cor = _cor(u) if u.moeda == "tinta" else Color("f0dcb4")
	elif prog.aberto(u):
		cor = Color("c4a07a")
	var barriga := 9.0 * _z if u.y == prog.u(u.pai).y else 0.0
	var cresce := clampf(_idade(u.id) * 5.0 + 1.0, 0.0, 1.0)
	for i in roundi((n + 1) * cresce):
		if not viva and i % 4 > 1:
			continue
		var q := i / float(n)
		var p := (de.lerp(ate, q) + Vector2(0, barriga * sin(PI * q))).snappedf(4.0)
		draw_rect(Rect2(p - Vector2(4, 4), Vector2(8, 8)), cor)

## A luz verde atrás do pote que o saldo já paga.
func _brilho(u: Dictionary) -> void:
	var c := _lugar(u).snappedf(4.0)
	var m := LADO_POTE * _escala() * 0.5
	var pulsa := 0.5 if Opcoes.suave else 0.5 + 0.5 * sin(tempo * 4.0)
	_disco_de_luz(c, m + 10.0, Color(PODE, 0.16 + 0.14 * pulsa))
	_disco_de_luz(c, m + 2.0, Color(PODE, 0.3 + 0.15 * pulsa))

func _pote(u: Dictionary) -> void:
	var s := prog.estado(u)
	if s == "":
		return
	var t := _idade(u.id)
	if t < 0.0:
		return
	var esc := _escala() * (1.0 + 0.22 * float(_pulo.get(u.id, 0.0)))
	if t < 0.4:
		esc *= 1.0 - exp(-t * 11.0) * cos(t * 17.0)      # nasce com um pulinho
	var c := _lugar(u).round()
	if sel == u.id and _nega > 0.05:
		c.x += sin(tempo * 70.0) * 7.0 * _nega
	var m := LADO_POTE * esc * 0.5
	draw_texture_rect(_figura(u, s), Rect2(c - Vector2(m, m), Vector2(m, m) * 2.0), false)
	if sel == u.id:
		_anel(c, m + 14.0, 3.0, CREME, 3)
	var txt := ""
	var cor := (ANIL if u.moeda == "anil" else AREIA).darkened(0.2)
	if s != "sombra" and s != "fechado":
		if prog.no_teto(u):
			txt = tr("POTE_CHEIO_CURTO") if u.max > 1 and _z > 0.42 else ""      # de longe, só os preços
			cor = AREIA.darkened(0.2)
		elif u.moeda == "tinta":
			txt = tr("MOEDA_TINTA_1") % 1
			if s == "pode":
				cor = CREME
		else:
			txt = Progresso.numero(prog.custo(u))
			if s == "pode":
				cor = ANIL if u.moeda == "anil" else OURO
	if txt != "":
		var tam := Letra.linha(_fonte, txt, 30 if _z > 0.62 else 24, CEL * _z + 8.0)
		var y := c.y + m + tam * 0.62
		draw_string_outline(_fonte, Vector2(c.x - 90, y), txt, HORIZONTAL_ALIGNMENT_CENTER, 180, tam, 10, BREU)
		draw_string(_fonte, Vector2(c.x - 90, y), txt, HORIZONTAL_ALIGNMENT_CENTER, 180, tam, cor)

## Anel de quadradinhos; falha > 0 deixa o traço tracejado.
func _anel(c: Vector2, r: float, m: float, cor: Color, falha := 0) -> void:
	var n := roundi(r * TAU / (m * 2.0))
	for i in n:
		if falha > 0 and (i / falha) % 2 == 1:
			continue
		var p := c + Vector2.from_angle(TAU * i / n) * r
		draw_rect(Rect2(p - Vector2(m, m), Vector2(m, m) * 2.0), cor)

func icone(u: Dictionary) -> PackedByteArray:
	return (u.icone as String).hex_decode()

func _figura(u: Dictionary, s: String) -> Texture2D:
	var espera := s == "tem" and not prog.no_teto(u)      # já comprado, mas falta saldo para o próximo nível
	var chave: String = u.id + s + ("espera" if espera else "")
	if _potes.has(chave):
		return _potes[chave]
	var im := Image.create_empty(LADO_POTE, LADO_POTE, false, Image.FORMAT_RGBA8)
	var r := 13.0 if u.moeda == "tinta" else 11.0
	var cor := _cor(u).lerp(BREU, 0.36) if espera else _cor(u)
	var vivo := s == "tem" or s == "pode"
	var somb := s == "sombra"
	var fechado := s == "fechado"
	if r < 13.0:
		_disco(im, r, BREU, Vector2(1, 2))
	_disco(im, r, Color("4d2c2e") if somb else Color("8a6652") if fechado else PODE if s == "pode" else PAPEL)
	_disco(im, r - 2.0, Color("3a2027") if somb else Color("5e4038") if fechado else PODE.darkened(0.45) if s == "pode" else Color("a98f72"))
	_disco(im, r - 3.0, cor if vivo else Color("33191f") if somb else Color("452a2c"))
	if not somb:
		_luz_na_borda(im, r)
	if vivo:
		for q: Array in [[9, 5, 6, cor.lightened(0.28)], [7, 6, 3, cor.lightened(0.28)], [12, 22, 7, cor.darkened(0.25)], [17, 21, 3, cor.darkened(0.25)]]:
			im.fill_rect(Rect2i(q[0], q[1], q[2], 1), q[3])
	var tom := Color("cdb08c")
	if vivo:
		tom = MESA if cor.v > 0.85 else PAPEL.darkened(0.15) if espera else Color("fff6e0")
	elif fechado:
		tom = Color("a98f72")
	if somb:
		var duvida := ["0110", "1001", "0010", "0000", "0010"]
		for y in 5:
			for x in 4:
				if duvida[y][x] == "1":
					im.set_pixel(12 + x, 11 + y, Color("7a5250"))
	else:
		var b := icone(u)
		for y in 8:
			for x in 8:
				if b[y] >> (7 - x) & 1:
					im.set_pixel(10 + x, 10 + y, tom)
	_potes[chave] = ImageTexture.create_from_image(im)
	return _potes[chave]

## A luz vem do alto, à esquerda: clareia esse lado da boca do pote e escurece o outro.
func _luz_na_borda(im: Image, r: float) -> void:
	for y in LADO_POTE:
		for x in LADO_POTE:
			var v := Vector2(x - 13.5, y - 13.5)
			var lado := v.normalized().dot(Vector2(-0.6, -0.8))
			if v.length() > r - 2.0 and v.length() <= r and absf(lado) > 0.55:
				var c := im.get_pixel(x, y)
				im.set_pixel(x, y, c.lightened(0.55) if lado > 0.0 else c.darkened(0.28))

func _disco(im: Image, r: float, cor: Color, fora := Vector2.ZERO) -> void:
	for y in LADO_POTE:
		for x in LADO_POTE:
			if Vector2(x - 13.5, y - 13.5).distance_to(fora) <= r:
				im.set_pixel(x, y, cor)
