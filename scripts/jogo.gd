extends Node2D
## Protótipo de A Praia: quadros 1 a 3, o terceiro com duas telas e maré. Manchas atacam o cursor em ondas, no estilo de Nodebuster.
## Regra: cada mancha que estoura limpa o quadro à volta dela, e o que foi limpo fica limpo.

const LADO := Parede.LADO

const MEIA_BASE := 4.5          ## meio lado do quadrado sem upgrades, em blocos
const FECHO := 0.92            ## quanto precisa estar limpo para o nó acordar
const BONUS_PISTA := 60
const AREA_POUCOS := 1.03     ## cada nível do Aos poucos aumenta a área do pincel em 3%
const EM_MOVIMENTO := 250.0    ## pixels por segundo a partir dos quais o Impulso vale
const RECUO_CONTRASTE := 1.4   ## quanto a pintura escurece a mais com o contraste alto
const JANELA_MINIMA := Vector2i(640, 360)      ## menor que isto, não dá para ler nada
const SONO := 3.0             ## segundos sem desenhar nada a partir dos quais a run pausa sozinha
const ONDAS_GUARDA := 5       ## de quantas em quantas ondas a run é gravada
const T_PAUSA := 2.0           ## a pintura acende e fica sozinha na tela depois da run

enum { MENU, RUN, SECANDO, FECHANDO, NO, VENCEU, PASSANDO }

var fase := MENU
var prog := Progresso.new()
var parede: Parede
var manchas: Manchas
var pano: Pano
var mare: Mare
var vizinha: TextureRect        ## a tela pronta, enquanto a cena desliza para a próxima
var _batida0 := 0.0            ## batida em que a run começou, no início de um compasso
var _pago_golpe := 0.0
var _t_vaza := 0.0
var _t_no := 2.2               ## segundos para o nó se dissolver, no tempo da frase musical
var part: Particulas
var ferramentas: Ferramentas
var musica: Musica
var pincel: Pincel
var atelie: Atelie
var pausa := Pausa.new()
var licoes := Licoes.new()
var conquistas := Conquistas.new()
var _direcional := Direcional.new()
var _cursor := Vector2.ZERO    ## o cursor levado pela alavanca, com a fração de pixel que o mouse não guarda
var mundo: Node2D

var suave := false
var t_total := 0.0             ## relógio dos efeitos, não para com a música
var solvente := 0.0
var solvente_cheio := 1.0
var ganho := 0.0               ## pixels desta run
var ganho_anil := 0
var _bagagem := 0.0            ## parte do ganho que veio do upgrade Bagagem, no fim da run
var _comecou := false          ## o solvente só corre depois do primeiro golpe
var _meia := 4.5               ## meio lado do quadrado, em blocos
var _calor := 1.0             ## 1 com o pincel passeando, 0 parado há alguns segundos; ver _vale_a_mao()
var _onde_estava := Vector2.ZERO      ## segue o pincel com atraso: longe dele, a mão está em movimento
var _limpeza := 1.0           ## Enxágue e Enxurrada: quanto cada estouro e a Esponja limpam a mais
var _forca := 1.0
var _folegos := 0
var _estouros := 0
var _estouros_golpe := 0
var _luzes: Array[Vector2] = []
var _seguidos := 0             ## batidas seguidas acertando, para o Acorde
var _pago_comuns := Vector2.ZERO      ## quantas manchas renderam nesta run, e quanto; sem as douradas e as gotas
var _ganho_onda := 0.0         ## pixels no início da onda, para o prêmio da Onda limpa
var _verbo := {}               ## efeitos lidos a cada quadro, guardados no início da run
var _recuo := 0.0
var _mostrado := 0.0
var _passo := -1
var _brilho := 0.0
var _claroes := 1.0            ## 0 a 1: a opção "Clarões"
var _estende := 1.0            ## a opção "Solvente": quanto o frasco cresce
var _tremor := 0.0
var _pos := Vector2(960, 540)
var _raio := 0.0
var _centro_onda := Vector2.ZERO
var _aberto := 0.0
var _t_fase := 0.0
var _t_run := 0.0
var _t_seca := 0.0              ## o mesmo relógio, mas zera quando a crosta acorda: é o que apressa o solvente
var _relogio := Time.get_unix_time_from_system()      ## hora do último quadro desenhado
var _pulo := 0.0
var _limpo_antes := 0.0
var _pistas_novas: Array = []
var _seg_lento := 0.0
var _aperto := -1
var _demo := false
var _foto := ""                ## pasta para salvar telas durante --demo
var _t_foto := 0.0
var simula := false            ## joga sozinho sem som nem partículas; ver ferramentas/simular.sh
var _hab := 1.0
var _parado := false           ## --parado: o jogador automático não mexe o pincel, para medir quanto rende não jogar
var _ver := -1
var _medo := false             ## robô cauteloso: só entra na área da maré com ela já seca
var _t_sim := 0.0
var _t_luta := 0.0             ## segundos com o nó da tela ao alcance, somadas as runs
var _compras := 0              ## níveis comprados pelo robô

var _painel := Painel.new()
var _aviso: Label
var _t_aviso := 0.0

