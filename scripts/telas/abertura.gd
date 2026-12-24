class_name Abertura
extends Tela
## Começo do jogo: o ateliê em 1995, o envelope de Helena sobre a mesa e a carta escrita na frente do jogador.

const T_MESA := 4.4            ## segundos até a luz da mesa acender
const FOLHA := Rect2(400, 56, 1120, 940)
const FOLHA_GRANDE := Rect2(210, 56, 1500, 940)     ## com o texto grande
const BOCA := 416.0            ## altura da abertura do envelope na tela

var papel := Papel.new()
var _ano := Letreiro.new("", 210, CREME, 12.0)
var _lugar := Letreiro.new("", 60, OURO)
var _abriu := -1.0             ## instante em que o envelope foi aberto
var _leu := -1.0               ## instante em que a carta foi guardada
var _mesa: Texture2D = load("res://arte/mesa.png")
var _fechado: Texture2D = load("res://arte/envelope.png")
var _aberto: Texture2D = load("res://arte/envelope_aberto.png")

func _ready() -> void:
	add_child(_ano.centrar(380))
	add_child(_lugar.centrar(610))
	add_child(papel)
	papel.riscou.connect(func() -> void: musica.raspar(5))

func abrir() -> void:
	super()
	_abriu = -1.0
	_leu = -1.0
	papel.visible = false
	_ano.texto = tr("ABERTURA_ANO")
	_lugar.texto = tr("ABERTURA_LUGAR")
	_ano.revelar(1.0, 0.5)
	_lugar.revelar(0.8, 1.3)

func adiantar() -> bool:
	if _leu >= 0.0:
		return true
	if idade < T_MESA:
		_ano.sumir(0.3)
		_lugar.sumir(0.3)
		idade = T_MESA
		return true
	if _abriu < 0.0:
		if idade > T_MESA + 1.2:
			_abriu = idade
			musica.passar()
		return true
	if not papel.visible:
		return true
	if not papel.pronto():
		papel.completar()
		return true
	papel.sair()
	_leu = idade
	return true

func clicar(_p: Vector2) -> void:
	adiantar()

func passo(_dt: float) -> void:
	if idade > T_MESA - 1.1 and idade < T_MESA and _ano.pronto():
		_ano.sumir(0.7)
		_lugar.sumir(0.6)
	if _abriu > 0.0 and _leu < 0.0 and not papel.visible and idade > _abriu + 1.1:
		papel.entrar(FOLHA_GRANDE if Opcoes.texto_grande else FOLHA, prog.abertura.titulo, [prog.abertura.texto, prog.abertura.ps], tr("ASSINATURA"))
	if _leu > 0.0 and idade > _leu + 0.8:
		seguir.emit()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), FUNDO)
	var l := trecho(T_MESA, T_MESA + 0.5) * (1.0 - (trecho(_leu, _leu + 0.7) if _leu > 0.0 else 0.0))
	if l <= 0.0:
		return
	draw_texture_rect(_mesa, Rect2(0, 0, 1920, 1080), false, Color(l, l, l))
	if _abriu < 0.0:
		var k := pousar((idade - T_MESA - 0.4) / 0.8)
		_envelope(_fechado, lerpf(1100.0, 248.0, k) + sin(idade * 1.6) * 3.0, l)
		dica(tr("ABERTURA_ABRIR"), 1010, T_MESA + 1.4)
		return
	# a folha sobe de dentro do envelope, que depois cai para fora da mesa
	var v := idade - _abriu
	var sobe := smoothstep(0.15, 0.7, v)
	var cai := smoothstep(0.75, 1.25, v)
	var y := 248.0 + cai * 900.0
	if v < 1.25:
		_envelope(_aberto, y, l)
		draw_rect(Rect2(660, y + BOCA - 248.0 + 12.0 - 330.0 * sobe, 600, 330.0 * sobe), Color("f3e6cb"))
		draw_rect(Rect2(660, y + BOCA - 248.0 + 12.0 - 330.0 * sobe, 600, 6), Color("fff8e4"))
	if papel.visible and papel.pronto() and _leu < 0.0:
		dica(tr("CARTA_GUARDAR"), 1050, _abriu)

func _envelope(t: Texture2D, y: float, l: float) -> void:
	draw_rect(Rect2(618, y + 186, 720, 432), Color(Bancada.BREU, 0.55 * l))
	draw_texture_rect(t, Rect2(600, y, 720, 600), false, Color(l, l, l))
