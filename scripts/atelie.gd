class_name Atelie
extends Control
## Tudo que aparece entre as runs: carta, ficha da árvore, vitória e fim. A árvore em si está em bancada.gd.

signal comprou(u: Dictionary)
signal seguir
signal zerar
signal menu
signal direto                  ## começar já em A Praia

enum { NADA, ENTRADA, INICIO, CARTA, LOJA, VITORIA, FIM }

const CREME := Color("fff1d6")
const OURO := Color("ffd05c")
const AGUA := Color("4fcdbf")
const CINZA := Color(0.62, 0.62, 0.68)
const FUNDO := Color(0.035, 0.035, 0.043)
const PAINEL := Color(0.085, 0.085, 0.1)
const FICHA := 1300.0          ## onde termina a bancada e começa a ficha do pote
const XF := FICHA + 34.0       ## margem do texto da ficha
const LF := 552.0              ## largura da ficha

var tela := NADA
var prog: Progresso
var parede: Parede
var carta := ""                ## bilhete de Helena, quando chega um
var resumo := ""               ## frase do fim da run
var fracao_antes := 0.0        ## quanto estava limpo antes da última run
var pistas_novas: Array = []
var pulso := 0.0
var idade := 0.0               ## segundos desde que a tela abriu
var tem_salvo := false
var _pixels := 0.0
var bancada: Bancada
var _papel: Control            ## bilhete de Helena sobre a mesa, abaixo da árvore
var _telas: Array[Texture2D] = []   ## pinturas mostradas na tela final
var _confirma := 0.0
var _fonte: Font = load("res://fontes/Jersey15-Regular.ttf")

func _ready() -> void:
	size = Vector2(1920, 1080)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	bancada = Bancada.new()
	bancada.prog = prog
	bancada.position = Vector2(0, 84)
	bancada.size = Vector2(FICHA, 996)
	bancada.visible = false
	add_child(bancada)
	_papel = Control.new()
	_papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_papel.visible = false
	add_child(_papel)
	_papel.draw.connect(_bilhete)
	bancada.comprou.connect(func(u: Dictionary) -> void: comprou.emit(u))
	for q in prog.quadros:
		var im := (load(q.verdadeira) as Texture2D).get_image()
		im.resize(840, 480, Image.INTERPOLATE_NEAREST)
		_telas.append(ImageTexture.create_from_image(im))

func abrir(t: int) -> void:
	tela = t
	idade = 0.0
	_confirma = 0.0
	_pixels = prog.pixels
	bancada.visible = t == LOJA
	_papel.visible = t == LOJA and carta != ""
	_papel.queue_redraw()
	if t == LOJA:
		bancada.margem_baixo = 216.0 if carta != "" else 0.0
		_escolher()
		bancada.abrir()
	queue_redraw()

func _process(dt: float) -> void:
	idade += dt
	_confirma = maxf(0.0, _confirma - dt)
	_pixels = lerpf(_pixels, prog.pixels, minf(1.0, dt * 9.0))
	if tela != NADA:
		queue_redraw()

# ---------- áreas clicáveis ----------

func botao() -> Rect2:
	match tela:
		LOJA: return Rect2(XF, 938, LF, 84)
		VITORIA: return Rect2(1330, 930, 480, 84)
	return Rect2(660, 880, 600, 96)

func botao_zerar() -> Rect2:
	return Rect2(710, 996, 500, 56)

func botao_menu() -> Rect2:
	return Rect2(XF, 1032, LF, 40)

func clicar(p: Vector2) -> void:
	if tela == LOJA and botao_menu().has_point(p):
		menu.emit()
		return
	if tela == LOJA and p.x < FICHA and p.y > bancada.position.y:
		bancada.apertar(p - bancada.position)
		return
	if tela == LOJA and _bt_comprar().has_point(p):
		bancada.tentar(bancada.sel)
		return
	if (tela == FIM or (tela == INICIO and tem_salvo)) and botao_zerar().has_point(p):
		if _confirma > 0.0 or tela == FIM:
			zerar.emit()
		else:
			_confirma = 4.0
		return
	if tela == INICIO and not tem_salvo:
		if _bt_praia().has_point(p):
			direto.emit()
		elif _bt_comeco().has_point(p):
			seguir.emit()
		return
	if tela == ENTRADA or tela == INICIO or (tela == CARTA and idade > 0.5):
		seguir.emit()
	elif tela != FIM and botao().has_point(p) and idade > 0.35:
		seguir.emit()

func _bt_comprar() -> Rect2:
	return Rect2(XF, 838, LF, 72)