func _ready() -> void:
	randomize()
	for a in OS.get_cmdline_user_args():
		if a == "--demo": _demo = true
		if a == "--sim": simula = true
		if a == "--parado": _parado = true
		if a.begins_with("--hab="): _hab = a.trim_prefix("--hab=").to_float()
		if a.begins_with("--semente="): seed(a.trim_prefix("--semente=").to_int())
		if a.begins_with("--quadro="): prog.quadro = a.trim_prefix("--quadro=").to_int()
		if a.begins_with("--foto="): _foto = a.trim_prefix("--foto=")
		if a == "--praia": prog.ir_para_praia()
		if a.begins_with("--ver="): _ver = a.trim_prefix("--ver=").to_int()
		if a.begins_with("--saldo="):
			prog.pixels = a.trim_prefix("--saldo=").to_float()
			prog.anil = 9
			prog.tinta = 1
		if a == "--medo": _medo = true
		if a == "--pobre":            # jogador com metade da árvore de quem chega à Praia
			for k in prog.niveis: prog.niveis[k] = int(prog.niveis[k]) / 2
			prog.pixels = 0.0
			prog.anil = 0
		if a.begins_with("--tem="):   # --tem=luz:1,mare:1 compra potes de graça
			for par in a.trim_prefix("--tem=").split(","):
				prog.niveis[par.get_slice(":", 0)] = par.get_slice(":", 1).to_int()
		if a == "--forte":            # começa com a árvore avançada, para conferir o fim do quadro
			prog.niveis.merge(prog.atalho.niveis, true)
		if a == "--no":               # o nó desta tela já acordado
			prog.ficha().no = true
		if a == "--tela2":
			prog.quadro = 3
		if a == "--limpo":            # começa com quase tudo limpo, para chegar logo ao nó
			for i in roundi(Parede.TOTAL * 0.92):
				var n: Array = prog.atual().get("no", [0, 0, 0, 0])
				var no := Rect2i(n[0], n[1], n[2], n[3]).has_point(Vector2i(i % Parede.LARG, i / Parede.LARG))
				prog.ficha().camadas[i] = 1 if no else 2
	_demo = _demo or simula
	prog.grava = not _demo
	Opcoes.grava = not _demo
	Opcoes.carregar()
	Opcoes.escolher_idioma()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--idioma="): Opcoes.idioma = a.trim_prefix("--idioma=")
		if a.begins_with("--conforto=") and not Opcoes.grava:      # --conforto=contraste:1,letra:1 liga opções de conforto, para conferir a tela
			for par in a.trim_prefix("--conforto=").split(","):
				Ajustes.mudar(par.get_slice(":", 0), par.get_slice(":", 1).to_int())
	_falar()
	Direcional.ligar_botoes()
	mundo = Node2D.new()
	mundo.scale = Vector2.ONE * Moldura.ESCALA
	add_child(mundo)
	parede = Parede.new()
	mundo.add_child(parede)
	manchas = Manchas.new()
	manchas.parede = parede
	manchas.regras = prog.ondas
	mundo.add_child(manchas)
	pano = Pano.new()
	pano.campo = manchas
	manchas.pano = pano
	mundo.add_child(pano)
	ferramentas = Ferramentas.new()
	ferramentas.manchas = manchas
	ferramentas.prog = prog
	mundo.add_child(ferramentas)
	ferramentas.festa.connect(func() -> void:
		_tremor = maxf(_tremor, 6.0)
		musica.pista())
	mare = Mare.new()
	mundo.add_child(mare)
	mare.preparar({})
	manchas.mare = mare
	vizinha = TextureRect.new()
	vizinha.size = parede.size
	vizinha.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vizinha.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vizinha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vizinha.visible = false
	mundo.add_child(vizinha)
	var moldura := Moldura.new()
	mundo.add_child(moldura)
	_painel.scale = Vector2.ONE / Moldura.ESCALA      # volta aos pixels da tela, e treme junto com a moldura
	moldura.add_child(_painel)
	part = Particulas.new()
	mundo.add_child(part)
	pincel = Pincel.new()
	mundo.add_child(pincel)
	musica = Musica.new()
	musica.simula = simula
	add_child(musica)
	musica.abrir_tema(Musica.PRINCIPAL)
	musica.ajuste = Opcoes.ajuste
	Opcoes.aplicar()
	Opcoes.mudar_tela(Opcoes.tela_cheia)
	get_window().min_size = JANELA_MINIMA
	if Opcoes.golpes == 2:
		musica.mudar_golpes(2)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--golpes="): musica.mudar_golpes(arg.trim_prefix("--golpes=").to_int())
	part.chegou.connect(func() -> void:
		_pulo = 1.0
		musica.moeda())
	manchas.estourou.connect(_estourou)
	manchas.tocou.connect(_tocou)
	manchas.onda_nova.connect(_onda_nova)
	manchas.onda_limpa.connect(_onda_limpa)
	_montar_interface()
	licoes.prog = prog
	licoes.manchas = manchas
	licoes.sem_cartoes = _demo
	licoes.novidade.connect(_explicar)
	add_child(licoes)
	atelie = Atelie.new()
	atelie.prog = prog
	atelie.parede = parede
	atelie.musica = musica
	atelie.sem_telas = simula
	add_child(atelie)
	pausa.prog = prog
	pausa.musica = musica
	add_child(pausa)
	pausa.cartao.desenho = manchas.desenho
	pausa.voltou.connect(_voltar_da_pausa)
	pausa.leu.connect(func() -> void:
		if not licoes.procurar(true):
			pausa._contar())
	pausa.encerrar.connect(func() -> void:
		get_tree().paused = false
		licoes.soltar()
		solvente = 0.0
		_folegos = 0
		_comecou = true)
	pausa.opcao_mudou.connect(_aplicar_opcoes)
	pausa.atalho.connect(_atalho)
	Input.joy_connection_changed.connect(func(_qual: int, ligado: bool) -> void:
		if not ligado and Direcional.no_controle and fase == RUN and not _demo:
			_pausar())
	atelie.comprou.connect(_comprou)
	atelie.seguir.connect(_seguir)
	atelie.zerar.connect(_zerar)
	atelie.opcao_mudou.connect(_aplicar_opcoes)
	atelie.menu.connect(_menu)
	atelie.parede_casa.achou.connect(conquistas.conferir)
	atelie.da_demo.connect(_trazer_da_demo)
	atelie.escolheu.connect(_escolher_quadro)
	prog.carregar()
	conquistas.comecar(prog)
	_por_quadro()
	_aplicar_opcoes()
	# o navegador só libera som depois de um clique; no computador a música já começa no menu
	if OS.has_feature("web"):
		atelie.abrir(Atelie.ENTRADA)
	else:
		musica.comecar()
		_menu()
	move_child(_aviso, -1)
	move_child(pausa, -1)
	if _demo:
		if not musica.tocando:
			musica.comecar()
		if _ver < 0:
			_nova_run()
		else:                             # --ver=N mostra uma tela parada, para conferir o desenho
			if _ver == Atelie.LOJA and prog.quadro > 0:
				atelie.carta = prog.quadros[1].carta_metade
				atelie.resumo = "Onda 6, 48 manchas, +1.342 pixels, +2 de anil"
			atelie.final.automatico = true
			atelie.abrir(_ver)
	add_child(ContadorFps.new())
	var codigo: Codigo = null
	if Codigo.ligado():
		codigo = Codigo.new()
		codigo.jogo = self
		add_child(codigo)
	if Diario.ligado():
		var diario := Diario.new()
		diario.jogo = self
		add_child(diario)
		if codigo:
			codigo.usou.connect(diario.anotar)

# ---------- interface ----------

func _rotulo(pos: Vector2, larg: float, tam: int, alinha: HorizontalAlignment, cor := Color(1, 0.95, 0.84)) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = Vector2(larg, tam * 1.5)
	l.horizontal_alignment = alinha
	l.add_theme_font_override("font", load("res://fontes/Jersey15-Regular.ttf"))
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0.035, 0.035, 0.043, 0.95))
	l.add_theme_constant_override("outline_size", roundi(tam * 0.4))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

func _montar_interface() -> void:
	part.alvo = Moldura.para_mundo(Painel.ICONE)
	_aviso = _rotulo(Vector2(0, 190), 1920, 60, HORIZONTAL_ALIGNMENT_CENTER)

func _avisar(texto: String, cor := Color(1, 0.95, 0.84)) -> void:
	if pausa.visible:                      # ficaria guardado até a run voltar
		return
	_aviso.text = texto
	_aviso.add_theme_font_size_override("font_size", Letra.linha(_aviso.get_theme_font("font"), texto, 60, 1800.0, 76))
	_aviso.add_theme_color_override("font_color", cor)
	_t_aviso = 2.0
	_aviso.position = Vector2(0, 190)

# ---------- entrada ----------

func _unhandled_input(ev: InputEvent) -> void:
	Direcional.anotar(ev)
	if ev.is_action("ui_toggle_fullscreen"):      # Alt+Enter também é Enter: não pode escolher o item do menu
		if ev.is_action_pressed("ui_toggle_fullscreen"):
			_atalho(KEY_F)
		return
	if (ev is InputEventMouseMotion or ev is InputEventMouseButton) and not _demo:
		_pos = Moldura.para_mundo(ev.position).clamp(Vector2.ZERO, parede.size)
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and atelie.tela != Atelie.NADA:
		atelie.clicar(ev.position)
	if atelie.tela == Atelie.LOJA:
		_mexer_bancada(ev)
	elif ev is InputEventMouseMotion:
		atelie.apontar(ev.position, ev.button_mask & MOUSE_BUTTON_MASK_LEFT)
	if atelie.tela != Atelie.NADA and not _demo:
		var lido := _direcional.ler(ev)
		if lido == null or atelie.tecla(lido) or lido != ev:
			return
	if ev.is_action_pressed("ui_cancel"):
		if atelie.tela == Atelie.LOJA or atelie.tela == Atelie.FINAL:
			_menu()
		elif fase == RUN and not ev is InputEventJoypadButton:      # no controle, só Start pausa
			_pausar()
	elif ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_START and fase == RUN:
		_pausar()
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		_atalho(ev.keycode)

func _atalho(qual: Key) -> void:
	match qual:
		KEY_R:
			if fase == RUN and _comecou:
				licoes.soltar()
				solvente = 0.0
		KEY_S:
			Opcoes.mudar_suave(not Opcoes.suave)
			_guardar_opcoes()
			_avisar(tr("AVISO_SUAVE_LIGADO") if suave else tr("AVISO_SUAVE_DESLIGADO"))
		KEY_M:
			var mudo := not AudioServer.is_bus_mute(0)
			AudioServer.set_bus_mute(0, mudo)
			_avisar(tr("AVISO_SOM_DESLIGADO") if mudo else tr("AVISO_SOM_LIGADO"))
		KEY_F, KEY_F11:
			Opcoes.mudar_tela(not Opcoes.em_tela_cheia())
			_guardar_opcoes()
			if fase == RUN and not pausa.visible:
				_esconder_mouse()
		KEY_G:
			Opcoes.golpes = 3 - musica.golpes
			_guardar_opcoes()
			_avisar((tr("AVISO_GOLPE_1") if musica.golpes == 1 else tr("AVISO_GOLPE_2")))
		KEY_LEFT, KEY_RIGHT when fase == RUN:      # nos menus as setas são da lista
			Opcoes.ajuste = clampf(Opcoes.ajuste + (0.01 if qual == KEY_RIGHT else -0.01), -0.25, 0.25)
			_guardar_opcoes()
			_avisar(tr("AVISO_AJUSTE") % roundi(musica.ajuste * 1000.0))
		KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0:  # só no editor: vai direto ao quadro 3 a 10, sem tocar no progresso salvo
			if OS.is_debug_build() and atelie.tela == Atelie.INICIO:
				prog.grava = false
				atelie.bancada.esquecer()
				if qual == KEY_3:
					prog.ir_para_praia()
				else:
					var n := 10 if qual == KEY_0 else qual - KEY_0
					prog.ir_para(n, prog.atalhos[str(n)])
				_por_quadro()
				musica.modo = Musica.LOJA
				atelie.abrir(Atelie.CARTA)
		KEY_C:                    # só no editor: o final, com a carta
			if OS.is_debug_build() and atelie.tela == Atelie.INICIO:
				atelie.abrir(Atelie.FINAL)

func _guardar_opcoes() -> void:
	Opcoes.salvar()
	_aplicar_opcoes()
	pausa.refletir()
	if atelie.aberta():
		atelie.aberta().refletir()

