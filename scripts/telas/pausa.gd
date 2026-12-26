class_name Pausa
extends Tela
## Pausa da run. O jogo congela, a música continua abafada, e a volta conta até o compasso certo.

signal leu                     ## quem joga dispensou o cartão de uma novidade
signal voltou                  ## a contagem acabou
signal encerrar
signal opcao_mudou
signal atalho(qual: Key)

const ATALHOS := [KEY_F, KEY_F11, KEY_G, KEY_M, KEY_S]      ## os que também valem com a run parada

const T_LER := 0.4             ## segundos em que o clique não vale: ele pode ser de antes do cartão

var cartao := Cartao.new()
var parou_em := 0.0            ## batida em que a música estava quando a run parou
var lista := Lista.new()
var _direcional := Direcional.new()
var _pagina := ""
var _titulo := Letreiro.new("", 150)
var _compassos := 0.0          ## batida em que a run volta; 0 enquanto está parada

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_titulo.position = Vector2(300, 190)
	lista.position = Vector2(308, 420)
	add_child(_titulo)
	add_child(lista)
	add_child(cartao)
	lista.escolheu.connect(_escolheu)
	lista.passou.connect(func() -> void: musica.passar())
	lista.mudou.connect(func(id: String, v: int) -> void:
		Ajustes.mudar(id, v)
		musica.passar()
		opcao_mudou.emit()
		if id in Ajustes.REFAZ:
			_titulo.texto = tr("PAUSA_TITULO")
			lista.trocar(Ajustes.pagina(self, _pagina)))

func abrir() -> void:
	super()
	_compassos = 0.0
	cartao.visible = false
	_direcional.parar()
	_titulo.visible = true
	lista.visible = true
	_titulo.texto = tr("PAUSA_TITULO")
	_titulo.revelar(0.4)
	_abrir_pagina("inicio")

## A run para e um cartão explica o que acabou de aparecer.
func explicar(ficha: Array[String], m: Mancha, foco: Rect2) -> void:
	abrir()
	_pagina = "cartao"
	_titulo.visible = false
	lista.visible = false
	cartao.mostrar(ficha, m, foco)

func _abrir_pagina(p: String) -> void:
	_pagina = p
	lista.tam = 58 if p == "inicio" else 46
	lista.passo = 82.0 if p == "inicio" else 66.0
	if p != "inicio":
		var itens := Ajustes.pagina(self, p)
		lista.passo = minf(66.0, 470.0 / itens.size())
		lista.tam = mini(46, int(lista.passo * 0.88))
		lista.mostrar(itens)
		return
	lista.mostrar([
		{ "id": "voltar_run", "texto": tr("PAUSA_VOLTAR"), "tipo": "acao" },
		{ "id": "opcoes", "texto": tr("MENU_OPCOES"), "tipo": "acao" },
		{ "id": "encerrar", "texto": tr("PAUSA_ENCERRAR"), "tipo": "acao" }])

func _escolheu(id: String) -> void:
	musica.confirmar()
	match id:
		"voltar_run": _contar()
		"encerrar":
			fechar()
			encerrar.emit()
		"voltar": _abrir_pagina("inicio")
		_: _abrir_pagina(id)

## A run volta quando faltar um número inteiro de compassos desde a parada, para a maré e o golpe forte continuarem no lugar.
func _contar() -> void:
	cartao.visible = false
	var agora := musica.tempo / musica.batida
	_compassos = parou_em + ceilf((agora + 1.0 - parou_em) / 4.0) * 4.0
	_titulo.visible = false
	lista.visible = false
	musica.modo = Musica.RUN

## O jogo perdeu a janela durante a contagem: a run não pode voltar sem ninguém olhando.
func parar_contagem() -> void:
	if _compassos > 0.0:
		musica.modo = Musica.LOJA
		abrir()

func refletir() -> void:
	if _pagina in ["opcoes", "conforto"]:
		lista.trocar(Ajustes.pagina(self, _pagina))

func passo(dt: float) -> void:
	var repetido := _direcional.repetir(dt)
	if repetido and _compassos == 0.0 and _pagina != "cartao":
		lista.tecla(repetido)
	if _compassos > 0.0 and musica.tempo / musica.batida >= _compassos:
		fechar()
		voltou.emit()

func batidas_paradas() -> float:
	return _compassos - parou_em

func _unhandled_input(ev: InputEvent) -> void:
	Direcional.anotar(ev)
	if not visible:
		return
	if ev.is_action("ui_toggle_fullscreen"):      # Alt+Enter também é Enter: não pode escolher o item da lista
		if ev.is_action_pressed("ui_toggle_fullscreen"):
			atalho.emit(KEY_F)
		return
	if _compassos > 0.0:
		return
	if _pagina == "cartao":
		_no_cartao(ev)
		get_viewport().set_input_as_handled()
		return
	if ev is InputEventMouseMotion:
		lista.mover(ev.position - lista.position, ev.button_mask & MOUSE_BUTTON_MASK_LEFT)
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		lista.clicar(ev.position - lista.position)
	elif ev.is_action_pressed("ui_cancel"):
		if _pagina == "inicio":
			_contar()
		else:
			_abrir_pagina("opcoes" if _pagina == "conforto" else "inicio")
	elif ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_START:
		_contar()
	elif ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode in ATALHOS:
		atalho.emit(ev.keycode)
	else:
		var lido := _direcional.ler(ev)
		if lido:
			lista.tecla(lido)
	get_viewport().set_input_as_handled()

## Qualquer botão que confirme ou volte dispensa o cartão.
func _no_cartao(ev: InputEvent) -> void:
	var clicou: bool = ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT
	var start: bool = ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_START
	if idade > T_LER and (clicou or start or ev.is_action_pressed("ui_accept") or ev.is_action_pressed("ui_cancel")):
		musica.confirmar()
		leu.emit()

func _draw() -> void:
	if _pagina == "cartao" and _compassos == 0.0:      # o cartão desenha o próprio véu
		return
	if _compassos > 0.0:
		var falta := _compassos - musica.tempo / musica.batida
		draw_rect(Rect2(0, 0, 1920, 1080), Color(FUNDO, clampf(falta * 0.4, 0.0, 0.6)))
		var f := falta - floorf(falta)
		txt(str(ceili(falta)), 0, 600, roundi(180 + 60 * f), Color(OURO, 0.4 + 0.6 * f), 1920, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var veu := Color(FUNDO, 0.82 * minf(1.0, idade * 5.0))
	if _pagina == "conforto":              # à direita a run fica à mostra, para ver o efeito do que se muda
		draw_rect(Rect2(0, 0, 1080, 1080), veu)
		for i in 8:
			draw_rect(Rect2(1080 + i * 24, 0, 24, 1080), Color(veu, veu.a * (1.0 - (i + 1) / 9.0)))
		draw_rect(Rect2(1080, 890, 840, 100), veu)
	else:
		draw_rect(Rect2(0, 0, 1920, 1080), veu)
	if lista.dica() != "":
		txt(lista.dica(), 308, 956, 34, AREIA)
		return
	txt(tr("MENU_COMO_JOGAR"), 308, 930, 34, AREIA)
	txt(tr("MENU_CONTROLE") if Direcional.no_controle else tr("MENU_TECLAS"), 308, 984, 34, Color(AREIA, 0.8))
