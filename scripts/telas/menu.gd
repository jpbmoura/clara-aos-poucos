class_name Menu
extends Tela
## Menu principal: a parede da casa de Helena à noite. O quadro em que o jogador está fica sob a luminária,
## e os dez, embaixo, vão ganhando cor conforme são restaurados.

signal zerar
signal da_demo                 ## trazer o progresso da demo
signal opcao_mudou             ## jogo.gd reaplica som, janela e golpes
signal creditos
signal licencas
signal parede
signal caderno
signal escolher
signal final

const GRANDE := Rect2(948, 150, 864, 486)
const LACO := ["01100000110", "11110001111", "11111011111", "11111111111", "01110101110", "00011011000", "00110001100"]

var tem_salvo := false
var lista := Lista.new()
var _pagina := ""
var _titulo := Letreiro.new("", 250, CREME, 12.0)
var _resto := Letreiro.new("", 128, OURO, 6.0)
var _grande: ImageTexture
var _pequenos: Array[ImageTexture] = []
var _prontos: Array[bool] = []
var _pos: Array[Vector3] = []          ## poeira na luz: x, y, fase
var _aviso := ""

static var _sala: Texture2D = load("res://arte/sala.png")
static var _lampada: Texture2D = load("res://arte/luminaria.png")

func _ready() -> void:
	_titulo.position = Vector2(104, 92)
	_resto.position = Vector2(112, 306)
	add_child(_titulo)
	add_child(_resto)
	add_child(lista)
	lista.position = Vector2(112, 520)
	lista.escolheu.connect(_escolheu)
	lista.passou.connect(func() -> void: musica.passar())
	lista.mudou.connect(func(id: String, v: int) -> void:
		Ajustes.mudar(id, v)
		musica.passar()
		opcao_mudou.emit()
		if id in Ajustes.REFAZ:
			_nomear()
			lista.trocar(_opcoes()))
	acaso.seed = 3
	for i in 46:
		_pos.append(Vector3(acaso.randf_range(760, 1900), acaso.randf_range(60, 1000), acaso.randf() * TAU))

func abrir() -> void:
	super()
	_nomear()
	_titulo.revelar(1.1, 0.7)
	_resto.revelar(0.9, 1.3)
	_retratar()
	_abrir_pagina("demo" if prog.parou_na_demo() != "" else "inicio", 1.7)

func refletir() -> void:
	if _pagina in ["opcoes", "conforto"]:
		lista.trocar(_opcoes())

## O nome do jogo ocupa duas linhas, cortado na vírgula.
func _nomear() -> void:
	var nome := tr("TITULO")
	_titulo.texto = nome.get_slice(", ", 0) + ","
	_resto.texto = nome.get_slice(", ", 1)

func adiantar() -> bool:
	if lista.pronta():
		return false
	idade = maxf(idade, 2.0)
	_titulo.completar()
	_resto.completar()
	lista.completar()
	return true

func _retratar() -> void:
	var ultimo := prog.quadros.size() - 1
	_grande = ImageTexture.create_from_image(Quadro.como_esta(prog.atual(), prog.ficha().camadas) if not prog.acabou() else (load(prog.quadros[ultimo].verdadeira) as Texture2D).get_image())
	_pequenos.clear()
	_prontos.clear()
	for n in range(1, 11):
		var im := Quadro.na_parede(prog, n)
		im.resize(144, 81, Image.INTERPOLATE_BILINEAR)
		_pequenos.append(ImageTexture.create_from_image(im))
		_prontos.append(Quadro.pronto(prog, n))

func _abrir_pagina(p: String, espera := 0.0) -> void:
	_pagina = p
	_aviso = ""
	lista.tam = 58
	lista.passo = 78.0
	var acao := func(id: String, texto: String) -> Dictionary: return { "id": id, "texto": texto, "tipo": "acao" }
	match p:
		"inicio":
			var r := [acao.call("jogar", tr("MENU_CONTINUAR") if tem_salvo else tr("MENU_COMECAR"))]
			if tem_salvo:
				r.append(acao.call("novo", tr("MENU_NOVO")))
			if prog.quadro > 0:
				r.insert(1, acao.call("parede", tr("MENU_PAREDE")))
			if prog.terminou():            # não há o que continuar; quem fechou o jogo no meio do final ainda pode vê-lo
				r[0] = acao.call("final", tr("MENU_FINAL"))
				r.insert(1, acao.call("escolher", tr("BOTAO_ESCOLHER")))
				r.insert(3, acao.call("caderno", tr("BOTAO_CADERNO")))      # a bancada, onde ele fica, já não se abre
			r.append(acao.call("opcoes", tr("MENU_OPCOES")))
			r.append(acao.call("creditos", tr("MENU_CREDITOS")))
			if not OS.has_feature("web"):
				r.append(acao.call("sair", tr("MENU_SAIR")))
			lista.passo = minf(78.0, 500.0 / r.size())
			lista.mostrar(r, espera)
		"opcoes", "conforto":
			var itens := _opcoes()
			lista.passo = minf(64.0, 480.0 / itens.size())
			lista.tam = mini(46, int(lista.passo * 0.88))
			lista.mostrar(itens, espera)
		"demo":
			_aviso = tr("DEMO_PERGUNTA") % prog.parou_na_demo()
			lista.mostrar([acao.call("trazer", tr("DEMO_CONTINUAR")), acao.call("voltar", tr("DEMO_DO_ZERO"))], espera)
		"novo":
			_aviso = tr("MENU_APAGAR_AVISO")
			lista.mostrar([acao.call("voltar", tr("MENU_APAGAR_NAO")), acao.call("apagar", tr("MENU_APAGAR_SIM"))], espera)
	lista.position.y = 640.0 if _aviso != "" else 520.0