func _falar() -> void:
	Idioma.usar(Opcoes.idioma)
	prog.traduzir()
	get_window().title = tr("TITULO")

## Leva para o jogo o que foi escolhido nas opções ou por um atalho.
func _aplicar_opcoes() -> void:
	if Opcoes.idioma != Idioma.atual:
		_falar()
	Opcoes.aplicar()
	suave = Opcoes.suave
	_claroes = Opcoes.claroes / 10.0
	parede.param("efeito", _claroes)
	pincel.claroes = _claroes
	part.parte = Opcoes.particulas / 10.0
	manchas.desenho.claroes = _claroes
	manchas.desenho.contraste = Opcoes.contraste
	_escurecer()
	manchas.queue_redraw()                 # na pausa, a mudança já aparece atrás das opções
	_estender()
	musica.ajuste = Opcoes.ajuste
	if musica.golpes != Opcoes.golpes and Opcoes.grava:
		musica.mudar_golpes(Opcoes.golpes)
		_calibrar_forca()
	_passo = floori(musica.tempo / musica.passo * 2.0)

## A pintura recua durante a run, para as manchas aparecerem.
func _escurecer() -> void:
	parede.param("recuo", _recuo * (RECUO_CONTRASTE if Opcoes.contraste else 1.0))

## Dos quadros altos em diante as ferramentas trabalham sozinhas, e deixar o pincel parado rendia quase o mesmo que jogar.
## Por isso a mão conta: o que se limpa e o que se ganha crescem com o pincel em movimento. Tremer no lugar não vale,
## e com a crosta acordada a conta para, porque a de O Colo pede o pincel quieto.
func _vale_a_mao() -> float:
	var m: Dictionary = prog.ondas.mao
	return lerpf(m.parado, m.cheio, _calor) if int(prog.atual().quadro) >= int(m.quadro) else 1.0

func _aquecer(dt: float) -> void:
	var m: Dictionary = prog.ondas.mao
	if int(prog.atual().quadro) < int(m.quadro):
		return
	_onde_estava = _onde_estava.lerp(_pos, 1.0 - exp(-dt / float(m.atraso)))
	var anda := 1.0 if manchas.chefe else clampf(_pos.distance_to(_onde_estava) / float(m.longe), 0.0, 1.0)
	_calor = move_toward(_calor, anda, dt / float(m.esquenta if anda > _calor else m.esfria))
	if _calor < 0.3:
		licoes.explicar("mao")

## Depois de um tempo de rodada, o solvente some cada vez mais depressa. Nos quadros altos, gotas e manchas escuras
## devolvem quase tudo o que se gasta: sem isto a rodada não acabava, e o jogador quase não voltava à bancada.
## A crosta, quando acorda, zera a conta: a luta tem o tempo dela.
func _evapora() -> float:
	var e: Dictionary = prog.ondas.evapora
	return 1.0 + maxf(0.0, _t_seca / _estende - float(e.comeca)) / float(e.dobra)

## O frasco cresce ou volta na mesma proporção em que está cheio: mudar no meio da run não dá nem tira nada além disso.
func _estender() -> void:
	var extras: Array = prog.ondas.solvente_estendido
	var novo: float = extras[mini(Opcoes.solvente, extras.size() - 1)]
	solvente *= novo / _estende
	solvente_cheio *= novo / _estende
	_estende = novo

# ---------- pausa ----------

func _notification(o_que: int) -> void:
	if o_que == NOTIFICATION_APPLICATION_FOCUS_OUT and fase == RUN and not _demo:
		_pausar()
	elif o_que == NOTIFICATION_UNPAUSED:   # a pausa não é sono: sem isto, a run voltaria pausada, e encerrar também não sairia dela
		_relogio = Time.get_unix_time_from_system()
	elif o_que == NOTIFICATION_WM_CLOSE_REQUEST:
		_guardar_run()

## O computador dormiu, ou o jogo ficou travado: o tempo que passou não pode gastar o solvente.
func _dormiu(dt: float) -> bool:
	var antes := _relogio
	_relogio = Time.get_unix_time_from_system()
	return fase == RUN and not _demo and maxf(dt, _relogio - antes) > SONO

func _pausar() -> void:
	if pausa.visible:
		pausa.parar_contagem()
		return
	_congelar()
	pausa.abrir()

func _congelar() -> void:
	pausa.parou_em = musica.tempo / musica.batida
	musica.modo = Musica.LOJA
	_guardar_run()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true

## Uma novidade na rodada: tudo para, e o cartão deixa aceso o lugar de que ele fala.
func _explicar(ficha: Array[String], m: Mancha, id: String) -> void:
	if not pausa.visible:                  # um cartão atrás do outro: a parada é a mesma
		_congelar()
	pausa.explicar(ficha, m, _lugar_da_novidade(m, id))

## O retângulo aceso atrás do cartão, em pixels da tela. As que andam juntas aparecem todas; do trem, os trilhos.
func _lugar_da_novidade(m: Mancha, id: String) -> Rect2:
	match id:
		"evapora": return Painel.FRASCO.grow(14.0)
		"pano":
			var canto := Moldura.para_tela(Vector2(pano.centro - pano.largura * 0.5, 0.0))
			return Rect2(canto, Vector2(pano.largura, parede.size.y) * Moldura.ESCALA)
		"mao": return Rect2(Moldura.para_tela(_pos), Vector2.ZERO).grow(pincel.meia_px + 14.0)
	if m == null:
		return Cartao.NADA
	var folga := m.meia * m.escala * 1.5 + 14.0
	var lugar := Rect2(Moldura.para_tela(m.p), Vector2.ZERO).grow(folga)
	if m.livre:
		return Rect2(Moldura.ESPESSURA.x, lugar.position.y, 1920.0 - Moldura.ESPESSURA.x * 2.0, lugar.size.y)
	for o in manchas.lista:
		if o == m.par or (m.tipo == "fila" and o.tipo == "fila"):
			lugar = lugar.merge(Rect2(Moldura.para_tela(o.p), Vector2.ZERO).grow(folga))
	return lugar

## Na tela cheia, o mouse não escapa para outro monitor no meio da run.
func _esconder_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN if Opcoes.em_tela_cheia() else Input.MOUSE_MODE_HIDDEN

func _voltar_da_pausa() -> void:
	get_tree().paused = false
	_esconder_mouse()
	_batida0 += pausa.batidas_paradas()
	if not Direcional.no_controle:         # no controle, o pincel volta de onde parou
		_pos = Moldura.para_mundo(get_viewport().get_mouse_position()).clamp(Vector2.ZERO, parede.size)
	# as batidas que passaram durante a pausa não viram golpes atrasados
	_passo = floori(musica.tempo / musica.passo * 2.0) - 1

## Roda aproxima, botão direito ou do meio arrasta, botão esquerdo apertado compra em sequência.
func _mexer_bancada(ev: InputEvent) -> void:
	var b := atelie.bancada
	if ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
			b.soltar()
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			b.zoom(1.12, ev.position - b.position)
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			b.zoom(1.0 / 1.12, ev.position - b.position)
	elif ev is InputEventMouseMotion:
		b.pelo_mouse = true
	if ev is InputEventMouseMotion and ev.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE):
		b.arrastar(ev.relative)

## No controle, a alavanca esquerda leva o cursor e a direita arrasta a árvore.
func _alavancas_na_bancada(dt: float) -> void:
	var anda := Controle.alavanca(JOY_AXIS_LEFT_X) * Controle.VELOZ * dt
	if anda != Vector2.ZERO:
		var tela := Vector2(1920, 1080)
		_cursor = (_cursor if _cursor.distance_to(atelie.get_local_mouse_position()) < 3.0 else atelie.get_local_mouse_position()) + anda
		_cursor = _cursor.clamp(Vector2.ZERO, tela - Vector2.ONE)
		atelie.bancada.pelo_mouse = true
		Direcional.levar(get_viewport(), _cursor)
	var puxa := Controle.alavanca(JOY_AXIS_RIGHT_X)
	if puxa != Vector2.ZERO:
		atelie.bancada.arrastar(-puxa * 1100.0 * dt)

func _comprou(_u: Dictionary) -> void:
	musica.compra()
	conquistas.conferir()
	prog.salvar()

func _menu() -> void:
	if prog.revendo():             # o menu mostra o quadro da história, e Continuar volta a ele
		prog.escolher(-1)
		_por_quadro()
	musica.modo = Musica.MENU
	fase = MENU
	atelie.tem_salvo = prog.comecou()
	atelie.abrir(Atelie.INICIO)