## Ao abrir, a ficha descreve algo que já dá para comprar: a tinta nova vem antes de tudo.
func _escolher() -> void:
	var barato := INF
	for u in prog.upgrades:
		if not prog.pode(u):
			continue
		var c := -1.0 if u.moeda == "tinta" else float(prog.custo(u)) if u.moeda == "pixels" else 1.0
		if c < barato:
			barato = c
			bancada.sel = u.id
	if prog.estado(prog.u(bancada.sel)) == "":
		bancada.sel = "forca"

# ---------- desenho ----------

func _txt(s: String, x: float, y: float, tam: int, cor := CREME, larg := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(_fonte, Vector2(x, y), s, al, larg, tam, cor)

func _paragrafo(s: String, x: float, y: float, larg: float, tam: int, cor := CREME, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_multiline_string(_fonte, Vector2(x, y), s, al, larg, tam, -1, cor)

func _botao(r: Rect2, s: String, cor := OURO) -> void:
	var em := r.has_point(get_local_mouse_position())
	draw_rect(r, cor if em else cor.darkened(0.12))
	_txt(s, r.position.x, r.position.y + r.size.y * 0.5 + 15, 44, FUNDO, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _draw() -> void:
	match tela:
		ENTRADA: _entrada()
		INICIO: _inicio()
		CARTA: _carta()
		LOJA: _loja()
		VITORIA: _vitoria()
		FIM: _fim()

func _bt_praia() -> Rect2:
	return Rect2(660, 776, 600, 76)

func _bt_comeco() -> Rect2:
	return Rect2(560, 640, 800, 110)

func _entrada() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(FUNDO, 0.8))
	_txt(tr("ENTRADA_CLIQUE"), 0, 560, 76, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	_txt(tr("ENTRADA_SOM"), 0, 630, 40, CINZA, 1920, HORIZONTAL_ALIGNMENT_CENTER)

func _inicio() -> void:
	_faixa(560, 520)
	_txt(tr("TITULO"), 0, 380, 190, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	if tem_salvo:
		_txt(tr("MENU_CONTINUAR"), 0, 720, 76, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
		_txt(tr("MENU_APAGAR_CONFIRMA") if _confirma > 0.0 else tr("MENU_APAGAR"), 710, 1034, 30, OURO if _confirma > 0.0 else CINZA, 500, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_botao(_bt_comeco(), tr("MENU_COMECAR"))
		_botao(_bt_praia(), tr("MENU_PRAIA"), CREME.darkened(0.3))
	_txt(tr("MENU_COMO_JOGAR"), 0, 916, 36, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	_txt(tr("MENU_TECLAS"), 0, 968, 30, CINZA, 1920, HORIZONTAL_ALIGNMENT_CENTER)

func _faixa(y: float, h: float) -> void:
	draw_rect(Rect2(0, y, 1920, h), Color(FUNDO, 0.86))

func _carta() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(FUNDO, 0.93))
	var q := prog.atual()
	if q.regra != "":
		_txt("%s, %s" % [q.nome, q.ano], 460, 230, 72, OURO)
		_paragrafo(tr("CARTA_ANTERIOR") % q.antes, 460, 310, 1000, 34, CINZA)
		_paragrafo(q.regra, 460, 510, 1000, 46)
		_txt(tr("CARTA_VER_UPGRADES"), 0, 950, 44, OURO, 1920, HORIZONTAL_ALIGNMENT_CENTER)
		return
	_txt(prog.abertura.titulo, 460, 200, 40, OURO)
	_paragrafo(prog.abertura.texto, 460, 270, 1000, 42)
	_paragrafo(prog.abertura.ps, 460, 610, 1000, 34)
	_paragrafo(tr("CARTA_REGRA"), 460, 780, 1000, 36, CINZA)
	_txt(tr("CARTA_COMECAR"), 0, 950, 44, OURO, 1920, HORIZONTAL_ALIGNMENT_CENTER)

func _loja() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Bancada.BREU)
	var q := prog.atual()
	var f := prog.ficha()
	# em cima: as três moedas
	draw_rect(Rect2(34, 26, 32, 32), OURO)
	_txt(tr("MOEDA_PIXELS") % Progresso.numero(_pixels), 82, 62, 54, OURO)
	draw_rect(Rect2(474, 26, 32, 32), Color("9a78ec"))
	_txt(tr("MOEDA_ANIL") % prog.anil, 522, 62, 54, Bancada.ANIL)
	if prog.quadro_num() > 1:
		var cor := Color(prog.tintas[prog.quadro_num() - 2].cor)
		draw_circle(Vector2(846, 42), 17, cor)
		_txt((tr("MOEDA_TINTA_1") if prog.tinta == 1 else tr("MOEDA_TINTA_N")) % prog.tinta, 880, 62, 54, cor.lightened(0.15))
	# direita, no alto: o quadro como está agora
	draw_rect(Rect2(FICHA, 0, 620, 1080), Bancada.MESA)
	draw_rect(Rect2(FICHA, 0, 6, 1080), Bancada.BREU)
	_txt("%s, %s" % [q.nome, q.ano], XF, 56, 48)
	if q.tela[1] > 1:
		_txt(tr("BANCADA_TELA") % [q.tela[0], q.tela[1]], XF, 54, 30, Bancada.AREIA, LF, HORIZONTAL_ALIGNMENT_RIGHT)
	var r := Rect2(XF, 74, LF, 310.5)
	draw_rect(r.grow(6), Color("8a5a35"))
	draw_texture_rect(parede.retrato, r, false)
	# barra: o que já estava limpo e, em dourado, o que esta run limpou
	var novo: float = lerpf(fracao_antes, f.limpo, smoothstep(0.2, 1.0, idade))
	draw_rect(Rect2(XF, 400, LF, 14), Bancada.BREU)
	draw_rect(Rect2(XF, 400, LF * novo, 14), OURO)
	draw_rect(Rect2(XF, 400, LF * fracao_antes, 14), CREME.darkened(0.25))
	var dif := floori(f.limpo * 100.0) - floori(fracao_antes * 100.0)
	_txt(tr("BANCADA_LIMPO") % floori(f.limpo * 100.0) + ("  (+%d)" % dif if dif > 0 else ""), XF, 446, 30)
	_txt(tr("BANCADA_RUN") % [f.runs, f.onda] if f.runs > 0 else "", XF, 446, 30, Bancada.AREIA, LF, HORIZONTAL_ALIGNMENT_RIGHT)
	_txt(resumo if not f.no else tr("BANCADA_NO"), XF, 482, 28, OURO if not f.no else Bancada.ANIL, LF)
	for i in q.pistas.size():
		var achou: bool = i in f.pistas
		draw_rect(Rect2(XF, 502 + i * 30, 18, 18), AGUA if achou else Bancada.BREU)
		_txt(q.pistas[i].nome if achou else tr("BANCADA_PISTA"), XF + 30, 520 + i * 30, 26, (AGUA if i in pistas_novas else CREME) if achou else Bancada.AREIA)
	_ficha()
	_botao(botao(), tr("BOTAO_CONTINUAR") if f.runs > 0 else (tr("BOTAO_COMECAR_TELA") if q.tela[1] > 1 else tr("BOTAO_COMECAR_QUADRO")))
	_txt(tr("BOTAO_MENU"), XF, 1062, 28, CREME if botao_menu().has_point(get_local_mouse_position()) else Bancada.AREIA, LF, HORIZONTAL_ALIGNMENT_CENTER)

func _bilhete() -> void:
	var r := Rect2(70, 884, 1160, 164)
	_papel.draw_rect(Rect2(r.position + Vector2(8, 10), r.size), Color(Bancada.BREU, 0.6))
	_papel.draw_rect(r, Color("f3e6cb"))
	_papel.draw_string(_fonte, Vector2(100, 926), tr("BILHETE_TITULO"), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("9c4323"))
	_papel.draw_multiline_string(_fonte, Vector2(100, 966), carta, HORIZONTAL_ALIGNMENT_LEFT, 1100, 34, -1, Color("3a2430"))

## O que o pote sob o cursor faz, quanto custa e o que falta para ele abrir.
func _ficha() -> void:
	var u := prog.u(bancada.sel)
	var s := prog.estado(u)
	var n: int = prog.niveis[u.id]
	draw_rect(Rect2(XF, 602, LF, 4), Bancada.TABUA)
	var pai: String = prog.u(u.pai).nome if u.pai != "" else ""
	if s == "sombra":
		_txt(tr("POTE_SOMBRA"), XF, 654, 44, Bancada.AREIA)
		_txt(tr("POTE_DESCOBRIR") % pai, XF, 696, 30)
		return
	var cor := OURO
	var ramo: String = tr("POTE_RAMO") % u.ramo
	if u.moeda == "anil":
		cor = Bancada.ANIL
	elif u.moeda == "tinta":
		cor = Color(prog.cor_tinta(u).cor).lightened(0.15)
		ramo = tr("POTE_TINTA_DE") % [prog.cor_tinta(u).nome, prog.cor_tinta(u).quadro]
	_txt(u.nome, XF, 654, 48, cor)
	_txt(ramo, XF, 686, 26, Bancada.AREIA)
	_paragrafo(u.texto, XF, 722, LF, 30)
	for i in int(u.max):
		draw_rect(Rect2(XF + i * 20, 772 + 0, 15, 15), cor if i < n else Bancada.BREU)
	_txt(prog.descreve(u.id, maxi(1, n)) if u.max == 1 or prog.no_teto(u) else "%s > %s" % [prog.descreve(u.id, n), prog.descreve(u.id, n + 1)], XF, 822, 32, CREME)
	var b := _bt_comprar()
	if prog.pode(u):
		_botao(b, tr("POTE_COMPRAR") % _preco(u), cor)
		return
	draw_rect(b, Bancada.TABUA)
	var t := ""
	if prog.no_teto(u):
		t = tr("POTE_CHEIO")
	elif not prog.visivel(u):
		t = tr("POTE_DEPOIS") % prog.cor_tinta(u).quadro
	elif prog.niveis.get(u.pai, 1) == 0:
		t = tr("POTE_ANTES") % pai
	elif not prog.aberto(u):
		t = tr("POTE_ENCHA") % pai
	else:
		var falta := prog.custo(u) - prog.saldo(u)
		t = (tr("POTE_FALTAM") if falta > 1.0 else tr("POTE_FALTA")) % _valor(u, ceilf(falta))
	_txt(t, b.position.x, b.position.y + 47, 36, Bancada.AREIA, b.size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _preco(u: Dictionary) -> String:
	return _valor(u, prog.custo(u))

## Quantia com o nome da moeda do pote.
func _valor(u: Dictionary, v: float) -> String:
	match u.moeda:
		"tinta": return (tr("MOEDA_TINTA_1") if v == 1.0 else tr("MOEDA_TINTA_N")) % int(v)
		"anil": return tr("MOEDA_ANIL") % Progresso.numero(v)
	return tr("MOEDA_PIXELS") % Progresso.numero(v)

func _vitoria() -> void:
	if idade < 0.0:
		return
	var a := minf(1.0, idade * 2.0)
	draw_rect(Rect2(0, 806, 1920, 274), Color(FUNDO, 0.93 * a))
	var q: Dictionary = prog.quadros[prog.quadro - 1]
	var f: Dictionary = prog.fichas[prog.quadro - 1]
	var meio_quadro: bool = q.carta == ""
	_txt(tr("VITORIA_TELA") % [q.nome, q.ano, q.tela[0], f.runs] if meio_quadro else tr("VITORIA_QUADRO") % [q.nome, q.ano, f.runs], 110, 872, 34, Color(OURO, a))
	_paragrafo(tr("VITORIA_CONTINUA") if meio_quadro else "“%s”" % q.carta, 110, 924, 1160, 44 if meio_quadro else 34, Color(CREME, a))
	if not meio_quadro:
		var tinta: Dictionary = prog.tintas[int(q.quadro) - 1]
		draw_circle(Vector2(1346, 862), 15, Color(tinta.cor))
		_txt(tr("VITORIA_TINTA") % tinta.nome, 1376, 874, 38, Color(tinta.cor).lightened(0.15))
	if idade > 0.6:
		_botao(botao(), tr("BOTAO_VER_QUADRO") if prog.acabou() else (tr("BOTAO_PROXIMA_TELA") if meio_quadro else tr("BOTAO_PROXIMO_QUADRO")))

func _fim() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), FUNDO)
	_txt(tr("FIM_TITULO"), 0, 120, 76, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	var n: int = prog.quadros[-1].tela[1]
	var larg := 1680.0 / n
	var alt := larg * 9.0 / 16.0
	draw_rect(Rect2(108, 418 - alt / 2.0, 1704, alt + 24), OURO.darkened(0.35))
	for i in n:
		var f: Dictionary = prog.fichas[prog.fichas.size() - n + i]
		var r := Rect2(120 + i * larg, 430 - alt / 2.0, larg, alt)
		draw_texture_rect(_telas[_telas.size() - n + i], r, false)
		_txt(tr("FIM_TELA") % [i + 1, f.runs, roundi(f.segundos / 60.0), f.onda], r.position.x, 732, 32 if n < 3 else 24, CINZA)
	_txt(tr("FIM_CONVITE"), 0, 870, 48, OURO, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	_txt(tr("FIM_DE_NOVO"), 710, 1034, 34, CINZA, 500, HORIZONTAL_ALIGNMENT_CENTER)
