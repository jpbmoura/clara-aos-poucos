class_name Caderno
extends Tela
## O caderno da bancada: uma página para a primeira carta e uma para cada quadro que já deu notícia. À esquerda, o quadro com
## e sem o azul, separados pelo cursor; à direita, o bilhete e a carta de Helena. Só entra aqui o que o jogador já recebeu.

const LIVRO := Rect2(60, 96, 1800, 880)
const MEIO := 988.0                             ## a costura entre as duas páginas
const LUGAR := Rect2(84, 204, 864, 486)         ## a pintura, a 3 pontos por pixel
const TEXTO := Rect2(1034, 132, 780, 820)
const ABA := Vector2(76, 64)
const LETRA := 38
const LETRA_MENOR := 34
const TONS := { "capa": "57302e", "folha": "f3e6cb", "luz": "fff8e4", "dobra": "dcc9a2", "titulo": "9c4323", "apagada": "8a6a55" }

var pagina := 0
var paginas: Array[int] = []   ## 0: a primeira carta; 1 a 10: os quadros
var corte := 0.5               ## parte da pintura, a partir da esquerda, que aparece azul
var _alvo := 0.5
var _parte := 0
var _telas: Array[int] = []    ## posições, em prog.quadros, das partes que a página mostra
var _verdadeira: Texture2D
var _falsa: Texture2D          ## null enquanto a parte não está pronta: aí não há o que comparar
var _linhas: Array = []        ## [texto, x, y, tamanho, cor, fonte]
var _letra := LETRA
var _mesa: Texture2D = load("res://arte/mesa.png")
var _envelope: Texture2D = load("res://arte/envelope_aberto.png")

func abrir() -> void:
	super()
	paginas = [0]
	for n in range(1, 11):
		if not _partes(n).is_empty():
			paginas.append(n)
	# abre no que chegou por último; terminada a história, do começo
	_virar(0 if prog.terminou() else paginas.size() - 1)

## As partes prontas do quadro n ou, se só o bilhete chegou, a que está em curso.
func _partes(n: int) -> Array[int]:
	var r: Array[int] = []
	for i in mini(prog.quadro + 1, prog.quadros.size()):
		if int(prog.quadros[i].quadro) == n and (i < prog.quadro or (r.is_empty() and prog.fichas[i].metade)):
			r.append(i)
	return r

func comparando() -> bool:
	return _falsa != null

## Os textos de Helena da página: [título, parágrafos, assinatura].
func textos(n: int) -> Array:
	if n == 0:
		return [[tr("CARTA_TITULO"), [prog.abertura.texto, prog.abertura.ps], tr("ASSINATURA")]]
	var r := []
	for i in prog.quadros.size():
		var q: Dictionary = prog.quadros[i]
		if int(q.quadro) != n:
			continue
		# quem venceu o quadro sem parar na bancada também fica com o bilhete
		if q.carta_metade != "" and (prog.fichas[i].metade or i < prog.quadro):
			r.append([tr("BILHETE_TITULO"), [q.carta_metade], ""])
		if q.carta != "" and i < prog.quadro:
			r.append([tr("CARTA_TITULO"), [q.carta], tr("ASSINATURA")])
	if n == 10 and prog.terminou():
		r.append([tr("CARTA_TITULO"), Idioma.parte("final", (load("res://dados/final.json") as JSON).data.carta), tr("ASSINATURA")])
	return r

func _virar(i: int) -> void:
	pagina = i
	_telas = _partes(paginas[i])
	_escrever()
	if not _telas.is_empty():
		_abrir_parte(0)
	else:
		_verdadeira = null
		_falsa = null

func _abrir_parte(i: int) -> void:
	_parte = i
	_alvo = 0.5
	corte = 0.5
	var n := _telas[i]
	var q: Dictionary = prog.quadros[n]
	if n < prog.quadro:
		_verdadeira = load(q.verdadeira)
		_falsa = load(q.falsa)
	else:
		_verdadeira = ImageTexture.create_from_image(Quadro.como_esta(q, prog.fichas[n].camadas))
		_falsa = null

## A letra diminui até os textos caberem na página. Devolve o tamanho usado.
func _escrever() -> int:
	_letra = Letra.alvo(LETRA)
	while _dispor(textos(paginas[pagina])) > TEXTO.size.y and _letra > 20:
		_letra -= 1
	return _letra

