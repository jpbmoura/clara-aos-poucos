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
	_txt("Clique para entrar", 0, 560, 76, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	_txt("Use som ou fone.", 0, 630, 40, CINZA, 1920, HORIZONTAL_ALIGNMENT_CENTER)

func _inicio() -> void:
	_faixa(560, 520)
	if tem_salvo:
		_txt("Clique para continuar", 0, 720, 76, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
		_txt("Clique de novo para apagar tudo" if _confirma > 0.0 else "Apagar o progresso", 710, 1034, 30, OURO if _confirma > 0.0 else CINZA, 500, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_botao(_bt_comeco(), "Começar do primeiro quadro")
		_botao(_bt_praia(), "Começar em A Praia", CREME.darkened(0.3))
	_txt("Só mova o mouse. O quadrado golpeia sozinho, na batida. Fuja com o centro dele.", 0, 916, 36, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	_txt("S modo suave    M som    F tela cheia    R encerra a run    G um ou dois golpes por batida", 0, 968, 30, CINZA, 1920, HORIZONTAL_ALIGNMENT_CENTER)

func _faixa(y: float, h: float) -> void:
	draw_rect(Rect2(0, y, 1920, h), Color(FUNDO, 0.86))

func _carta() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(FUNDO, 0.93))
	var q := prog.atual()
	if q.regra != "":
		_txt("%s, %s" % [q.nome, q.ano], 460, 230, 72, OURO)
		_paragrafo("Helena, sobre o quadro anterior: %s" % q.antes, 460, 310, 1000, 34, CINZA)
		_paragrafo(q.regra, 460, 510, 1000, 46)
		_txt("Clique para ver os upgrades novos", 0, 950, 44, OURO, 1920, HORIZONTAL_ALIGNMENT_CENTER)
		return
	_txt(prog.abertura.titulo, 460, 200, 40, OURO)
	_paragrafo(prog.abertura.texto, 460, 270, 1000, 42)
	_paragrafo(prog.abertura.ps, 460, 610, 1000, 34)
	_paragrafo("As manchas atacam em ondas. Estoure cada uma com o quadrado, sem deixar que encoste no centro dele. Cada estouro limpa o quadro à volta, e o que você limpa fica limpo.", 460, 780, 1000, 36, CINZA)
	_txt("Clique para começar", 0, 950, 44, OURO, 1920, HORIZONTAL_ALIGNMENT_CENTER)

func _loja() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Bancada.BREU)
	var q := prog.atual()
	var f := prog.ficha()
	# em cima: as três moedas
	draw_rect(Rect2(34, 26, 32, 32), OURO)
	_txt("%s pixels" % Progresso.numero(_pixels), 82, 62, 54, OURO)
	draw_rect(Rect2(474, 26, 32, 32), Color("9a78ec"))
	_txt("%d de anil" % prog.anil, 522, 62, 54, Bancada.ANIL)
	if prog.quadro_num() > 1:
		var cor := Color(prog.tintas[prog.quadro_num() - 2].cor)
		draw_circle(Vector2(846, 42), 17, cor)
		_txt("%d %s" % [prog.tinta, "tinta" if prog.tinta == 1 else "tintas"], 880, 62, 54, cor.lightened(0.15))
	# direita, no alto: o quadro como está agora
	draw_rect(Rect2(FICHA, 0, 620, 1080), Bancada.MESA)
	draw_rect(Rect2(FICHA, 0, 6, 1080), Bancada.BREU)
	_txt("%s, %s" % [q.nome, q.ano], XF, 56, 48)
	if q.tela[1] > 1:
		_txt("tela %d de %d" % [q.tela[0], q.tela[1]], XF, 54, 30, Bancada.AREIA, LF, HORIZONTAL_ALIGNMENT_RIGHT)
	var r := Rect2(XF, 74, LF, 310.5)
	draw_rect(r.grow(6), Color("8a5a35"))
	draw_texture_rect(parede.retrato, r, false)
	# barra: o que já estava limpo e, em dourado, o que esta run limpou
	var novo: float = lerpf(fracao_antes, f.limpo, smoothstep(0.2, 1.0, idade))
	draw_rect(Rect2(XF, 400, LF, 14), Bancada.BREU)
	draw_rect(Rect2(XF, 400, LF * novo, 14), OURO)
	draw_rect(Rect2(XF, 400, LF * fracao_antes, 14), CREME.darkened(0.25))
	var dif := floori(f.limpo * 100.0) - floori(fracao_antes * 100.0)
	_txt("%d%% limpo%s" % [floori(f.limpo * 100.0), "  (+%d)" % dif if dif > 0 else ""], XF, 446, 30)
	_txt("Run %d, melhor onda %d" % [f.runs, f.onda] if f.runs > 0 else "", XF, 446, 30, Bancada.AREIA, LF, HORIZONTAL_ALIGNMENT_RIGHT)
	_txt(resumo if not f.no else "O nó está acordado. Vença-o para terminar.", XF, 482, 28, OURO if not f.no else Bancada.ANIL, LF)
	for i in q.pistas.size():
		var achou: bool = i in f.pistas
		draw_rect(Rect2(XF, 502 + i * 30, 18, 18), AGUA if achou else Bancada.BREU)
		_txt(q.pistas[i].nome if achou else "Pista escondida", XF + 30, 520 + i * 30, 26, (AGUA if i in pistas_novas else CREME) if achou else Bancada.AREIA)
	_ficha()
	_botao(botao(), "Continuar  [espaço]" if f.runs > 0 else ("Começar esta tela  [espaço]" if q.tela[1] > 1 else "Começar este quadro  [espaço]"))
	_txt("Voltar ao menu  [Esc]", XF, 1062, 28, CREME if botao_menu().has_point(get_local_mouse_position()) else Bancada.AREIA, LF, HORIZONTAL_ALIGNMENT_CENTER)

func _bilhete() -> void:
	var r := Rect2(70, 884, 1160, 164)
	_papel.draw_rect(Rect2(r.position + Vector2(8, 10), r.size), Color(Bancada.BREU, 0.6))
	_papel.draw_rect(r, Color("f3e6cb"))
	_papel.draw_string(_fonte, Vector2(100, 926), "Bilhete de Helena", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("9c4323"))
	_papel.draw_multiline_string(_fonte, Vector2(100, 966), carta, HORIZONTAL_ALIGNMENT_LEFT, 1100, 34, -1, Color("3a2430"))

## O que o pote sob o cursor faz, quanto custa e o que falta para ele abrir.
func _ficha() -> void:
	var u := prog.u(bancada.sel)
	var s := prog.estado(u)
	var n: int = prog.niveis[u.id]
	draw_rect(Rect2(XF, 602, LF, 4), Bancada.TABUA)
	var pai: String = prog.u(u.pai).nome if u.pai != "" else ""
	if s == "sombra":
		_txt("Ainda não dá para ver", XF, 654, 44, Bancada.AREIA)
		_txt("Compre %s para descobrir." % pai, XF, 696, 30)
		return
	var cor := OURO
	var ramo: String = "Ramo %s" % u.ramo
	if u.moeda == "anil":
		cor = Bancada.ANIL
	elif u.moeda == "tinta":
		cor = Color(prog.cor_tinta(u).cor).lightened(0.15)
		ramo = "%s, a tinta de %s" % [prog.cor_tinta(u).nome, prog.cor_tinta(u).quadro]
	_txt(u.nome, XF, 654, 48, cor)
	_txt(ramo, XF, 686, 26, Bancada.AREIA)
	_paragrafo(u.texto, XF, 722, LF, 30)
	for i in int(u.max):
		draw_rect(Rect2(XF + i * 20, 772 + 0, 15, 15), cor if i < n else Bancada.BREU)
	_txt(prog.descreve(u.id, maxi(1, n)) if u.max == 1 or prog.no_teto(u) else "%s > %s" % [prog.descreve(u.id, n), prog.descreve(u.id, n + 1)], XF, 822, 32, CREME)
	var b := _bt_comprar()
	if prog.pode(u):
		_botao(b, "Comprar por %s" % _preco(u), cor)
		return
	draw_rect(b, Bancada.TABUA)
	var t := ""
	if prog.no_teto(u):
		t = "Cheio"
	elif not prog.visivel(u):
		t = "Chega depois de %s" % prog.cor_tinta(u).quadro
	elif prog.niveis.get(u.pai, 1) == 0:
		t = "Compre %s primeiro" % pai
	elif not prog.aberto(u):
		t = "Encha %s primeiro" % pai
	else:
		var falta := prog.custo(u) - prog.saldo(u)
		t = "Falta%s %s %s" % ["m" if falta > 1.0 else "", Progresso.numero(ceilf(falta)), { "pixels": "pixels", "anil": "de anil", "tinta": "tinta" }[u.moeda]]
	_txt(t, b.position.x, b.position.y + 47, 36, Bancada.AREIA, b.size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _preco(u: Dictionary) -> String:
	return "1 tinta" if u.moeda == "tinta" else "%s %s" % [Progresso.numero(prog.custo(u)), "de anil" if u.moeda == "anil" else "pixels"]

func _vitoria() -> void:
	if idade < 0.0:
		return
	var a := minf(1.0, idade * 2.0)
	draw_rect(Rect2(0, 806, 1920, 274), Color(FUNDO, 0.93 * a))
	var q: Dictionary = prog.quadros[prog.quadro - 1]
	var f: Dictionary = prog.fichas[prog.quadro - 1]
	var meio_quadro: bool = q.carta == ""
	_txt("%s, %s. %s na run %d." % [q.nome, q.ano, "Tela %d pronta" % q.tela[0] if meio_quadro else "Restaurado", f.runs], 110, 872, 34, Color(OURO, a))
	_paragrafo("A cena continua à direita." if meio_quadro else "“%s”" % q.carta, 110, 924, 1160, 44 if meio_quadro else 34, Color(CREME, a))
	if not meio_quadro:
		var tinta: Dictionary = prog.tintas[int(q.quadro) - 1]
		draw_circle(Vector2(1346, 862), 15, Color(tinta.cor))
		_txt("Você ganhou %s" % tinta.nome, 1376, 874, 38, Color(tinta.cor).lightened(0.15))
	if idade > 0.6:
		_botao(botao(), "Ver o quadro inteiro" if prog.acabou() else ("Próxima tela" if meio_quadro else "Próximo quadro"))

func _fim() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), FUNDO)
	_txt("A Praia, 1921", 0, 120, 76, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	draw_rect(Rect2(108, 178, 1704, 504), OURO.darkened(0.35))
	for i in 2:
		var f: Dictionary = prog.fichas[2 + i]
		var r := Rect2(120 + i * 840, 190, 840, 480)
		draw_texture_rect(_telas[2 + i], r, false)
		_txt("Tela %d: %d %s, %d min jogando, melhor onda %d" % [i + 1, f.runs, "run" if f.runs == 1 else "runs", roundi(f.segundos / 60.0), f.onda], r.position.x, 732, 32, CINZA)
	_txt("A árvore continua em O Batizado. Deu vontade de comprar o próximo pote?", 0, 870, 48, OURO, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	_txt("Jogar de novo desde o início", 710, 1034, 34, CINZA, 500, HORIZONTAL_ALIGNMENT_CENTER)