func _seguir() -> void:
	match atelie.tela:
		Atelie.ENTRADA:
			musica.comecar()
			_menu()
		Atelie.INICIO:
			if prog.acabou():
				_fim_da_demo()
			elif atelie.tem_salvo:
				atelie.resumo = tr("BANCADA_VOLTA")
				atelie.fracao_antes = prog.ficha().limpo
				musica.modo = Musica.LOJA
				atelie.abrir(Atelie.LOJA)
			else:
				musica.modo = Musica.LOJA
				atelie.abrir(Atelie.CARTA)
		Atelie.CARTA:
			if prog.quadro == 0:
				_nova_run()
			else:
				_abrir_loja(tr("BANCADA_QUADRO_NOVO"))
		Atelie.LOJA:
			if not prog.sem_rodada():
				_nova_run()
			elif Demo.tem_pagina():
				Demo.abrir_pagina()
			else:
				_menu()
		Atelie.FIM:
			_fim_da_demo()
		Atelie.VITORIA:
			if not prog.acabou() and prog.atual().tela[0] > 1:
				_passar_tela()
				return
			_por_quadro()
			musica.modo = Musica.MENU if prog.acabou() else Musica.LOJA
			fase = MENU
			if prog.acabou():
				atelie.abrir(Atelie.FIM)
			elif simula and prog.atual().regra == "":
				_abrir_loja("")                 # a espera da chegada mudaria a hora dos sorteios das partidas de referência
			else:
				atelie.abrir(Atelie.CARTA)      # e dali para a bancada: há pixels da vitória para gastar

## Uma tela já pronta, para juntar pigmento, ou a volta para a que está em curso.
func _escolher_quadro(i: int) -> void:
	prog.escolher(i)
	_por_quadro()
	fase = MENU
	_abrir_loja(tr("BANCADA_DE_NOVO") if prog.revendo() else tr("BANCADA_VOLTA"), atelie.carta)

## A última bancada da demo: a tinta de A Praia acende o pote que só trabalha no quadro seguinte.
func _fim_da_demo() -> void:
	_abrir_loja("")

## O jogo completo continua de onde a demo parou.
func _trazer_da_demo() -> void:
	prog.trazer_da_demo()
	conquistas.retomar()
	atelie.bancada.esquecer()
	_por_quadro()
	_menu()
	if prog.ficha().runs > 0:
		_seguir()
	else:
		musica.modo = Musica.LOJA
		atelie.abrir(Atelie.CARTA)     # quadro que a demo não tinha: a chegada dele vem antes da bancada

func _abrir_loja(resumo: String, bilhete := "") -> void:
	musica.modo = Musica.LOJA
	atelie.resumo = resumo
	atelie.fracao_antes = prog.ficha().limpo
	atelie.pistas_novas = []
	atelie.carta = bilhete
	atelie.abrir(Atelie.LOJA)

## A cena continua ao lado: a tela pronta sai pela esquerda e a próxima entra pela direita.
func _passar_tela() -> void:
	vizinha.texture = load(prog.quadros[prog.quadro - 1].verdadeira)
	vizinha.position.x = 0.0
	vizinha.visible = true
	_por_quadro()
	parede.position.x = parede.size.x
	atelie.abrir(Atelie.NADA)
	musica.modo = Musica.LOJA
	_t_fase = 0.0
	fase = PASSANDO

func _deslizar() -> void:
	var k := smoothstep(0.0, 1.0, _t_fase / 2.2)
	vizinha.position.x = -parede.size.x * k
	parede.position.x = parede.size.x * (1.0 - k)
	if _t_fase > 2.8:
		vizinha.visible = false
		fase = MENU
		var bilhete := ""
		if prog.atual().get("bilhete_na_chegada", false) and not prog.ficha().metade:
			prog.ficha().metade = true     # o último prepara a carta final: não pode depender de a parte levar mais de uma run
			prog.salvar()
			bilhete = prog.atual().carta_metade
		_abrir_loja(tr("BANCADA_CENA_CONTINUA"), bilhete)

func _zerar() -> void:
	prog.zerar()
	atelie.bancada.esquecer()
	prog.salvar()
	_por_quadro()
	_menu()
	_seguir()                      # quem apagou quer começar: vai direto para a abertura

func _por_quadro() -> void:
	_escolher_musica()
	parede.abrir(prog.atual(), prog.ficha().camadas)
	parede.retratar()
	mare.preparar({})
	pano.recolher()
	_aberto = 0.0
	pincel.visible = false
	manchas.visible = false
	ferramentas.parar()
	_painel.visible = false

## Cada rodada toca a música seguinte da lista do quadro; a conta vem do save, para não voltar sempre à primeira.
func _escolher_musica() -> void:
	var rodadas := 0
	for f: Dictionary in prog.fichas:
		rodadas += int(f.runs)
	var temas: Array = prog.atual().temas
	musica.tema_do_quadro = temas[rodadas % temas.size()]

# ---------- a run ----------

## Quem bate mais devagar bate mais forte: o dano por segundo é o do ritmo em que cada quadro foi ajustado.
func _calibrar_forca() -> void:
	_forca = prog.efeito("forca") * prog.efeito("pulso") * prog.efeito("mestre") * prog.efeito("braco") * prog.efeito("corpo") * prog.efeito("poucos") * musica.passo * float(prog.atual().ritmo_ref) / 60.0

func _nova_run() -> void:
	if prog.revendo():
		prog.cobrir()
		parede.sujar(prog.ficha().camadas)
	part.limpar()
	_calibrar_forca()
	_limpeza = prog.efeito("enxague") * prog.efeito("enxurrada")
	_calor = 1.0
	_onde_estava = _pos
	_meia = MEIA_BASE * prog.efeito("largura") * (1.0 + prog.efeito("trincha")) * pow(AREA_POUCOS, prog.niveis.poucos * 0.5)
	pincel.meia_px = _meia * LADO
	pincel.luz_meia = _meia * LADO * 0.55
	pincel.meio = prog.niveis.contratempo > 0
	_luzes.clear()
	for k in roundi(prog.efeito("luz") * prog.efeito("luz3")):
		_luzes.append(_pos)
	_verbo = {}
	for id in ["tampa", "embalo", "luzligeira", "lupa"]:
		_verbo[id] = prog.efeito(id)
	_seguidos = 0
	_ganho_onda = 0.0
	_pago_comuns = Vector2.ZERO
	pincel.brasa = 0.0
	solvente_cheio = (prog.efeito("frasco") + prog.efeito("garrafao")) * _estende
	solvente = solvente_cheio
	_folegos = 1 if prog.niveis.folego > 0 else 0
	ganho = 0.0
	ganho_anil = 0
	_estouros = 0
	_mostrado = 0.0
	_comecou = false
	_t_run = 0.0
	_t_seca = 0.0
	_aperto = -1
	_limpo_antes = parede.progresso()
	_pistas_novas = []
	conquistas.nova_run()
	_painel.limpo_antes = _limpo_antes
	mare.preparar(prog.atual().get("mare", {}), posmod(int(prog.ficha().runs), Mare.PARA.size()))
	_batida0 = floorf(musica.tempo / musica.batida / 4.0) * 4.0
	_escolher_musica()
	musica.modo = Musica.RUN
	musica.energia = 0.0
	musica.secando = 0.0
	_passo = floori(musica.tempo / musica.passo * 2.0)
	manchas.dureza = prog.atual().dureza
	manchas.desenho.quadro = int(prog.atual().quadro)
	manchas.tipos = prog.atual().manchas
	manchas.sorteio = prog.atual().get("sorteio", prog.ondas.sorteio)
	manchas.sal = 1.0 + prog.efeito("sal")
	manchas.enxame = prog.efeito("enxame") * prog.efeito("nuvem") * prog.efeito("salao")
	manchas.chamariz = roundi(prog.efeito("chamariz"))
	manchas.pepita = roundi(prog.efeito("pepita"))
	manchas.inteira = 1.0 + prog.efeito("demao1")
	manchas.metade = 1.0 + prog.efeito("demao2")
	manchas.contra_no = prog.efeito("bisturi")
	manchas.corrente = roundi(prog.efeito("corrente"))
	manchas.corrente_parte = prog.efeito("elo")
	manchas.pingos = roundi(prog.efeito("pingos")) if prog.niveis.espirro > 0 else 0
	manchas.pingo_dano = _forca * prog.efeito("pingo2")
	manchas.pingo_fura = prog.niveis.pingo2 > 0
	manchas.repassa = prog.efeito("fila")
	manchas.recreio = roundi(prog.efeito("recreio"))
	manchas.manso = prog.efeito("colo")
	manchas.alvo = _pos
	manchas.comecar()
	pano.preparar(prog.atual().get("pano", false))
	licoes.comecar()
	ferramentas.meia = _meia * LADO
	ferramentas.comecar(_pos)
	manchas.visible = true
	atelie.abrir(Atelie.NADA)
	pincel.visible = true
	_painel.visible = true
	_direcional.parar()
	_esconder_mouse()
	fase = RUN
	if prog.ficha().no:
		_acordar_no()

