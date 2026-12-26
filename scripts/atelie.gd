class_name Atelie
extends Control
## O que aparece fora da run. Desenha a bancada com a ficha do pote e troca as outras telas, que ficam em scripts/telas/.
## A árvore em si está em bancada.gd.

signal comprou(u: Dictionary)
signal seguir
signal zerar
signal menu
signal opcao_mudou
signal da_demo
signal escolheu(i: int)         ## a tela que o jogador quer jogar

enum { NADA, ENTRADA, INICIO, CARTA, LOJA, VITORIA, FIM, FINAL, CADERNO, ESCOLHA }

const CREME := Color("fff1d6")
const OURO := Color("ffd05c")
const AGUA := Color("4fcdbf")
const CINZA := Color(0.62, 0.62, 0.68)
const FUNDO := Color(0.035, 0.035, 0.043)
const FICHA := 1300.0          ## onde termina a bancada e começa a ficha do pote
const XF := FICHA + 34.0       ## margem do texto da ficha
const LF := 552.0              ## largura da ficha
const ALTO_TEXTO := 112.0       ## altura para a explicação do pote, com o texto grande
const CRESCE_BILHETE := 48.0   ## quanto o bilhete sobe com o texto grande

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
var musica: Musica
var sem_telas := false         ## partidas simuladas: só o estado muda, nada é desenhado
var menu_inicial := Menu.new()
var boas_vindas := BoasVindas.new()
var abertura := Abertura.new()
var chegada := Chegada.new()
var carta_quadro := CartaQuadro.new()
var fim := Fim.new()
var final := Final.new()
var creditos := Creditos.new()
var licencas := Licencas.new()
var parede_casa := ParedeCasa.new()
var caderno := Caderno.new()
var escolha := Escolha.new()
var _da_bancada := false       ## o caderno ou a escolha foi aberto pela bancada, e não pelo menu
var _aberta: Tela              ## a tela de scripts/telas/ que está na frente
var _cortina := ColorRect.new()
var _fundo: Texture2D = load("res://arte/bancada.png")
var _folha: Texture2D = load("res://arte/bilhete.png")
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
	for t: Tela in [menu_inicial, boas_vindas, abertura, chegada, carta_quadro, fim, final, creditos, licencas, parede_casa, caderno, escolha]:
		t.prog = prog
		t.musica = musica
		add_child(t)
	_cortina.size = size
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cortina.color = Color(FUNDO, 0.0)
	add_child(_cortina)
	for t: Tela in [menu_inicial, chegada, carta_quadro, fim]:
		t.seguir.connect(func() -> void: seguir.emit())
	boas_vindas.seguir.connect(func() -> void: _mostrar(abertura))
	boas_vindas.opcao_mudou.connect(func() -> void: opcao_mudou.emit())
	abertura.seguir.connect(func() -> void: _mostrar(chegada))
	final.seguir.connect(func() -> void: _mostrar(creditos))
	creditos.seguir.connect(func() -> void: menu.emit())
	parede_casa.seguir.connect(func() -> void: menu.emit())
	parede_casa.achou.connect(func() -> void: prog.salvar())
	caderno.seguir.connect(_voltar_a_bancada)
	escolha.seguir.connect(_voltar_a_bancada)
	escolha.escolheu.connect(func(i: int) -> void:
		_da_bancada = false
		escolheu.emit(i))
	menu_inicial.escolher.connect(func() -> void: abrir(ESCOLHA))
	menu_inicial.caderno.connect(func() -> void: abrir(CADERNO))
	menu_inicial.parede.connect(func() -> void: _mostrar(parede_casa))
	menu_inicial.final.connect(func() -> void: abrir(FINAL))
	menu_inicial.creditos.connect(func() -> void: _mostrar(creditos))
	menu_inicial.licencas.connect(func() -> void: _mostrar(licencas))
	licencas.seguir.connect(func() -> void:
		_mostrar(menu_inicial)
		menu_inicial.abrir_opcoes())
	menu_inicial.zerar.connect(func() -> void: zerar.emit())
	menu_inicial.da_demo.connect(func() -> void: da_demo.emit())
	menu_inicial.opcao_mudou.connect(func() -> void: opcao_mudou.emit())

