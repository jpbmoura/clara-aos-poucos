class_name Cartao
extends Control
## O cartão de uma novidade, por cima da rodada congelada: desenho, nome e o que fazer (texto em novidades.gd).
## Fica na metade da tela em que não está o que ele explica, e deixa esse lugar aceso.

const LARG := 1240.0
const MARGEM := 40.0
const RETRATO := 260.0
const ALTO_TITULO := 76.0
const PE := 74.0               ## faixa do convite para clicar
const TOPO := 72.0
const FUNDO_DA_TELA := 980.0
const TAM := 44
const NADA := Rect2()

var desenho: DesenhoManchas
var _titulo := ""
var _linhas: Array[String] = []
var _tam := TAM
var _passo := 0.0
var _mancha: Mancha            ## de quem é o retrato; nula nas regras
var _foco := NADA              ## o lugar aceso, em pixels da tela
var _idade := 0.0

func _init() -> void:
	size = Vector2(1920, 1080)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func mostrar(ficha: Array[String], mancha: Mancha, foco: Rect2) -> void:
	_mancha = mancha
	_foco = foco
	_titulo = ficha[0]
	_tam = Letra.alvo(TAM, 52)
	_passo = _tam * 1.2
	_linhas = Idioma.linhas(ficha[1], Tela.fonte, _tam, _largura_do_texto())
	_idade = 0.0
	visible = true

func _largura_do_texto() -> float:
	return LARG - MARGEM * 2.0 - (RETRATO if _mancha else 0.0)

func caixa() -> Rect2:
	var alto := MARGEM + ALTO_TITULO + _linhas.size() * _passo + PE
	if _mancha:
		alto = maxf(alto, RETRATO + MARGEM * 2.0)
	var em_cima := _foco != NADA and _foco.get_center().y > size.y * 0.5
	return Rect2((size.x - LARG) * 0.5, TOPO if em_cima else FUNDO_DA_TELA - alto, LARG, alto)

func _process(dt: float) -> void:
	if visible:
		_idade += dt
		queue_redraw()

func _draw() -> void:
	var a := minf(1.0, _idade * 6.0)
	_veu(Color(Tela.FUNDO, 0.66 * a))
	var r := caixa()
	draw_rect(Rect2(r.position + Vector2(8, 10), r.size), Color(Tela.FUNDO, 0.5 * a))
	draw_rect(r, Color(Color("241318"), 0.97 * a))
	draw_rect(r, Color(Color("d69246"), a), false, 6.0)
	var x := r.position.x + MARGEM
	if _mancha:
		var meio := Vector2(x + RETRATO * 0.5 - 20.0, r.get_center().y)
		desenho.retrato(self, _mancha, meio, RETRATO, _idade, a)
		x += RETRATO
	var y := r.position.y + MARGEM
	_escrever(_titulo, x, y + 50.0, 64, Color(Tela.OURO, a))
	for k in _linhas.size():
		_escrever(_linhas[k], x, y + ALTO_TITULO + _tam * 0.8 + k * _passo, _tam, Color(Tela.CREME, a))
	var convite := tr("NOVA_SEGUIR")
	var larg := Letra.largura(Tela.fonte, convite, 36)
	_escrever(convite, r.end.x - MARGEM - larg, r.end.y - 28.0, 36, Color(Tela.OURO, a * (0.72 + 0.28 * sin(_idade * 3.2))))

func _escrever(s: String, x: float, y: float, tam: int, cor: Color) -> void:
	draw_string(Tela.fonte, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)

## Escurece tudo menos o foco, que ganha cantos dourados.
func _veu(cor: Color) -> void:
	if _foco == NADA:
		draw_rect(Rect2(Vector2.ZERO, size), cor)
		return
	var f := _foco.intersection(Rect2(Vector2.ZERO, size))
	draw_rect(Rect2(0, 0, size.x, f.position.y), cor)
	draw_rect(Rect2(0, f.end.y, size.x, size.y - f.end.y), cor)
	draw_rect(Rect2(0, f.position.y, f.position.x, f.size.y), cor)
	draw_rect(Rect2(f.end.x, f.position.y, size.x - f.end.x, f.size.y), cor)
	var braco := minf(30.0, minf(f.size.x, f.size.y) * 0.4)
	for canto: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var p := f.position + f.size * canto
		var para := Vector2.ONE - canto * 2.0
		draw_rect(Rect2(p, Vector2(braco, 6) * para).abs(), Color(Tela.OURO, cor.a * 1.5))
		draw_rect(Rect2(p, Vector2(6, braco) * para).abs(), Color(Tela.OURO, cor.a * 1.5))