func _process(dt: float) -> void:
	if _dormiu(dt):
		_pausar()
		return
	t_total += dt
	_t_fase += dt
	_t_sim += dt
	if _demo:
		_robo(dt)
	elif fase == RUN:
		_pos = (_pos + Controle.passo(dt)).clamp(Vector2.ZERO, parede.size)
	elif atelie.tela != Atelie.NADA:
		_direcional.cursor_livre = atelie.cursor_livre()
		if _direcional.cursor_livre:
			_alavancas_na_bancada(dt)
		var passo_dir := _direcional.repetir(dt)
		if passo_dir:
			atelie.tecla(passo_dir)
	pincel.mover(_pos)
	var cel := _pos / LADO
	_brilho *= exp(-7.0 * dt)
	_tremor *= exp(-11.0 * dt)
	_pulo *= exp(-10.0 * dt)
	pincel.ferido *= exp(-5.0 * dt)
	pincel.ouro *= exp(-6.0 * dt)
	pincel.calor = _calor
	parede.agora = t_total
	manchas.alvo = _pos
	licoes.passo(dt if fase == RUN else 9.0)
	if fase == RUN and _comecou and licoes.castiga():
		_t_run += dt
		_t_seca += dt
		_aquecer(dt)
		solvente -= dt * _verbo.tampa * _evapora()
		pincel.brasa = clampf(_verbo.embalo * _t_run * 1.6, 0.0, 1.0)
		_apertar()
		if solvente <= 0.0:
			_acabou_solvente()
	if musica.tocando:
		var f := musica.tempo / musica.passo
		pincel.fase = f - floorf(f)
		pincel.forte = posmod(floori(f) + 1, 4) == 0
		var passo := floori(f * 2.0)
		if passo > _passo:
			_passo = passo
			if passo % 2 == 0:
				_bater(passo / 2, cel)
			elif pincel.meio and fase == RUN:
				_golpe(cel, _forca * prog.efeito("contratempo"), false)
				_brilho = maxf(_brilho, 0.4 * _claroes)
	if fase == RUN:
		_mover_luzes(dt)
		_farejar()
		musica.lugar = parede.sob_o_pincel(cel, _meia)
	if fase == RUN:
		_correr_mare(dt)
	manchas.batida = musica.tempo / musica.batida - _batida0
	pano.passo(dt)
	manchas.passo(dt)
	if fase == RUN and manchas.chefe and not manchas.chefe.molhada and not manchas.chefe.fechada:
		_t_luta += dt
	if fase == RUN:
		ferramentas.forca = _forca
		ferramentas.suave = suave
		ferramentas.luzes = _luzes
		ferramentas.passo(dt, _pos)
	match fase:
		PASSANDO: _deslizar()
		SECANDO: _parando()
		FECHANDO: _fechar(dt)
		NO: _soltar_no()
		VENCEU:
			_aberto = minf(1.0, _aberto + dt * 0.8)
			parede.param("aberto", _aberto)
	_recuo = move_toward(_recuo, 1.0 if fase == RUN else 0.0, dt * 1.6)
	_escurecer()

	pincel.brilho = _brilho
	pincel.luzes = _luzes
	pincel.solvente = clampf(solvente / solvente_cheio, 0.0, 1.0) if licoes.castiga() else 0.0
	atelie.pulso = _brilho
	parede.param("luz", cel if pincel.visible else Vector2(48, 27))
	parede.param("pulso", _brilho)
	parede.atualizar(t_total)
	mundo.position = Moldura.ESPESSURA
	if Opcoes.tremor > 0:
		mundo.position += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _tremor * Opcoes.tremor / 10.0
	_atualizar_interface(dt)
	_poupar(dt)
	if _foto != "":
		_t_foto -= dt
		if _t_foto <= 0.0:
			_t_foto = 1.5
			get_viewport().get_texture().get_image().save_jpg("%s/%05d.jpg" % [_foto, int(t_total * 10.0)])

func _correr_mare(dt: float) -> void:
	if not mare.ativa():
		return
	var antes := mare.estado
	if manchas.chefe and manchas.chefe.hp < manchas.chefe.cheio * 0.5:
		mare.pressa = float(mare.d.get("pressa", 1.0))      # ferido, o nó chama a maré mais depressa
	if mare.passo(musica.tempo / musica.batida - _batida0, t_total):
		manchas.trazer(roundi(mare.d.traz * manchas.enxame))
	if mare.estado != antes:
		match mare.estado:
			Mare.AVISO:
				_avisar([tr("MARE_DE_BAIXO"), tr("MARE_DA_DIREITA"), tr("MARE_DE_CIMA"), tr("MARE_DA_ESQUERDA")][mare.lado], Manchas.ANIL)
				_aviso.position = Vector2(mare.para().x * 480.0, 495.0 + mare.para().y * 305.0)      # o texto fica do lado de onde ela vem
				_t_aviso = 3.0
			Mare.DESCE: _avisar(tr("MARE_RECUA"), Color("fff1d6"))
	musica.mar([0.12, 0.3, 1.0, 0.4, 0.85][mare.estado])
	_t_vaza -= dt
	pincel.molhado = mare.molha(_pos) or manchas.em_poca()
	if pincel.molhado and _comecou:
		solvente -= float(mare.d.vaza) * dt
		if _t_vaza <= 0.0:
			_t_vaza = 0.7
			manchas.texto(_pos, tr("RUN_VAZANDO"), Manchas.ANIL)
			_faiscas(_pos, Manchas.AGUA, 10, 0)

func _bater(passo: int, cel: Vector2) -> void:
	var forte := posmod(passo, 4) == 0
	_brilho = (1.0 if forte else 0.75) * _claroes
	if fase != RUN:
		return
	_comecou = true
	parede.param("choque", Vector3(cel.x, cel.y, t_total))
	parede.param("choque_forca", 1.5 if forte else 0.9)
	var dano := _forca * (prog.efeito("forte") if forte else 1.0)
	if randf() < prog.efeito("certeiro"):
		dano *= prog.efeito("dourado")
		pincel.ouro = 1.0
	if prog.niveis.acorde > 0 and _seguidos >= 4:
		dano *= prog.efeito("acorde")
		_seguidos = -1
		pincel.ouro = 1.0
		manchas.soltar_anel(_pos, 0.0, 60.0 + _meia * LADO * 1.6, Manchas.OURO)
		manchas.texto(_pos + Vector2(0, -60), tr("RUN_ACORDE"), Manchas.OURO)
		musica.pista()
	if prog.niveis.esponja > 0:
		parede.respingar(cel, roundi(prog.efeito("esponja") * _limpeza * _vale_a_mao() * float(prog.atual().get("esponja", 1.0)) / parede.parte_da_camada()), mare)
		_estourar(parede.quebrados, cel, 0.5)
	var acertou := _golpe(cel, dano, forte)
	_seguidos = _seguidos + 1 if acertou > 0 or _seguidos < 0 else 0
	if fase == RUN and prog.niveis.mare > 0 and posmod(passo, roundi(prog.efeito("ressaca"))) == 0:
		_estouros_golpe = 0
		manchas.soltar_anel(_pos, _forca * prog.efeito("cheia"), 480.0 + 50.0 * prog.niveis.cheia, Ferramentas.CREME)
	if fase == RUN:
		ferramentas.batida(posmod(passo, 4), dano, manchas.no_limpo(_pos))
		pano.compasso(posmod(passo, 4))
		manchas.compasso(posmod(passo, 4))

## Golpeia com o quadrado e com as luzes. Devolve quantas manchas o quadrado acertou.
func _golpe(cel: Vector2, dano: float, forte: bool) -> int:
	_estouros_golpe = 0
	_pago_golpe = 0.0
	dano *= 1.0 + float(_verbo.embalo) * _t_run
	var acertou := manchas.golpear(cel * LADO, _meia * LADO, dano)
	var n := acertou
	for l in _luzes:
		n += manchas.golpear(l, pincel.luz_meia, dano * prog.efeito("luzforte"))
	musica.golpe(_estouros_golpe * 14, n, 1.0 - clampf(cel.y / Parede.ALT, 0.0, 1.0), forte)
	if _estouros_golpe >= 3 and prog.niveis.rede > 0:
		var b := _pago_golpe * (prog.efeito("rede") - 1.0)
		ganho += b
		manchas.texto(_pos + Vector2(0, -60), tr("RUN_REDE") % Progresso.numero(roundf(b)), Manchas.OURO)
	conquistas.golpe(_estouros_golpe)
	_tremor = maxf(_tremor, minf(7.0, _estouros_golpe * 1.6))
	if fase == RUN and not prog.ficha().no and parede.progresso() >= FECHO:
		if not prog.atual().has("no"):
			_venceu_no(_pos)               # tela sem nó: a onda termina de limpar
			return acertou
		prog.ficha().no = true
		solvente = maxf(solvente, solvente_cheio * 0.8)
		_t_seca = 0.0
		conquistas.no_acordou()
		_acordar_no()
	return acertou