func _mostrar(t: Tela) -> void:
	if _aberta:
		_aberta.fechar()
	_aberta = null if sem_telas else t
	if _aberta:
		_aberta.abrir()

func aberta() -> Tela:
	return _aberta

func _primeira() -> Tela:
	return abertura if Opcoes.apresentadas else boas_vindas

func abrir(t: int) -> void:
	tela = t
	idade = 0.0
	menu_inicial.tem_salvo = tem_salvo
	_mostrar({ INICIO: menu_inicial, CARTA: _primeira() if prog.quadro == 0 else chegada, VITORIA: carta_quadro, FIM: fim, FINAL: final, CADERNO: caderno, ESCOLHA: escolha }.get(t))
	if t in [INICIO, CARTA, LOJA, FIM, FINAL] and not (t == FINAL and final.continua):
		_cortina.color.a = 1.0
	_pixels = prog.pixels
	bancada.visible = t == LOJA
	_papel.visible = t == LOJA and (carta != "" or prog.sem_rodada())
	_papel.queue_redraw()
	if t == LOJA:
		bancada.margem_baixo = 0.0
		if _papel.visible:
			bancada.margem_baixo = 216.0 + (CRESCE_BILHETE if Opcoes.texto_grande and not prog.sem_rodada() else 0.0)
		_escolher()
		bancada.abrir()
	queue_redraw()

## O caderno e a escolha ficam por cima da bancada, que volta como estava, com o mesmo pote na ficha e a mesma vista da árvore.
func _abrir_por_cima(t: Tela) -> void:
	musica.confirmar()
	tela = CADERNO if t == caderno else ESCOLHA
	_da_bancada = true
	bancada.visible = false
	_papel.visible = false
	_mostrar(t)

func _voltar_a_bancada() -> void:
	if not _da_bancada:
		menu.emit()
		return
	_da_bancada = false
	tela = LOJA
	bancada.visible = true
	_papel.visible = bancada.margem_baixo > 0.0
	_mostrar(null)

func _process(dt: float) -> void:
	idade += dt
	_cortina.color.a = maxf(0.0, _cortina.color.a - dt * 3.0)
	_pixels = lerpf(_pixels, prog.pixels, minf(1.0, dt * 9.0))
	if tela != NADA:
		queue_redraw()

# ---------- áreas clicáveis ----------

func botao() -> Rect2:
	return Rect2(XF, 938, LF, 84)

func botao_menu() -> Rect2:
	return Rect2(XF + LF * 0.5, 1032, LF * 0.5, 40)

func botao_caderno() -> Rect2:
	return Rect2(XF, 1032, LF * 0.5, 40)

## O retrato do quadro na bancada: clicar nele abre a escolha.
func botao_escolher() -> Rect2:
	return Rect2(XF, 74, LF, 310.5)

## No primeiro quadro não há outro para escolher, e a última bancada da demo é só despedida.
func _da_para_escolher() -> bool:
	return prog.quadro > 0 and not prog.sem_rodada()

func clicar(p: Vector2) -> void:
	if _aberta:
		_aberta.clicar(p)
	elif tela == ENTRADA:
		seguir.emit()
	elif tela != LOJA:
		return
	elif botao_menu().has_point(p):
		menu.emit()
	elif botao_caderno().has_point(p):
		_abrir_por_cima(caderno)
	elif _da_para_escolher() and botao_escolher().has_point(p):
		_abrir_por_cima(escolha)
	elif p.x < FICHA and p.y > bancada.position.y:
		bancada.apertar(p - bancada.position)
	elif _bt_comprar().has_point(p):
		bancada.tentar(bancada.sel)
	elif botao().has_point(p) and idade > 0.35:
		seguir.emit()

func apontar(p: Vector2, apertado: bool) -> void:
	if _aberta:
		_aberta.mover(p, apertado)

