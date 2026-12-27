class_name Codigo
extends CanvasLayer
## O código da fase de testes: digitado na bancada, dá pigmento, anil e tinta. Só existe na versão de teste
## (o preset "Windows (teste)", com o recurso `teste`) e, sem o botão, no editor. Steam e demo não o criam.
## Para tirar do jogo: apague este arquivo, as linhas CODIGO_ de textos.csv e o trecho dele em jogo.gd.

signal usou(o_que: String)

const PALAVRA := "tinta"
const FUNDO := Rect2(560, 400, 800, 280)

var jogo: Node2D
var _botao := Button.new()
var _cortina := ColorRect.new()
var _caixa := LineEdit.new()
var _aviso := Label.new()
var _titulo := Label.new()

static func ligado() -> bool:
	return (OS.has_feature("teste") or OS.has_feature("editor")) and not Demo.ativa

func _ready() -> void:
	layer = 90
	var fonte: Font = load("res://fontes/Jersey15-Regular.ttf")
	_botao.position = Vector2(20, 92)
	_botao.visible = false
	var placa := StyleBoxFlat.new()            # sem ela, o texto some sobre o mapa claro da mesa
	placa.bg_color = Color(Bancada.BREU, 0.8)
	placa.set_content_margin_all(8.0)
	for estado: String in ["normal", "hover", "pressed"]:
		_botao.add_theme_stylebox_override(estado, placa)
	_botao.focus_mode = Control.FOCUS_NONE
	_botao.add_theme_color_override("font_color", Bancada.AREIA)
	_botao.add_theme_color_override("font_hover_color", Bancada.CREME)
	_botao.pressed.connect(abrir)
	add_child(_botao)
	_cortina.color = Color(Bancada.BREU, 0.75)
	_cortina.size = Vector2(1920, 1080)
	_cortina.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed:
			fechar())
	add_child(_cortina)
	var papel := ColorRect.new()
	papel.color = Bancada.MESA
	papel.position = FUNDO.position
	papel.size = FUNDO.size
	_cortina.add_child(papel)
	_caixa.position = Vector2(60, 90)
	_caixa.size = Vector2(FUNDO.size.x - 120.0, 76)
	_caixa.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caixa.max_length = 20
	_caixa.keep_editing_on_text_submit = true
	_caixa.text_submitted.connect(func(_t: String) -> void: tentar(_caixa.text))
	papel.add_child(_caixa)
	_aviso.position = Vector2(20, 190)
	_aviso.size = Vector2(FUNDO.size.x - 40.0, 60)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	papel.add_child(_aviso)
	_titulo.position = Vector2(20, 24)
	_titulo.size = Vector2(FUNDO.size.x - 40.0, 50)
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	papel.add_child(_titulo)
	for c: Array in [[_botao, 28], [_caixa, 52], [_aviso, 32], [_titulo, 38]]:
		(c[0] as Control).add_theme_font_override("font", fonte)
		(c[0] as Control).add_theme_font_size_override("font_size", c[1])
	_cortina.visible = false

func _process(_dt: float) -> void:
	var na_bancada: bool = jogo.atelie.tela == Atelie.LOJA and not jogo.prog.sem_rodada()
	_botao.visible = na_bancada and OS.has_feature("teste")
	_botao.text = tr("CODIGO_BOTAO")
	if _cortina.visible and not na_bancada:
		fechar()

## Vem antes do jogo: com a caixa aberta, nenhuma tecla ou botão do controle chega à bancada.
func _input(ev: InputEvent) -> void:
	if _cortina.visible:
		if ev.is_action_pressed("ui_cancel"):
			fechar()
			get_viewport().set_input_as_handled()
		elif ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
			get_viewport().set_input_as_handled()
	elif ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_F1 and jogo.atelie.tela == Atelie.LOJA:
		abrir()
		get_viewport().set_input_as_handled()

func abrir() -> void:
	_caixa.clear()
	_aviso.text = ""
	_titulo.text = tr("CODIGO_PEDE")
	_cortina.visible = true
	_caixa.grab_focus()

func fechar() -> void:
	_caixa.release_focus()
	_cortina.visible = false

## Enter de novo repete: a palavra fica na caixa.
func tentar(palavra: String) -> bool:
	if palavra.strip_edges().to_lower() != PALAVRA:
		_aviso.text = tr("CODIGO_ERRADO")
		return false
	var veio := presente(jogo.prog)
	jogo.prog.pixels += veio.pixels
	jogo.prog.total += veio.pixels
	jogo.prog.anil += int(veio.anil)
	jogo.prog.tinta += int(veio.tinta)
	jogo.prog.salvar()
	_aviso.text = "+%s   +%s   +%s" % [tr("MOEDA_PIXELS") % Progresso.numero(veio.pixels), tr("MOEDA_ANIL") % Progresso.numero(veio.anil),
		(tr("MOEDA_TINTA_1") if veio.tinta == 1.0 else tr("MOEDA_TINTA_N")) % int(veio.tinta)]
	usou.emit("CÓDIGO usado: +%s de pigmento, +%d de anil, +%d de tinta" % [Progresso.numero(veio.pixels), veio.anil, veio.tinta])
	return true

## De cada moeda, o que falta para encher todos os potes à vista: serve do primeiro quadro ao último.
## Se nenhum pote à vista usa a moeda, vale o preço do mais barato que ainda vai aparecer.
static func presente(prog: Progresso) -> Dictionary:
	var soma := { "pixels": 0.0, "anil": 0.0, "tinta": 0.0 }
	var barato := { "pixels": INF, "anil": INF, "tinta": INF }
	for x: Dictionary in prog.upgrades:
		if prog.no_teto(x):
			continue
		var c := float(prog.custo(x))
		barato[x.moeda] = minf(barato[x.moeda], c)
		if prog.visivel(x):
			soma[x.moeda] += _para_encher(prog, x)
	for m: String in soma:
		if soma[m] == 0.0 and barato[m] < INF:
			soma[m] = barato[m]
	return soma

static func _para_encher(prog: Progresso, x: Dictionary) -> float:
	var tinha: int = prog.niveis[x.id]
	var soma := 0.0
	while not prog.no_teto(x):
		soma += prog.custo(x)
		prog.niveis[x.id] += 1
	prog.niveis[x.id] = tinha
	return soma