func _estourou(m: Mancha) -> void:
	if m == manchas.chefe:
		_venceu_no(m.p)
		return
	if not m.ocupa:
		_faiscas(m.p, Manchas.ANIL, 6, 0)
		return
	_estouros += 1
	_estouros_golpe += 1
	var no_limpo := manchas.no_limpo(m.p)
	parede.respingar(m.p / LADO, roundi((prog.efeito("respingo") + prog.efeito("poca")) * _limpeza * _vale_a_mao() * m.limpa / float(prog.atual().adere) / parede.parte_da_camada()), mare)
	_estourar(parede.quebrados, m.p / LADO, 0.8)
	var pago := (m.vale() + parede.camadas_golpe * 0.12 * parede.parte_da_camada()) * _rende()
	if ferramentas.vel > EM_MOVIMENTO:
		pago *= 1.0 + prog.efeito("impulso")
	if no_limpo:
		pago *= 1.0 + prog.efeito("manta")
	if randf() < prog.efeito("dobra"):
		pago *= 2.0
		if not m.ouro:
			manchas.texto(m.p, "2x", Manchas.OURO)
	if m.ouro:
		conquistas.fez("dourada", 1)
		manchas.texto(m.p, "+%s" % Progresso.numero(roundf(pago)), Manchas.OURO)
		_faiscas(m.p, Manchas.OURO, 40, 8)
		musica.pista()
	if m.tipo != "gota" and randf() < prog.efeito("contagotas"):
		manchas.criar("gota", m.p).nasce = 0.3
	if not m.ouro and m.tipo != "gota":
		_pago_comuns += Vector2(1.0, pago)
	ganho += pago
	_pago_golpe += pago
	_faiscas(m.p, m.cor, 12, 2)
	match m.tipo:
		"gota":
			var s := minf(prog.efeito("gotas"), maxf(solvente_cheio - solvente, 0.0))      # o aviso diz o que coube no frasco
			solvente += s
			if s >= 0.05:                      # com o frasco cheio não há o que dizer
				manchas.texto(m.p, tr("RUN_MAIS_SEGUNDOS") % _virgula(s), Manchas.AGUA)
			if prog.niveis.benta > 0:
				var b := prog.efeito("benta") * _pago_medio()
				ganho += b
				manchas.texto(m.p + Vector2(0, 40), "+%s" % Progresso.numero(roundf(b)), Manchas.OURO)
			musica.pista()
		"mestre":
			var a := roundi(prog.efeito("veio"))
			ganho_anil += a
			manchas.texto(m.p, tr("RUN_ANIL") % a, Manchas.ANIL)
			_faiscas(m.p, Manchas.ANIL, 40, 0)
			if prog.niveis.reaproveitar > 0:
				solvente = minf(solvente + prog.efeito("reaproveitar"), maxf(solvente_cheio, solvente))
				manchas.texto(m.p + Vector2(0, 40), tr("RUN_MAIS_SEGUNDOS") % _virgula(prog.efeito("reaproveitar")), Manchas.AGUA)
			_tremor = 9.0
			musica.pista()
	_procurar_pistas()

## O que uma mancha rendeu, em média, nesta run. A Água benta parte daqui, para valer o mesmo em qualquer quadro.
func _pago_medio() -> float:
	if _pago_comuns.x < 1.0:
		return float(prog.ondas.tipos.comum.valor) * _rende()
	return _pago_comuns.y / _pago_comuns.x

## Quanto cada pixel recolhido rende no quadro atual.
func _rende() -> float:
	return _vale_a_mao() * float(prog.atual().valor) * prog.efeito("peneira") * prog.efeito("fina") * prog.efeito("poucos")

func _tocou(m: Mancha) -> void:
	conquistas.tocou()
	if fase != RUN or not licoes.castiga():
		return
	var s := prog.efeito("luva") * (1.5 if m.firme else 1.0)
	solvente -= s
	pincel.ferido = 1.0
	_tremor = 11.0
	Direcional.vibrar(0.35, 0.12)
	manchas.texto(_pos, tr("RUN_MENOS_SEGUNDOS") % _virgula(s), Manchas.PERIGO)
	_faiscas(_pos, Manchas.PERIGO, 18, 0)
	musica._som("golpe", -1.0, 0.45)
	if prog.niveis.reflexo > 0:
		manchas.revidar(_pos, _forca * prog.efeito("reflexo"))

func _onda_nova(n: int) -> void:
	conquistas.onda_nova(n)
	_ganho_onda = ganho
	if n % ONDAS_GUARDA == 0:
		_guardar_run()
	if manchas.chefe == null:
		_avisar(tr("RUN_ONDA") % n)

func _onda_limpa(_n: int) -> void:
	conquistas.onda_limpa()
	var b := roundf((ganho - _ganho_onda) * prog.efeito("premio"))
	ganho += b
	solvente = minf(solvente + float(prog.ondas.onda_limpa_solvente), maxf(solvente_cheio, solvente))
	manchas.texto(_pos + Vector2(0, -90), tr("RUN_ONDA_LIMPA") if b < 1.0 else tr("RUN_ONDA_LIMPA_MAIS") % Progresso.numero(b), Color("ffd05c"))
	musica.pista()

func _acordar_no() -> void:
	var a: Array = prog.atual().no
	manchas.soltar_no(Vector2(a[0] + a[2] * 0.5, a[1] + a[3] * 0.5) * LADO, prog.atual().vida_no, prog.atual().get("chefe", "no"), prog.ficha().no_vida)
	_avisar(tr("RUN_NO_ACORDOU"), Manchas.ANIL)
	musica._som("estouro", -5.0, 0.4)

func _virgula(v: float) -> String:
	return Idioma.decimal(v).trim_suffix(Idioma.DECIMAL[Idioma.atual] + "0")

## Cada luz persegue a mancha mais próxima que outra luz ainda não escolheu.
func _mover_luzes(dt: float) -> void:
	var tomadas := {}
	for i in _luzes.size():
		var alvo := _pos + Vector2(160, 0).rotated(TAU * i / _luzes.size())
		var perto := INF
		var escolhida: Mancha = null
		for m in manchas.lista:
			var d := m.p.distance_to(_luzes[i]) + m.p.distance_to(_pos) * 0.4
			if m.nasce <= 0.0 and not m.molhada and not tomadas.has(m) and m.ocupa and d < perto and m.p.distance_to(_pos) > _meia * LADO:
				perto = d
				escolhida = m
		if escolhida:
			tomadas[escolhida] = true
			alvo = escolhida.p
		_luzes[i] = _luzes[i].move_toward(alvo, dt * 420.0 * _verbo.luzligeira)

## Lupa: as pistas ainda cobertas brilham perto do cursor.
func _farejar() -> void:
	manchas.pistas.clear()
	if _verbo.lupa < 1.0:
		return
	var lista: Array = prog.atual().pistas
	for i in lista.size():
		if i in prog.ficha().pistas:
			continue
		var a: Array = lista[i].area
		var c := Vector2(a[0] + a[2] * 0.5, a[1] + a[3] * 0.5) * LADO
		var k := clampf(1.6 - c.distance_to(_pos) / 300.0, 0.0, 1.0)
		if k > 0.0:
			manchas.pistas.append([c, k])

## Últimos segundos: a borda escurece, o baixo recua e um toque seco marca cada segundo.
func _apertar() -> void:
	var resta := solvente / _evapora()
	if _evapora() > 1.0:
		licoes.explicar("evapora")
	var s := clampf(1.0 - resta / 6.0, 0.0, 1.0)
	parede.param("seco", s)
	musica.secando = s
	var seg := ceili(resta)
	if seg != _aperto and seg <= 5 and seg > 0:
		_aperto = seg
		musica._som("moeda", -12.0, 0.42)

func _procurar_pistas() -> void:
	var f := prog.ficha()
	var lista: Array = prog.atual().pistas
	var na_run := simula or fase != FECHANDO   # a limpeza final paga, mas deixa a pista para procurar na parede da casa
	for i in lista.size():
		if i in f.pistas:
			continue
		var a: Array = lista[i].area
		var vistos := 0
		for y in range(int(a[1]), int(a[1] + a[3])):
			for x in range(int(a[0]), int(a[0] + a[2])):
				if parede.estado[(y * Parede.LARG + x) * 4 + 1] > 1.5:
					vistos += 1
		if vistos >= a[2] * a[3] * 0.75:
			var bonus := BONUS_PISTA * _rende()
			ganho += bonus
			if not na_run:
				continue
			f.pistas.append(i)
			conquistas.conferir()
			_pistas_novas.append(i)
			licoes.dizer("pista")
			_avisar("%s  +%s" % [lista[i].nome, Progresso.numero(roundf(bonus))], Color("4fcdbf"))
			musica.pista()
			var c := Vector2(a[0] + a[2] * 0.5, a[1] + a[3] * 0.5) * LADO
			for k in 26:
				part.soltar(c, Vector2.from_angle(randf() * TAU) * randf_range(200, 700), Color("4fcdbf") if k % 2 else Color("fff1d6"), randf_range(7, 14), randf_range(0.6, 1.2), k % 3 == 0)