## Teclado e controle. Devolve true se a tela na frente usou a tecla.
func tecla(ev: InputEvent) -> bool:
	if _aberta and _aberta.tecla(ev):
		return true
	if tela == LOJA:
		return _tecla_bancada(ev)
	if not ev.is_action_pressed("ui_accept"):
		return false
	if _aberta:
		if not _aberta.adiantar():
			_aberta.seguir.emit()
		return true
	if tela == ENTRADA and idade > 0.6:
		seguir.emit()
		return true
	return false

## Setas e direcional andam pelos potes. No controle, A compra, Y começa a run e Start abre as opções. No teclado, espaço sempre começa;
## Enter também, até o jogador andar pela árvore com as setas: daí em diante, compra.
func _tecla_bancada(ev: InputEvent) -> bool:
	for d: Array in [["ui_left", Vector2.LEFT], ["ui_right", Vector2.RIGHT], ["ui_up", Vector2.UP], ["ui_down", Vector2.DOWN]]:
		if ev.is_action_pressed(d[0], true):
			bancada.andar(d[1])
			return true
	var botao_c: int = ev.button_index if ev is InputEventJoypadButton and ev.pressed else -1
	if botao_c == JOY_BUTTON_LEFT_SHOULDER or botao_c == JOY_BUTTON_RIGHT_SHOULDER:
		bancada.aproximar(1.25 if botao_c == JOY_BUTTON_RIGHT_SHOULDER else 0.8)
		return true
	if ev.is_action_released("ui_accept"):
		bancada.soltar()
		return true
	var compra: bool = ev is InputEventJoypadButton or (not bancada.pelo_mouse and not (ev is InputEventKey and ev.keycode == KEY_SPACE))
	if botao_c == JOY_BUTTON_START:
		menu.emit()
		menu_inicial.abrir_opcoes()
		return true
	if botao_c == JOY_BUTTON_X or (ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_C):
		_abrir_por_cima(caderno)
		return true
	if _da_para_escolher() and ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_E:
		_abrir_por_cima(escolha)
		return true
	if botao_c == JOY_BUTTON_Y or (ev.is_action_pressed("ui_accept") and not compra):
		if idade > 0.6:
			seguir.emit()
		return true
	if ev.is_action_pressed("ui_accept"):
		var p := get_local_mouse_position()
		if bancada.pelo_mouse and Direcional.no_controle and (botao().has_point(p) or botao_menu().has_point(p) or botao_caderno().has_point(p) or (_da_para_escolher() and botao_escolher().has_point(p))):
			clicar(p)                          # o cursor levado pela alavanca está sobre um botão
		elif idade > 0.35:
			bancada.apertar_escolhido()
		return true
	return false

## O texto de um botão com a tecla ou o botão do controle que faz o mesmo, se couber.
func _com_tecla(s: String, no_teclado: String, no_joystick: String, na_sony: String) -> String:
	var nome := no_teclado
	if Direcional.no_controle:
		nome = na_sony if Direcional.da_sony() else no_joystick
	var t := "%s  [%s]" % [s, nome]
	return t if _fonte.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x < LF - 20.0 else s

## Telas em que a alavanca do controle leva o cursor do mouse.
func cursor_livre() -> bool:
	return tela == LOJA or _aberta == parede_casa or _aberta == caderno or _aberta == escolha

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
	if prog.sem_rodada():
		bancada.sel = Demo.dados.pote

# ---------- desenho ----------

