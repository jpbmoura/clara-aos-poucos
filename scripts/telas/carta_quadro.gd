class_name CartaQuadro
extends Tela
## Fecho de uma tela: a pintura fica sozinha por um instante, a placa é gravada, a carta de Helena chega e a tinta nova enche o pote.

const T_SOZINHA := 1.6         ## só a pintura na tela
const POTE := Vector2(1590, 800)
const FOLHA := Rect2(96, 640, 1190, 392)
const FOLHA_GRANDE := Rect2(96, 472, 1190, 560)     ## com o texto grande
const BOTAO := Rect2(1370, 950, 440, 84)

var papel := Papel.new()
var _placa := Plaqueta.new()
var _tinta := Letreiro.new("", 40, CREME, 4.0)
var _continua := Letreiro.new("", 64)
var _q := {}
var _meio := false             ## tela do meio do quadro: sem carta nem tinta

func _ready() -> void:
	add_child(papel)
	add_child(_placa)
	add_child(_tinta)
	add_child(_continua)
	_continua.position = Vector2(130, 950)
	_tinta.position = Vector2(1330, 872)
	_tinta.size.x = 520
	_tinta.alinha = HORIZONTAL_ALIGNMENT_CENTER
	papel.riscou.connect(func() -> void: musica.raspar(5))

func abrir() -> void:
	super()
	idade = -T_SOZINHA
	_q = prog.quadros[prog.quadro - 1]
	_meio = _q.carta == ""
	var f: Dictionary = prog.fichas[prog.quadro - 1]
	papel.visible = false
	_tinta.visible = not _meio
	_continua.visible = _meio
	_placa.gravar(Vector2(960, 12), _q.nome, int(_q.ano), int(_q.ano), (tr("PLACA_TELA") % [_q.tela[0], f.runs]) if _meio else tr("PLACA_PRONTO") % f.runs, T_SOZINHA)
	if _meio:
		_continua.texto = tr("VITORIA_CONTINUA")
		_continua.contorno = 18
		_continua.revelar(0.8, T_SOZINHA + 0.4)
		return
	var tinta: Dictionary = prog.tintas[int(_q.quadro) - 1]
	_tinta.texto = tinta.nome
	_tinta.cor = Color(tinta.cor).lightened(0.25)
	_tinta.contorno = 14
	_tinta.revelar(0.7, T_SOZINHA + 1.6)
	papel.entrar(FOLHA_GRANDE if Opcoes.texto_grande else FOLHA, tr("CARTA_TITULO"), [_q.carta], tr("ASSINATURA"), T_SOZINHA + 0.5, 40, -0.5)

func adiantar() -> bool:
	if idade < 0.0:
		return true                    # a pintura acabou de aparecer: nenhum clique da run pula isto
	if not _tudo_pronto():
		idade = maxf(idade, 2.4)
		_placa.completar()
		_tinta.completar()
		_continua.completar()
		if not _meio:
			papel.completar()
		return true
	return false

func _tudo_pronto() -> bool:
	return _continua.pronto() if _meio else papel.pronto()

func clicar(p: Vector2) -> void:
	if not adiantar() and BOTAO.has_point(p):
		seguir.emit()

func _draw() -> void:
	if idade < 0.0:
		return
	var a := trecho(0.0, 0.6)
	# o pé da tela escurece para a carta e o pote se destacarem
	for i in 12:
		draw_rect(Rect2(0, 660 + i * 35, 1920, 35), Color(FUNDO, a * 0.075 * i))
	if not _meio:
		draw_rect(Rect2(1330, 690, 520, 238), Color(FUNDO, 0.72 * a))
		_pote(trecho(1.2, 1.5), clampf((idade - 1.5) / 1.1, 0.0, 1.0))
	if _tudo_pronto():
		botao(BOTAO, tr("BOTAO_VER_QUADRO") if prog.acabou() else (tr("BOTAO_PROXIMA_TELA") if _meio else tr("BOTAO_PROXIMO_QUADRO")))

## O pote sobe vazio e a tinta do quadro enche até a borda.
func _pote(a: float, k: float) -> void:
	if a <= 0.0:
		return
	var cor := Color(prog.tintas[int(_q.quadro) - 1].cor)
	var p := POTE + Vector2(0, (1.0 - a) * 40.0)
	var c := smoothstep(0.0, 1.0, k)
	for y in range(-11, 12):
		for x in range(-11, 12):
			var d := Vector2(x, y).length()
			if d > 11.4:
				continue
			var tom := Bancada.PAPEL if d > 9.4 else Bancada.PAPEL.darkened(0.35) if d > 8.4 else Bancada.BREU
			if d <= 8.4 and y > 8.4 - 17.0 * c + sin(idade * 5.0 + x * 0.7) * 0.7 * (1.0 - k * 0.6):
				tom = cor if x + y > -7 else cor.lightened(0.3)
			draw_rect(Rect2(p + Vector2(x, y) * 6.0, Vector2(6, 6)), Color(tom, a))