func _acabou_solvente() -> void:
	if licoes.segura(ganho):
		solvente = solvente_cheio * 0.2
		_aperto = -1
		return
	if _folegos > 0:
		_folegos -= 1
		solvente = minf(prog.efeito("folego") * _evapora(), solvente_cheio)      # os segundos do pote valem inteiros
		_aperto = -1
		manchas.texto(_pos, tr("RUN_FOLEGO"), Manchas.AGUA)
		_faiscas(_pos, Manchas.AGUA, 40, 0)
		musica.pista()
		return
	_secou()

## O menos que uma rodada paga. Só a Esponja limpa para quem não estoura nada, e sem isto essa pessoa travava sem comprar.
## Vale a maior das duas contas, nunca a soma: quem estoura manchas ganha muito mais do que isto.
## A vitória fica de fora: a limpeza final já paga, e contaria a tela inteira como limpa nesta run.
func _minimo() -> float:
	if fase != RUN:
		return 0.0
	var m: Dictionary = prog.ondas.minimo
	var limpou := maxf(0.0, parede.progresso() - _limpo_antes)
	if manchas.chefe:                  # com a crosta acordada quase não há o que limpar: conta o tempo de luta e o dano
		limpou += _t_seca * float(m.luta)
		# ela volta inteira na run seguinte: sem pagar pelo dano, quem joga distraído nunca juntava força para vencê-la
		limpou += (1.0 - manchas.chefe.hp / manchas.chefe.cheio) * float(m.crosta)
	else:                              # perto do fim da parte quase tudo já está limpo: conta o tempo de rodada
		limpou = maxf(limpou, _t_run * float(m.tempo))
	return roundf(limpou * float(m.parte) * float(prog.atual().valor) * float(prog.atual().dureza))

func _encerrar() -> float:
	var f := prog.ficha()
	var p := parede.progresso()
	_bagagem = roundf(ganho * prog.efeito("bagagem") * manchas.onda)
	ganho = maxf(ganho + _bagagem, _minimo())
	f.runs += 1
	f.segundos += _t_run
	f.onda = maxi(f.onda, manchas.onda)
	f.limpo = p
	f.camadas = parede.camadas()
	prog.contar_rodada()
	f.no_vida = 1.0                    # o nó que sobrou volta inteiro na run seguinte (pedido de Jota)
	prog.pixels += roundf(ganho)
	prog.total += roundf(ganho)
	prog.anil += ganho_anil
	return p

## Grava como se a run acabasse agora, sem acabar com ela: quem fecha o jogo no meio volta para a bancada com o que já fez.
func _guardar_run() -> void:
	if not prog.grava or not fase in [RUN, FECHANDO, NO]:
		return
	if licoes.segura(ganho) or (maxf(ganho, _minimo()) < 1.0 and manchas.chefe == null):      # a primeira run ensina de novo, e a que nem começou não conta
		return
	var f := prog.ficha()
	var ficha_antes := f.duplicate()
	var antes := [prog.pixels, prog.total, prog.anil, ganho]
	_encerrar()
	if fase != RUN and f.no and not prog.revendo():
		f.no_vida = 0.0            # ele já caiu: na volta basta um golpe, e a pessoa vê a vitória inteira
	prog.salvar()
	f.merge(ficha_antes, true)
	prog.contar_rodada()
	prog.pixels = antes[0]
	prog.total = antes[1]
	prog.anil = antes[2]
	ganho = antes[3]

func _secou() -> void:
	solvente = 0.0
	var antes: int = prog.ficha().onda
	var p := _encerrar()
	_resumir(antes)
	if p >= 0.5 and not prog.ficha().metade and prog.atual().carta_metade != "":
		prog.ficha().metade = true
		atelie.carta = prog.atual().carta_metade
	prog.salvar()
	musica.secou()
	musica.modo = Musica.LOJA
	parede.param("seco", 0.0)
	if not prog.revendo():
		parede.retratar()
	_t_fase = 0.0
	fase = SECANDO
	_soltar_manchas()
	if simula:
		print("RUN tela=%d run=%d limpo=%.3f onda=%d dur=%.0f ganho=%.0f anil=%d no=%.2f compras=%d min=%.1f sujo=%s niveis=%s" % [prog.quadro + 1, prog.ficha().runs, p, manchas.onda, _t_run, ganho, prog.anil, manchas.chefe.hp / manchas.chefe.cheio if manchas.chefe else -1.0, _compras, _t_sim / 60.0, _faixas(), _arvore()])

## O que a bancada conta da rodada que acabou.
func _resumir(antes: int) -> void:
	atelie.fracao_antes = _limpo_antes if not prog.revendo() else 1.0
	atelie.pistas_novas = _pistas_novas
	atelie.carta = ""
	var s := (tr("RESUMO_RECORDE") if manchas.onda > antes and antes > 0 else tr("RESUMO")) % [manchas.onda, _estouros, Progresso.numero(roundf(ganho))]
	if ganho_anil > 0:
		s += tr("RESUMO_ANIL") % ganho_anil
	if _bagagem > 0.0:
		s += tr("RESUMO_BAGAGEM") % Progresso.numero(_bagagem)
	atelie.resumo = s if prog.quadro > 0 or prog.ficha().runs > 1 else tr("LICAO_LIMPO")

func _soltar_manchas() -> void:
	manchas.parar()
	manchas.visible = false
	ferramentas.parar()
	mare.recolher()
	pano.cair()
	musica.mar(0.0)
	pincel.visible = false
	_painel.visible = false
	for m in manchas.lista:
		_faiscas(m.p, m.cor, 5, 0)

func _parando() -> void:
	if _t_fase > T_PAUSA:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		fase = MENU
		if prog.revendo():
			_restaurar()
		atelie.abrir(Atelie.LOJA)

## Fim da rodada num quadro pronto: a tinta sai de cena e a pintura guardada volta.
func _restaurar() -> void:
	prog.descobrir()
	parede.sujar(prog.ficha().camadas)
	parede.retratar()
	musica.modo = Musica.LOJA

func _venceu_no(p: Vector2) -> void:
	fase = FECHANDO
	_t_fase = 0.0
	_raio = 0.0
	_centro_onda = p / LADO
	_tremor = 16.0
	Direcional.vibrar(0.6, 0.45)
	if prog.atual().has("no"):
		conquistas.no_caiu()
		_faiscas(p, Manchas.ANIL, 90, 0)
	_soltar_manchas()
	parede.param("seco", 0.0)
	musica.modo = Musica.COMPLETO
	musica._som("estouro", -4.0, 0.6)
	_t_aviso = 0.0

func _fechar(dt: float) -> void:
	_raio += dt * 44.0
	parede.param("onda", Vector3(_centro_onda.x, _centro_onda.y, _raio))
	parede.varrer(_centro_onda, _raio)
	_estourar(parede.quebrados, _centro_onda, 1.2)
	if _raio > 125.0:
		_procurar_pistas()
		parede.param("onda", Vector3(0, 0, -100))
		if not prog.atual().has("no"):
			_concluir()
			return
		fase = NO
		_t_no = musica.duracao_no()
		_t_fase = 0.0
		parede.dissolver(0.0)
		musica.segredo()

## Tudo limpo menos o lugar do nó: ele se dissolve devagar, e só então o quadro está restaurado.
func _soltar_no() -> void:
	var t := (_t_fase - 0.7) / _t_no
	if t <= 0.0:
		return
	parede.dissolver(t)
	if not simula:
		for i in parede.quebrados:
			if randf() < 0.5:
				part.soltar(Vector2(i % Parede.LARG + 0.5, i / Parede.LARG + 0.5) * LADO, Vector2(randf_range(-60, 60), randf_range(-190, -40)), parede.cor_falsa[i].lightened(0.2), randf_range(6, 12), randf_range(0.7, 1.4), false)
	if t >= 1.0:
		_concluir()

func _concluir() -> void:
	musica.final()
	_encerrar()
	if simula:
		print("VENCEU tela=%d runs=%d onda=%d luta=%.1f sobra=%.1f min=%.1f total=%.0f compras=%d saldo=%d,%d,%d arvore=%s" % [prog.quadro + 1, prog.ficha().runs, manchas.onda, _t_luta, solvente, _t_sim / 60.0, prog.total, _compras, prog.pixels, prog.anil, prog.tinta, _arvore()])
	_t_luta = 0.0
	if prog.revendo():
		_limpou_de_novo()
		return
	var tela: Array = prog.atual().tela
	if tela[0] == tela[1]:
		prog.tinta += 1                # quadro inteiro restaurado: a cor dele abre uma ferramenta
	prog.quadro += 1
	conquistas.conferir()
	prog.salvar()
	fase = VENCEU
	_painel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if prog.terminou():
		atelie.final.continua = true
		atelie.abrir(Atelie.FINAL)     # o último quadro não tem placa nem tinta: vem o silêncio, a carta e os créditos
		return
	atelie.abrir(Atelie.VITORIA)
	atelie.idade = -1.6            # deixa a pintura sozinha na tela por um instante

