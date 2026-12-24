class_name Final
extends Tela
## O fim da história: O Ateliê fica sozinho na tela, em silêncio, chega uma única carta de Helena e entram os créditos.
## Abre quando o último nó cai e, depois disso, pelo menu. A carta está em dados/final.json.

enum { QUADRO, CARTA, NOME }

const T_SILENCIO := 4.0        ## segundos só com o quadro, a única hora em que a música para
const T_NOME := 6.5
const FOLHA := Rect2(400, 200, 1120, 680)
const FOLHA_GRANDE := Rect2(210, 60, 1500, 885)    ## com o texto grande

var continua := false          ## vem direto da run: a pintura já está na tela, no mesmo lugar, e não pode piscar
var automatico := false        ## testes e vídeos: a carta se guarda sozinha
var papel := Papel.new()
var parte := QUADRO
var _t := 0.0                  ## segundos nesta parte
var _nome := Letreiro.new("", 170, CREME, 12.0)
var _quadro: Texture2D = load("res://arte/atelie3_verdadeira.png")

func _ready() -> void:
	add_child(papel)
	papel.escrita.velocidade = 30.0        # mais devagar que as outras cartas
	papel.riscou.connect(func() -> void: musica.raspar(4))
	add_child(_nome.centrar(420))

func abrir() -> void:
	super()
	_nome.visible = false
	papel.visible = false
	_ir(QUADRO)
	musica.modo = Musica.SILENCIO

func fechar() -> void:
	super()
	continua = false

func _ir(p: int) -> void:
	parte = p
	_t = 0.0

func passo(dt: float) -> void:
	_t += dt
	match parte:
		QUADRO:
			if _t > T_SILENCIO:
				_ir(CARTA)
				musica.modo = Musica.MENU      # a música volta com a carta, só no piano
				var d: Dictionary = (load("res://dados/final.json") as JSON).data
				papel.entrar(FOLHA_GRANDE if Opcoes.texto_grande else FOLHA, tr("CARTA_TITULO"), Idioma.parte("final", d.carta), tr("ASSINATURA"), 0.2, 50)
		CARTA:
			if automatico and papel.pronto() and _t > papel.escrita.fim + 4.0:
				adiantar()
		NOME:
			if _t > T_NOME:
				seguir.emit()

func adiantar() -> bool:
	if parte != CARTA:
		return true
	if not papel.pronto():
		papel.completar()
		return true
	papel.sair()
	_ir(NOME)
	_nome.visible = true
	_nome.texto = tr("TITULO")
	_nome.revelar(1.8, 1.6)
	return true

func clicar(_p: Vector2) -> void:
	adiantar()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), FUNDO)
	var l := 1.0 if continua else trecho(0.0, 1.0)
	if parte == CARTA:
		l = lerpf(1.0, 0.4, smoothstep(0.0, 1.2, _t))
	elif parte == NOME:
		l = lerpf(0.4, 0.0, smoothstep(0.2, 1.6, _t))
	if l <= 0.0:
		return
	var r := Rect2(96, 54, 1728, 972)
	Quadro.moldura(self, r, 96, l)
	draw_texture_rect(_quadro, r, false, Color(l, l, l))
	if parte == CARTA and papel.pronto():
		dica(tr("CARTA_GUARDAR"), 990, 0.0)
