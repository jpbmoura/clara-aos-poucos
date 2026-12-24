class_name ParedeCasa
extends Tela
## A parede da casa de Helena vista de perto: os dez quadros, quantas pistas faltam em cada um e, para quem achou todas,
## o desenho que Clara fez. Num quadro pronto, parar o cursor sobre uma pista que falta a encontra.

signal achou                   ## uma pista nova: jogo.gd grava o progresso

const POR_QUADRO := 3
const TOTAL := 30
const LUGAR := Rect2(240, 64, 1440, 810)       ## o quadro aberto
const DESENHO := Rect2(816, 782, 288, 162)
const PARADO := 0.35           ## segundos com o cursor sobre a pista até ela aparecer
const PERTO := 320.0           ## distância em que o cursor começa a brilhar

var foco := 0                  ## 0 a 9: os quadros; 10: o desenho
var aberto := -1               ## o quadro na tela, ou -1 na parede
var _tela := 0                 ## qual tela do quadro aberto
var _telas: Array[int] = []    ## posições, em prog.quadros, das telas prontas do quadro aberto
var _pequenos: Array[ImageTexture] = []
var _figura: Texture2D
var _sobre := 0.0              ## tempo com o cursor na mesma pista
var _calor := 0.0
var _luz: Array = []           ## brilhos da pista achada: [posição, velocidade, vida]
var _nova := -1                ## pista recém-achada, com o nome aceso
var _sala: Texture2D = load("res://arte/sala.png")
var _desenho: Texture2D = load("res://arte/desenho_clara.png")

func abrir() -> void:
	super()
	aberto = -1
	foco = clampi(foco, 0, 10 if completa() else 9)
	_pequenos.clear()
	for n in range(1, 11):
		_pequenos.append(ImageTexture.create_from_image(Quadro.na_parede(prog, n)))

func pistas_de(n: int) -> int:
	var s := 0
	for i in prog.quadros.size():
		if int(prog.quadros[i].quadro) == n:
			s += prog.fichas[i].pistas.size()
	return s

func achadas() -> int:
	var s := 0
	for f in prog.fichas:
		s += f.pistas.size()
	return s

func completa() -> bool:
	return achadas() >= TOTAL

# ---------- entrada ----------

func _lugar(i: int) -> Rect2:
	return DESENHO if i == 10 else Rect2(132 + (i % 5) * 342, 170 + (i / 5) * 290, 288, 162)

func _bt_lado(d: int) -> Rect2:
	return Rect2(100 if d < 0 else 1716, 380, 104, 170)

func _bt_voltar() -> Rect2:
	return Rect2(1480, 990, 380, 60)

func _sob(p: Vector2) -> int:
	for i in (11 if completa() else 10):
		if _lugar(i).grow(20).has_point(p):
			return i
	return -1

func mover(p: Vector2, _apertado: bool) -> void:
	var i := _sob(p)
	if aberto < 0 and i >= 0 and i != foco:
		foco = i
		musica.passar()

func clicar(p: Vector2) -> void:
	if _bt_voltar().has_point(p):
		_voltar()
	elif aberto == 11:
		_voltar()
	elif aberto < 0:
		if _sob(p) >= 0:
			foco = _sob(p)
			_entrar()
	else:
		for d: int in [-1, 1]:
			if _bt_lado(d).has_point(p):
				_andar(d)

func tecla(ev: InputEvent) -> bool:
	if ev.is_action_pressed("ui_cancel"):
		_voltar()
	elif ev.is_action_pressed("ui_accept"):
		var p := get_local_mouse_position()
		if Direcional.no_controle and (_bt_voltar().has_point(p) or aberto >= 0):
			clicar(p)
		elif aberto < 0:
			_entrar()
	elif ev.is_action_pressed("ui_left", true) or ev.is_action_pressed("ui_right", true):
		_andar(1 if ev.is_action_pressed("ui_right", true) else -1)
	elif ev.is_action_pressed("ui_up") or ev.is_action_pressed("ui_down"):
		_descer(ev.is_action_pressed("ui_down"))
	else:
		return false
	return true

func _andar(d: int) -> void:
	if aberto < 0:
		foco = posmod(foco + d, 11 if completa() else 10)
	elif aberto <= 10 and _tela + d >= 0 and _tela + d < _telas.size():
		_abrir_tela(_tela + d)
	else:
		return
	musica.passar()

func _descer(baixo: bool) -> void:
	if aberto >= 0:
		return
	if foco == 10:
		foco = 10 if baixo else 7
	elif baixo:
		foco = foco + 5 if foco < 5 else (10 if completa() else foco)
	elif foco >= 5:
		foco -= 5

func _entrar() -> void:
	if foco == 10:
		aberto = 11
		_figura = _desenho
		musica.confirmar()
		return
	if not Quadro.pronto(prog, foco + 1):
		return
	musica.confirmar()
	_telas.clear()
	for i in prog.quadros.size():
		if int(prog.quadros[i].quadro) == foco + 1:
			_telas.append(i)
	aberto = foco + 1
	_abrir_tela(0)

func _abrir_tela(i: int) -> void:
	_tela = i
	_figura = load(prog.quadros[_telas[i]].verdadeira)
	_sobre = 0.0
	_nova = -1
	_luz.clear()

func _voltar() -> void:
	musica.passar()
	if aberto < 0:
		seguir.emit()
	aberto = -1

# ---------- procura ----------

## A área da pista na tela. As medidas nos dados são em blocos da parede.
func _area(a: Array) -> Rect2:
	var k := LUGAR.size.x / Parede.LARG
	return Rect2(LUGAR.position + Vector2(a[0], a[1]) * k, Vector2(a[2], a[3]) * k)