## As opções da pausa e, só aqui, a porta para as licenças.
func _opcoes() -> Array:
	var r := Ajustes.pagina(self, _pagina)
	if _pagina == "conforto":
		return r
	r.insert(r.size() - 1, { "id": "licencas", "texto": tr("MENU_LICENCAS"), "tipo": "acao" })
	return r

func _escolheu(id: String) -> void:
	musica.confirmar()
	match id:
		"jogar": seguir.emit()
		"apagar": zerar.emit()
		"trazer": da_demo.emit()
		"creditos": creditos.emit()
		"licencas": licencas.emit()
		"parede": parede.emit()
		"caderno": caderno.emit()
		"escolher": escolher.emit()
		"final": final.emit()
		"sair": get_tree().quit()
		"voltar": _abrir_pagina("inicio")
		_: _abrir_pagina(id)

func clicar(p: Vector2) -> void:
	if not adiantar():
		lista.clicar(p - lista.position)

func mover(p: Vector2, apertado: bool) -> void:
	lista.mover(p - lista.position, apertado)

func abrir_opcoes() -> void:
	adiantar()
	_abrir_pagina("opcoes")

func tecla(ev: InputEvent) -> bool:
	if ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_START:
		if _pagina == "inicio":
			abrir_opcoes()
		return true
	if ev.is_action_pressed("ui_cancel") and _pagina != "inicio":
		_abrir_pagina("opcoes" if _pagina == "conforto" else "inicio")
		return true
	if ev.is_action_pressed("ui_accept") and adiantar():
		return true
	return lista.tecla(ev)

## A lâmpada pisca duas vezes antes de firmar.
func _luz() -> float:
	if idade < 0.25:
		return 0.12
	if idade < 0.33 or (idade > 0.48 and idade < 0.54):
		return 0.75
	if idade < 0.62:
		return 0.2
	return 1.0 - 0.02 * maxf(0.0, sin(idade * 1.7) * sin(idade * 5.3))

func _draw() -> void:
	var l := _luz()
	var tom := Color(l, l, l)
	draw_texture_rect(_sala, Rect2(0, 0, 1920, 1080), false, tom)
	for x in [GRANDE.position.x + 120, GRANDE.end.x - 120]:
		draw_rect(Rect2(x, 60, 3, 70), Color("140a12"))
	draw_texture_rect(_lampada, Rect2(GRANDE.get_center().x - 192, 62, 384, 84), false, tom)
	Quadro.moldura(self, GRANDE, 36, l)
	draw_texture_rect(_grande, GRANDE, false, tom)
	if not prog.acabou():
		var q := prog.atual()
		var s := tr("NOME_ANO") % [q.nome, q.ano]
		if tem_salvo:
			s += "   " + tr("BANCADA_LIMPO") % floori(prog.ficha().limpo * 100.0)
		txt(s, GRANDE.position.x, 720, 34, Color(AREIA, l * trecho(1.2, 1.8)), GRANDE.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	for i in _pequenos.size():
		var r := Rect2(954 + (i % 5) * 177, 750 + (i / 5) * 122, 144, 81)
		var forte := (1.0 if _prontos[i] else 0.72) * l * trecho(0.7 + i * 0.09, 1.1 + i * 0.09)
		if forte > 0.01:
			Quadro.moldura(self, r, 12, forte)
			draw_texture_rect(_pequenos[i], r, false, Color(forte, forte, forte))
	_poeira(l)
	# a fita de Clara entra no título depois que o jogador a encontra em O Berço
	if Quadro.pronto(prog, 2):
		_laco(Vector2(84, 100), trecho(2.0, 2.4))
	if _aviso != "":
		draw_multiline_string(fonte, Vector2(112, 532), _aviso, HORIZONTAL_ALIGNMENT_LEFT, 740, 42, -1, CREME)
	if Demo.ativa:
		txt(tr("DEMO_SELO"), 112, 500, 44, Color(AREIA, l * trecho(1.7, 2.1)))
	if lista.dica() != "":
		txt(lista.dica(), 112, 1040, 34, Color(AREIA, 0.8))
	elif _pagina == "opcoes":
		txt(tr("MENU_CONTROLE") if Direcional.no_controle else tr("MENU_TECLAS"), 112, 1040, 34, Color(AREIA, 0.8))
	elif OS.is_debug_build() and prog.grava:
		txt(tr("MENU_TESTE"), 112, 1040, 34, Color(AREIA, 0.5))

func _poeira(l: float) -> void:
	if Opcoes.suave or l < 0.9:
		return
	for p in _pos:
		var x := p.x + sin(idade * 0.21 + p.z) * 60.0
		var y := fposmod(p.y - idade * 7.0, 960.0) + 60.0
		var perto := clampf(1.0 - Vector2((x - 1380.0) * 0.8, y - 360.0).length() / 620.0, 0.0, 1.0)
		draw_rect(Rect2(snappedf(x, 3.0), snappedf(y, 3.0), 3, 3), Color(1, 0.88, 0.66, perto * (0.35 + 0.3 * sin(idade + p.z * 3.0))))

func _laco(em: Vector2, k: float) -> void:
	if k <= 0.0:
		return
	for j in LACO.size():
		for i in LACO[j].length():
			if LACO[j][i] == "1":
				var c := FITA.darkened(0.3) if i == 5 or j == 4 else FITA
				draw_rect(Rect2(em + Vector2(i, j) * 9.0, Vector2(9, 9)), Color(c, k))