func _dispor(lista: Array) -> float:
	_linhas.clear()
	var y := 0.0
	for t: Array in lista:
		if y > 0.0:
			y += 34.0
		y += 34.0
		_linhas.append([t[0], TEXTO.position.x, TEXTO.position.y + y, 34, Color(TONS.titulo), fonte])
		y += 14.0
		for par: String in t[1]:
			for l in Idioma.linhas(par, fonte, _letra, TEXTO.size.x):
				y += _letra * 1.24
				_linhas.append([l, TEXTO.position.x, TEXTO.position.y + y, _letra, TINTA, fonte])
			y += _letra * 0.4
		if t[2] != "":
			y += 44.0
			var larg := letra_de_mao.get_string_size(t[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x
			_linhas.append([t[2], TEXTO.end.x - larg - 24.0, TEXTO.position.y + y, 48, TINTA, letra_de_mao])
			y += 10.0
	return y

# ---------- entrada ----------

func _aba(i: int) -> Rect2:
	return Rect2(LIVRO.position.x + 32.0 + i * (ABA.x + 10.0), LIVRO.position.y - ABA.y + 4.0, ABA.x, ABA.y)

func _bt_parte(d: int) -> Rect2:
	return Rect2(LUGAR.position.x if d < 0 else LUGAR.end.x - 70.0, 748, 70, 56)

func _bt_voltar() -> Rect2:
	return Rect2(1480, 994, 380, 60)

func _pode_ir(d: int) -> bool:
	return _parte + d >= 0 and _parte + d < _telas.size()

func mover(p: Vector2, _apertado: bool) -> void:
	if comparando() and LUGAR.has_point(p):
		_alvo = (p.x - LUGAR.position.x) / LUGAR.size.x

func clicar(p: Vector2) -> void:
	if _bt_voltar().has_point(p):
		_fechar()
		return
	for i in paginas.size():
		if _aba(i).has_point(p) and i != pagina:
			_virar(i)
			musica.passar()
			return
	for d: int in [-1, 1]:
		if _bt_parte(d).has_point(p):
			_andar_parte(d)

func tecla(ev: InputEvent) -> bool:
	if ev.is_action_pressed("ui_cancel"):
		_fechar()
	elif ev.is_action_pressed("ui_accept"):
		var p := get_local_mouse_position()
		if Direcional.no_controle and not LUGAR.has_point(p):
			clicar(p)
		elif comparando():                 # sem mouse, a tecla troca uma versão pela outra
			_alvo = 0.0 if _alvo > 0.25 else 1.0
			musica.passar()
	elif ev.is_action_pressed("ui_left", true) or ev.is_action_pressed("ui_right", true):
		var i := pagina + (1 if ev.is_action_pressed("ui_right", true) else -1)
		if i >= 0 and i < paginas.size():
			_virar(i)
			musica.passar()
	elif ev.is_action_pressed("ui_up") or ev.is_action_pressed("ui_down"):
		_andar_parte(1 if ev.is_action_pressed("ui_down") else -1)
	else:
		return false
	return true

func _andar_parte(d: int) -> void:
	if _pode_ir(d):
		_abrir_parte(_parte + d)
		musica.passar()

func _fechar() -> void:
	musica.passar()
	seguir.emit()

func passo(dt: float) -> void:
	corte = lerpf(corte, _alvo, 1.0 - exp(-16.0 * dt))

# ---------- desenho ----------

func _draw() -> void:
	draw_texture_rect(_mesa, Rect2(0, 0, 1920, 1080), false, Color(0.7, 0.7, 0.7))
	draw_rect(Rect2(LIVRO.position + Vector2(10, 14), LIVRO.size).grow(12), Color(Bancada.BREU, 0.6))
	draw_rect(LIVRO.grow(12), Color(TONS.capa))
	for i in paginas.size():
		_desenhar_aba(i)
	_folhas()
	if paginas[pagina] == 0:
		draw_texture_rect(_envelope, Rect2(164, 236, 720, 600), false)
	else:
		_quadro()
	for l: Array in _linhas:
		draw_string(l[5], Vector2(l[1], l[2]), l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, l[3], l[4])
	if comparando():
		txt(tr("CADERNO_DICA"), LIVRO.position.x, 1036, 36, CREME)
	var v := _bt_voltar()
	txt(tr("MENU_VOLTAR"), v.position.x, v.position.y + 42, 40, CREME if v.has_point(get_local_mouse_position()) else AREIA, v.size.x, HORIZONTAL_ALIGNMENT_RIGHT)

func _desenhar_aba(i: int) -> void:
	var r := _aba(i)
	var aqui := i == pagina
	var cor := Color(TONS.folha) if aqui else Color(TONS.dobra).darkened(0.12 if r.has_point(get_local_mouse_position()) else 0.3)
	draw_rect(r if aqui else Rect2(r.position + Vector2(0, 10), r.size - Vector2(0, 10)), cor)
	if paginas[i] > 0:
		txt(str(paginas[i]), r.position.x, r.position.y + 48, 40, TINTA, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		return
	# a primeira carta é um envelope
	var e := Rect2(r.position + Vector2(19, 22), Vector2(38, 26))
	draw_rect(e, TINTA)
	draw_rect(e.grow(-3), Color(TONS.luz))
	draw_polyline(PackedVector2Array([e.position + Vector2(2, 3), Vector2(e.get_center().x, e.position.y + 15), Vector2(e.end.x - 2, e.position.y + 3)]), TINTA, 3.0)

func _folhas() -> void:
	draw_rect(LIVRO, Color(TONS.folha))
	draw_rect(Rect2(LIVRO.position, Vector2(LIVRO.size.x, 6)), Color(TONS.luz))
	for i in 4:                    # a sombra que as folhas fazem ao entrar na costura
		draw_rect(Rect2(MEIO - 24 + i * 6, LIVRO.position.y, 48 - i * 12, LIVRO.size.y), Color(Color(TONS.dobra), 0.35))
	for i in 8:
		draw_rect(Rect2(MEIO - 3, LIVRO.position.y + 40 + i * 108, 6, 44), Color(TONS.capa))

func _quadro() -> void:
	var q: Dictionary = prog.quadros[_telas[_parte]]
	txt(tr("NOME_ANO") % [q.nome, q.ano], LUGAR.position.x, 174, 54, Color(TONS.titulo))
	draw_rect(LUGAR.grow(8), TINTA)
	draw_texture_rect(_verdadeira, LUGAR, false)
	if comparando():
		_comparar()
	if _telas.size() > 1:
		txt(tr("BANCADA_TELA") % [_parte + 1, int(q.tela[1])], LUGAR.position.x, 790, 36, TINTA, LUGAR.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		for d: int in [-1, 1]:
			if _pode_ir(d):
				var b := _bt_parte(d)
				var c := b.get_center()
				draw_colored_polygon(PackedVector2Array([c + Vector2(18 * d, 0), c + Vector2(-14 * d, -22), c + Vector2(-14 * d, 22)]), Color(TONS.titulo) if b.has_point(get_local_mouse_position()) else TINTA)
	_pistas()

func _comparar() -> void:
	var x := snappedf(LUGAR.size.x * corte, 3.0)
	if x > 0.0:
		draw_texture_rect_region(_falsa, Rect2(LUGAR.position, Vector2(x, LUGAR.size.y)), Rect2(0, 0, x / 3.0, LUGAR.size.y / 3.0))
	var em := LUGAR.position.x + x
	draw_rect(Rect2(em - 3, LUGAR.position.y, 6, LUGAR.size.y), OURO)
	draw_rect(Rect2(em - 12, LUGAR.get_center().y - 30, 24, 60), TINTA)
	draw_rect(Rect2(em - 9, LUGAR.get_center().y - 27, 18, 54), OURO)
	txt(tr("CADERNO_AZUL"), LUGAR.position.x, 736, 36, TINTA if corte > 0.05 else Color(TONS.apagada))
	txt(tr("CADERNO_SEM_AZUL"), LUGAR.position.x, 736, 36, TINTA if corte < 0.95 else Color(TONS.apagada), LUGAR.size.x, HORIZONTAL_ALIGNMENT_RIGHT)

## As pistas achadas, de todas as partes que a página mostra.
func _pistas() -> void:
	var y := 852.0
	for i in _telas:
		for n in prog.quadros[i].pistas.size():
			var tem: bool = n in prog.fichas[i].pistas
			draw_rect(Rect2(LUGAR.position.x, y - 22, 20, 20), Color("2f9c90") if tem else Color(TONS.dobra))
			txt(prog.quadros[i].pistas[n].nome if tem else tr("BANCADA_PISTA"), LUGAR.position.x + 38, y, 36, TINTA if tem else Color(TONS.apagada), LUGAR.size.x - 38.0)
			y += 44.0