func passo(dt: float) -> void:
	for l: Array in _luz:
		l[0] += l[1] * dt
		l[1] *= exp(-3.0 * dt)
		l[2] -= dt
	if aberto > 0 and aberto <= 10:
		procurar(get_local_mouse_position(), dt)

func procurar(p: Vector2, dt: float) -> void:
	var i := _telas[_tela]
	var calor := 0.0
	var em := -1
	var lista: Array = prog.quadros[i].pistas
	for n in lista.size():
		if n in prog.fichas[i].pistas:
			continue
		var r := _area(lista[n].area).grow(12)
		calor = maxf(calor, 1.0 - p.distance_to(p.clamp(r.position, r.end)) / PERTO)
		if r.has_point(p):
			em = n
	_calor = lerpf(_calor, calor, 1.0 - exp(-8.0 * dt))
	_sobre = _sobre + dt if em >= 0 else 0.0
	if _sobre > PARADO:
		_achar(i, em)

func _achar(i: int, n: int) -> void:
	_sobre = 0.0
	_nova = n
	prog.fichas[i].pistas.append(n)
	musica.pista()
	var c := _area(prog.quadros[i].pistas[n].area).get_center()
	for k in 40:
		_luz.append([c, Vector2.from_angle(acaso.randf() * TAU) * acaso.randf_range(120, 620), acaso.randf_range(0.6, 1.3)])
	achou.emit()

# ---------- desenho ----------

func _draw() -> void:
	var l := trecho(0.0, 0.4) * (0.8 if aberto < 0 else 0.4)
	draw_texture_rect(_sala, Rect2(0, 0, 1920, 1080), false, Color(l, l, l))
	if aberto < 0:
		_parede()
	elif aberto == 11:
		_folha(Rect2(288, 90, 1344, 756))
	else:
		_quadro()
	var v := _bt_voltar()
	txt(tr("MENU_VOLTAR"), v.position.x, v.position.y + 42, 40, CREME if v.has_point(get_local_mouse_position()) else AREIA, v.size.x, HORIZONTAL_ALIGNMENT_RIGHT)

func _parede() -> void:
	txt(tr("PAREDE_TITULO"), 0, 92, 64, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	for i in 10:
		var r := _lugar(i)
		var pronto := Quadro.pronto(prog, i + 1)
		var forte := (1.0 if pronto else 0.6) * trecho(0.1 + i * 0.05, 0.4 + i * 0.05)
		if forte <= 0.01:
			continue
		if foco == i:
			draw_rect(r.grow(28), Color(OURO, 0.9))
		Quadro.moldura(self, r, 18, forte)
		draw_texture_rect(_pequenos[i], r, false, Color(forte, forte, forte))
		if pronto:
			var n := pistas_de(i + 1)
			txt(tr("PAREDE_PISTAS") % [n, POR_QUADRO], r.position.x, r.end.y + 58, 34, OURO if n >= POR_QUADRO else AREIA, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	if completa():
		if foco == 10:
			draw_rect(DESENHO.grow(10), OURO)
		_folha(DESENHO)
	txt(tr("PAREDE_TOTAL") % [achadas(), TOTAL], 132, 1032, 40, AREIA)

## O desenho de Clara, preso à parede por uma tacha.
func _folha(r: Rect2) -> void:
	draw_rect(Rect2(r.position + Vector2(8, 10), r.size), Color(Bancada.BREU, 0.6))
	draw_texture_rect(_desenho, r, false)
	draw_circle(Vector2(r.get_center().x, r.position.y + 6), 8, OURO)

func _quadro() -> void:
	var i := _telas[_tela]
	var q: Dictionary = prog.quadros[i]
	Quadro.moldura(self, LUGAR, 36, 1.0)
	draw_texture_rect(_figura, LUGAR, false)
	for d: int in [-1, 1]:
		if _tela + d >= 0 and _tela + d < _telas.size():
			var b := _bt_lado(d)
			var c := b.get_center()
			var cor := OURO if b.has_point(get_local_mouse_position()) else AREIA
			draw_colored_polygon(PackedVector2Array([c + Vector2(24 * d, 0), c + Vector2(-18 * d, -42), c + Vector2(-18 * d, 42)]), cor)
	txt(tr("NOME_ANO") % [q.nome, q.ano], 132, 968, 48)
	if _telas.size() > 1:
		txt(tr("BANCADA_TELA") % [_tela + 1, _telas.size()], 132, 1024, 34, AREIA)
	for n in q.pistas.size():
		var tem: bool = n in prog.fichas[i].pistas
		var cor := Bancada.AREIA if not tem else (OURO if n == _nova else CREME)
		draw_rect(Rect2(640, 944 + n * 42, 20, 20), Color("4fcdbf") if tem else Bancada.BREU)
		txt(q.pistas[n].nome if tem else tr("BANCADA_PISTA"), 680, 966 + n * 42, 36, cor, 800)
	_brilhos()

## O cursor esquenta perto do que falta achar.
func _brilhos() -> void:
	var p := get_local_mouse_position()
	if _calor > 0.02 and LUGAR.has_point(p):
		for k in 3:
			draw_arc(p, 26.0 + k * 12.0 + 4.0 * sin(idade * 6.0), 0.0, TAU, 32, Color(OURO, _calor * (0.8 - k * 0.22)), 4.0)
	for l: Array in _luz:
		if l[2] > 0.0:
			draw_rect(Rect2((l[0] as Vector2).snapped(Vector2(5, 5)), Vector2(10, 10)), Color(Color("4fcdbf"), minf(1.0, l[2] * 2.0)))