func _txt(s: String, x: float, y: float, tam: int, cor := CREME, larg := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(_fonte, Vector2(x, y), s, al, larg, Letra.linha(_fonte, s, tam, larg if larg > 0.0 else 1920.0 - x), cor)

## A letra diminui, até um limite, para a frase caber na linha.
func _letra_que_cabe(s: String, tam: int, larg: float) -> int:
	while tam > 20 and _fonte.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > larg:
		tam -= 2
	return tam

func _paragrafo(s: String, x: float, y: float, larg: float, tam: int, cor := CREME, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_multiline_string(_fonte, Vector2(x, y), s, al, larg, tam, -1, cor)

func _botao(r: Rect2, s: String, cor := OURO) -> void:
	var em := r.has_point(get_local_mouse_position())
	draw_rect(Rect2(r.position + Vector2(0, 6), r.size), FUNDO)
	draw_rect(r, cor if em else cor.darkened(0.12))
	draw_rect(Rect2(r.position, Vector2(r.size.x, 4)), cor.lightened(0.45))
	draw_rect(Rect2(r.position + Vector2(0, r.size.y - 6), Vector2(r.size.x, 6)), cor.darkened(0.35))
	draw_string(_fonte, r.position + Vector2(0, r.size.y * 0.5 + 15), s, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, _letra_que_cabe(s, 44, r.size.x - 20.0), FUNDO)      # já é grande: não cresce com o texto grande

func _draw() -> void:
	match tela:
		ENTRADA: _entrada()
		LOJA: _loja()

func _entrada() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(FUNDO, 0.8))
	_txt(tr("ENTRADA_CLIQUE"), 0, 560, 76, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	_txt(tr("ENTRADA_SOM"), 0, 630, 40, CINZA, 1920, HORIZONTAL_ALIGNMENT_CENTER)

## Escreve o saldo de uma moeda e devolve onde a próxima pode começar.
func _quantia(t: String, x: float, cor: Color) -> float:
	_txt(t, x, 62, 54, cor)
	return x + _fonte.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 54).x + 36.0

func _loja() -> void:
	draw_texture_rect(_fundo, Rect2(0, 0, 1920, 1080), false)
	var q := prog.atual()
	var f := prog.ficha()
	# em cima: as três moedas; quantia comprida empurra a seguinte
	var x := 34.0 + (ContadorFps.LARGURA if Opcoes.fps else 0.0)
	draw_rect(Rect2(x, 26, 32, 32), OURO)
	x = maxf(474.0, _quantia(tr("MOEDA_PIXELS") % Progresso.numero(_pixels), x + 48, OURO))
	draw_rect(Rect2(x, 26, 32, 32), Color("9a78ec"))
	x = maxf(829.0, _quantia(tr("MOEDA_ANIL") % prog.anil, x + 48, Bancada.ANIL))
	if prog.quadro_num() > 1:
		var cor := Color(prog.tintas[prog.quadro_num() - 2].cor)
		draw_circle(Vector2(x + 17, 42), 17, cor)
		_quantia((tr("MOEDA_TINTA_1") if prog.tinta == 1 else tr("MOEDA_TINTA_N")) % prog.tinta, x + 51, cor.lightened(0.15))
	# direita, no alto: o quadro como está agora
	var nome: String = tr("NOME_ANO") % [q.nome, q.ano]
	_txt(nome, XF, 56, 48)
	if q.tela[1] > 1:
		var usado := Letra.largura(_fonte, nome, 48)
		_txt(tr("BANCADA_TELA") % [q.tela[0], q.tela[1]], XF + usado, 54, 30, Bancada.AREIA, LF - usado, HORIZONTAL_ALIGNMENT_RIGHT)
	var r := Rect2(XF, 74, LF, 310.5)
	draw_texture_rect(parede.retrato, r, false)
	if _da_para_escolher():
		_faixa_escolher(r)
	# barra: o que já estava limpo e, em dourado, o que esta run limpou
	var novo: float = lerpf(fracao_antes, f.limpo, smoothstep(0.2, 1.0, idade))
	draw_rect(Rect2(XF, 404, LF, 12), Bancada.TABUA)
	draw_rect(Rect2(XF, 404, LF * novo, 12), OURO)
	draw_rect(Rect2(XF, 404, LF * fracao_antes, 12), CREME.darkened(0.25))
	var dif := floori(f.limpo * 100.0) - floori(fracao_antes * 100.0)
	var limpo := tr("BANCADA_LIMPO") % floori(f.limpo * 100.0) + ("  (+%d)" % dif if dif > 0 else "")
	var rodada := tr("BANCADA_RUN") % [f.runs, f.onda] if f.runs > 0 else ""
	var tam := Letra.linha(_fonte, limpo + "  " + rodada, 30, LF)      # as duas dividem a linha
	draw_string(_fonte, Vector2(XF, 446), limpo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, CREME)
	draw_string(_fonte, Vector2(XF, 446), rodada, HORIZONTAL_ALIGNMENT_RIGHT, LF, tam, Bancada.AREIA)
	var crosta: bool = f.no and not prog.acabou() and not prog.revendo()
	var frase := tr("BANCADA_NO") if crosta else resumo
	_txt(frase, XF, 482, _letra_que_cabe(frase, 28, LF), Bancada.ANIL if crosta else OURO, LF)
	var y0 := 520.0 if not Opcoes.texto_grande else 522.0
	var passo := 30.0 if not Opcoes.texto_grande else 35.0
	for i in q.pistas.size():
		var achou: bool = i in f.pistas
		draw_rect(Rect2(XF, y0 + i * passo - 18, 18, 18), AGUA if achou else Bancada.TABUA)
		_txt(q.pistas[i].nome if achou else tr("BANCADA_PISTA"), XF + 30, y0 + i * passo, 26, (AGUA if i in pistas_novas else CREME) if achou else Bancada.AREIA, LF - 30.0)
	_ficha()
	var comeca := tr("BOTAO_DE_NOVO") if prog.revendo() else tr("BOTAO_CONTINUAR") if f.runs > 0 else (tr("BOTAO_COMECAR_TELA") if q.tela[1] > 1 else tr("BOTAO_COMECAR_QUADRO"))
	if prog.sem_rodada():
		comeca = tr("FIM_PAGINA") if Demo.tem_pagina() else tr("BOTAO_MENU")
	_botao(botao(), _com_tecla(comeca, tr("TECLA_ESPACO"), "Y", tr("BOTAO_TRIANGULO")))
	_atalho(botao_caderno(), _com_tecla(tr("BOTAO_CADERNO"), "C", "X", tr("BOTAO_QUADRADO")))
	if not prog.sem_rodada() or Demo.tem_pagina():      # senão, o botão grande já é o do menu
		_atalho(botao_menu(), _com_tecla(tr("BOTAO_MENU"), "Esc", "B", tr("BOTAO_CIRCULO")))

func _faixa_escolher(r: Rect2) -> void:
	var em := r.has_point(get_local_mouse_position())
	var faixa := Rect2(r.position.x, r.end.y - 44.0, r.size.x, 44)
	draw_rect(faixa, Color(Bancada.BREU, 0.86))
	if em:
		draw_rect(r, OURO, false, 4.0)
	var s := tr("BOTAO_ESCOLHER") + ("" if Direcional.no_controle else "  [E]")
	_txt(s, faixa.position.x, faixa.position.y + 32, 32, OURO if em else CREME, faixa.size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _atalho(r: Rect2, s: String) -> void:
	_txt(s, r.position.x, r.position.y + 30, _letra_que_cabe(s, 28, r.size.x - 8.0), CREME if r.has_point(get_local_mouse_position()) else Bancada.AREIA, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _bilhete() -> void:
	if prog.sem_rodada():
		_convite()
		return
	var sobe := CRESCE_BILHETE if Opcoes.texto_grande else 0.0
	var f := _folha.get_size()
	if sobe > 0.0:                         # a folha estica pelo meio: a borda de cima sobe e uma faixa lisa se repete
		var corte := 20.0
		_papel.draw_texture_rect_region(_folha, Rect2(68, 884 - sobe, f.x * 4.0, corte * 4.0), Rect2(0, 0, f.x, corte))
		var de := corte - sobe / 4.0
		_papel.draw_texture_rect_region(_folha, Rect2(68, 884 + de * 4.0, f.x * 4.0, (f.y - de) * 4.0), Rect2(0, de, f.x, f.y - de))
	else:
		_papel.draw_texture_rect(_folha, Rect2(Vector2(68, 884), f * 4.0), false)
	_papel.draw_string(_fonte, Vector2(100, 926 - sobe), tr("BILHETE_TITULO"), HORIZONTAL_ALIGNMENT_LEFT, -1, Letra.alvo(28), Color("9c4323"))
	_papel.draw_multiline_string(_fonte, Vector2(100, 966 - sobe * 0.8), carta, HORIZONTAL_ALIGNMENT_LEFT, 1100, Letra.bloco(_fonte, carta, 34, Vector2(1100, 112 + sobe * 0.8)), -1, Color("3a2430"))

## No fim da demo, o lugar do bilhete diz onde a história e o pote que acabou de acender continuam.
func _convite() -> void:
	_papel.draw_rect(Rect2(0, 884, FICHA, 150), Color(FUNDO, 0.6))
	_papel.draw_string(_fonte, Vector2(0, 978), tr("FIM_CONVITE"), HORIZONTAL_ALIGNMENT_CENTER, FICHA, 60, OURO)

## O que o pote sob o cursor faz, quanto custa e o que falta para ele abrir.
func _ficha() -> void:
	var u := prog.u(bancada.sel)
	var s := prog.estado(u)
	var n: int = prog.niveis[u.id]
	var pai: String = prog.u(u.pai).nome if u.pai != "" else ""
	if s == "sombra":
		_txt(tr("POTE_SOMBRA"), XF, 654, 44, Bancada.AREIA)
		_txt(tr("POTE_DESCOBRIR") % pai, XF, 696, 30, CREME, LF)
		return
	var cor := OURO
	if u.moeda == "anil":
		cor = Bancada.ANIL
	elif u.moeda == "tinta":
		cor = Color(prog.cor_tinta(u).cor).lightened(0.15)
	var medida := prog.descreve(u.id, maxi(1, n)) if u.max == 1 or prog.no_teto(u) else prog.descreve(u.id, n, true)
	_o_que_faz(u, n, medida)
	_compra(u, pai, cor)

## Só o nome, o que o pote faz e quanto faz, na cor do tipo dele.
## Com o texto grande, a explicação ganha o lugar dos quadradinhos e os níveis viram número.
func _o_que_faz(u: Dictionary, n: int, medida: String) -> void:
	var tipo := Color(u.cor).lightened(0.35)
	if Opcoes.texto_grande:
		var niveis := "%d/%d" % [n, u.max]
		_txt(u.nome, XF, 654, _letra_que_cabe(u.nome, 48, LF - Letra.largura(_fonte, niveis, 34) - 20.0), tipo)
		draw_string(_fonte, Vector2(XF, 654), niveis, HORIZONTAL_ALIGNMENT_RIGHT, LF, 34, Bancada.AREIA)
		var tam := Letra.bloco(_fonte, u.texto, 28, Vector2(LF, ALTO_TEXTO))
		_paragrafo(u.texto, XF, 672 + _fonte.get_ascent(tam), LF, tam)
		_txt(medida, XF, 818, 36, CREME, LF)
		return
	_txt(u.nome, XF, 654, 48, tipo, LF)
	var alto := Idioma.atual == "zh"      # a linha chinesa é mais alta
	_paragrafo(u.texto, XF, 694 if alto else 698, LF, 28 if alto else 30, Bancada.PAPEL)
	_txt(medida, XF, 790 if alto else 786, 32 if alto else 36, CREME, LF)
	for i in int(u.max):
		draw_rect(Rect2(XF + i * 20, 806, 15, 15), tipo if i < n else Bancada.TABUA)

## O botão de comprar, ou o motivo de ele não estar ali.
func _compra(u: Dictionary, pai: String, cor: Color) -> void:
	var b := _bt_comprar()
	if prog.pode(u):
		var compra := tr("POTE_COMPRAR") % _preco(u)
		_botao(b, compra if bancada.pelo_mouse and not Direcional.no_controle else _com_tecla(compra, "Enter", "A", tr("BOTAO_CRUZ")), cor)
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