## Sem carta, tinta nem quadro seguinte: tudo isso já veio na primeira vez.
func _limpou_de_novo() -> void:
	_resumir(prog.ficha().onda)
	prog.salvar()
	_painel.visible = false
	_t_fase = 0.0
	fase = SECANDO

func _faiscas(p: Vector2, cor: Color, n: int, moedas: int) -> void:
	if simula:
		return
	for k in n:
		part.soltar(p, Vector2.from_angle(randf() * TAU) * randf_range(120, 760), cor if k % 3 else cor.lightened(0.5), randf_range(5, 14), randf_range(0.35, 0.9), false)
	for k in moedas:
		part.soltar(p, Vector2.from_angle(randf() * TAU) * randf_range(200, 600), Color("ffd05c"), randf_range(9, 14), 1.0, true)

func _estourar(lista: PackedInt32Array, centro: Vector2, forca: float) -> void:
	if simula:
		return
	# muitos blocos de uma vez: menos partículas por bloco, para o total ficar parecido
	var por_bloco := 2 if lista.size() < 60 else 1
	for i in lista:
		var c := Vector2(i % Parede.LARG + 0.5, i / Parede.LARG + 0.5)
		var fora := (c - centro)
		var dir := fora.normalized() if fora.length() > 0.3 else Vector2.UP
		var revelou_falsa := parede.estado[i * 4 + 1] < 1.5
		for k in por_bloco:
			var cor := parede.cor_verdadeira[i]
			if revelou_falsa:
				# quase tudo azul, com um vazamento da cor que ainda está escondida
				if randf() < 0.82:
					cor = parede.cor_falsa[i].lerp([Color("4474a0"), Color("8db5d8"), Color("e2effa")][randi() % 3], 0.6)
			elif randf() < 0.25:
				cor = [Color("ffd05c"), Color("4fcdbf"), Color("fff1d6")][randi() % 3]
			var v := dir.rotated(randf_range(-0.8, 0.8)) * randf_range(160, 1150) * forca + Vector2(0, -randf_range(40, 260))
			part.soltar(c * LADO, v, cor, randf_range(5, 13) if k > 0 else randf_range(9, 16), randf_range(0.45, 1.1), k == 0 and i % 6 == 0)

func _atualizar_interface(dt: float) -> void:
	_t_aviso -= dt
	_aviso.modulate.a = clampf(_t_aviso * 3.0, 0.0, 1.0)
	if not _painel.visible:
		return
	var p := parede.progresso()
	_painel.limpo = lerpf(_painel.limpo, p, minf(1.0, dt * 12.0))
	_painel.porcento = floori(p * 100.0)
	_painel.onda = maxi(1, manchas.onda)
	_painel.com_solvente = licoes.castiga()
	_painel.solvente = solvente / solvente_cheio
	_painel.pouco = solvente / _evapora() <= 6.0
	_painel.evapora = _evapora()
	_painel.ferido = pincel.ferido
	_painel.brilho = _brilho
	_mostrado = lerpf(_mostrado, ganho, minf(1.0, dt * 6.0))
	_painel.ganho = _mostrado
	_painel.pulo = _pulo
	_painel.anil = ganho_anil
	var c := manchas.chefe
	_painel.no = clampf(c.hp / c.cheio, 0.0, 1.0) if c else -1.0
	if c:
		_painel.nome_no = tr("RUN_NO_AGUA") if c.molhada else tr("RUN_NO")
	_painel.queue_redraw()

## Computador fraco: corta o teto de partículas antes que a batida engasgue.
func _poupar(dt: float) -> void:
	_seg_lento = lerpf(_seg_lento, dt, 0.03)
	if _seg_lento > 1.0 / 45.0:
		part.teto = maxi(350, part.teto - 4)
	elif part.teto < Particulas.LIMITE:
		part.teto += 1

## Jogador automático, para testes e para calibrar a economia. --hab muda a velocidade da mão.
func _robo(dt: float) -> void:
	if _ver >= 0:
		return
	match atelie.tela:
		Atelie.CARTA:
			if atelie.idade > (0.6 if simula else 2.0):
				_seguir()
			return
		Atelie.LOJA:
			if atelie.idade > (0.1 if simula else 2.5):
				_robo_compra()
				_t_sim += 13.0 if simula else 0.0     # pausa de uma pessoa na loja
				_seguir()
			return
		Atelie.VITORIA:
			if atelie.idade > (0.1 if simula else 3.0):
				_t_sim += 10.0 if simula else 0.0
				_seguir()
			return
		Atelie.FIM, Atelie.FINAL:
			if simula or atelie.idade > 3.0:
				get_tree().quit()
			return
	if fase != RUN or _parado:
		return
	# fica a uma distância em que o quadrado alcança a mancha mais próxima e ela não alcança o centro
	var bom: Mancha = null
	var nota := INF
	var fuga := Vector2.ZERO
	for m in manchas.lista:
		var d := m.p.distance_to(_pos)
		if (m.fere or m.tipo == "poca") and m.nasce < 0.2 and d < m.meia + 60.0:
			fuga += (_pos - m.p) / maxf(d, 1.0) * (m.meia + 60.0 - d) * 3.0
		if not m.ocupa or m.molhada or m.abrigo:
			continue
		var n := d - (220.0 if m.encalhe > 0.5 else 0.0) - (260.0 if m.tipo == "gota" else 0.0) - (160.0 if m.tipo == "mestre" else 0.0) - (450.0 if m.firme else 0.0) + (500.0 if pano.esconde(m.p) else 0.0)
		if n < nota:
			nota = n
			bom = m
	var alvo := _pos
	if bom and bom.par and bom.caida <= 0.0 and bom.par.caida <= 0.0 and bom.p.distance_to(bom.par.p) > 90.0:
		alvo = (bom.p + bom.par.p) * 0.5      # entre as duas, para acertar as duas
	elif bom:
		var longe := _meia * LADO * 0.8 + bom.meia * 0.5
		var onde := bom.onde_bater()
		alvo = onde + (_pos - onde).normalized() * longe
	alvo += fuga
	if mare.ativa():                # recua da água, com um atraso de pessoa
		var foge := (3.5 if mare.estado != Mare.DESCE else 1.0)
		if _medo and mare.estado != Mare.SECA:
			foge = maxf(foge, mare.nivel - mare.alta() + 2.0)
		var e := mare.eixo()
		var linha := mare.beira(_pos, -foge)
		alvo[e] = minf(alvo[e], linha) if mare.para()[e] > 0.0 else maxf(alvo[e], linha)
	_pos = _pos.lerp(alvo.clamp(Vector2(40, 100), Vector2(1880, 1040)), 1.0 - exp(-4.5 * _hab * dt))

func _arvore() -> String:
	var r := []
	for id in prog.niveis:
		if prog.niveis[id] > 0:
			r.append("%s:%d" % [id, prog.niveis[id]])
	return ",".join(r)

## Testes: quanto falta limpar em cada sexto da parede, de cima para baixo.
func _faixas() -> String:
	var r := []
	for f in 6:
		var n := 0
		for i in range(f * 9 * Parede.LARG, (f + 1) * 9 * Parede.LARG):
			n += 1 if parede.estado[i * 4 + 1] < 1.5 and parede.no[i] == 0 else 0
		r.append("%d" % roundi(n * 100.0 / (9.0 * Parede.LARG)))
	return " ".join(r)

## Compra como uma pessoa atenta: a tinta, depois o que mais ajuda por pixel, depois o troco.
func _robo_compra() -> void:
	for volta in 200:
		var melhor := {}
		var nota := 0.0
		for x in prog.upgrades:
			if not prog.aberto(x) or prog.no_teto(x):
				continue
			var v := _ajuda(x) / prog.custo(x) * (1000.0 if x.moeda != "pixels" else 1.0)
			if prog.pode(x) and v > nota:
				nota = v
				melhor = x
		if melhor.is_empty() or not prog.comprar(melhor):
			return
		if simula:
			_compras += 1

func _ajuda(x: Dictionary) -> float:
	var p: float = x.peso[1]
	match x.peso[0]:
		"d": return p - 1.0
		"n": return (p - 1.0) * 0.5
		"g": return (p - 1.0) * 0.9
		"b": return 0.05
		"t": return p / 26.0
		"l": return p / 40.0
		"-": return 0.0
	return 0.35
