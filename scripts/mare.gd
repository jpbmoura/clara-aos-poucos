class_name Mare
extends ColorRect
## A maré de A Praia: entra e recua no compasso da música, por um lado de cada vez. Medidas em blocos.
## nivel é contado a partir do lado seco: 0 é a borda oposta à água. baixa e alta vêm dos dados para uma tela de 54 blocos
## de altura; pelos lados, que têm 96, esticam na mesma proporção.

enum { SECA, AVISO, SOBE, CHEIA, DESCE }
const LONGE := 999.0
enum { BAIXO, DIREITA, CIMA, ESQUERDA }      ## na ordem em que se revezam
const PARA: Array[Vector2] = [Vector2.DOWN, Vector2.RIGHT, Vector2.UP, Vector2.LEFT]

var d: Dictionary = {}         ## dados/quadros.json, campo "mare"; vazio = quadro sem maré
var nivel := LONGE             ## altura média da água
var estado := SECA
var voltas := 0                ## quantas marés já subiram nesta run
var lado := BAIXO              ## de onde vem a água deste ciclo
var _primeiro := BAIXO
var pressa := 1.0              ## quanto o próximo ciclo corre mais que o normal; muda só na virada, para não dar salto
var _ritmo := 1.0
var _inicio := 0.0             ## batida em que o ciclo atual começou
var _ciclos := 0
var tempo := 0.0
var _mat: ShaderMaterial

func _init() -> void:
	size = Vector2(Parede.LARG, Parede.ALT) * Parede.LADO
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://scripts/mare.gdshader")
	material = _mat

func ativa() -> bool:
	return not d.is_empty()

## primeiro: lado da primeira maré da run. O jogo anda um a cada run, para runs curtas também verem todos.
func preparar(dados: Dictionary, primeiro := BAIXO) -> void:
	d = dados
	_primeiro = primeiro
	lado = primeiro
	voltas = 0
	pressa = 1.0
	_ritmo = 1.0
	_inicio = 0.0
	_ciclos = 0
	estado = SECA
	nivel = float(d.baixa) * _estica() if ativa() else LONGE
	visible = ativa()

## batida: batidas desde o começo da run. Devolve true no instante em que a água começa a subir.
func passo(batida: float, t: float) -> bool:
	if not ativa():
		return false
	tempo = t
	var b := maxf(0.0, (batida - _inicio) * _ritmo)
	if b >= d.ciclo:
		_inicio += float(d.ciclo) / _ritmo
		_ciclos += 1
		_ritmo = pressa
		b = maxf(0.0, (batida - _inicio) * _ritmo)
	lado = (_primeiro + _ciclos) % PARA.size()
	var antes := estado
	var sobe: float = d.seca
	var cheia: float = sobe + d.sobe
	var desce: float = cheia + d.cheia
	var k := 0.0
	if b < sobe:
		estado = AVISO if b > sobe - 4.0 else SECA
	elif b < cheia:
		estado = SOBE
		k = smoothstep(0.0, 1.0, (b - sobe) / d.sobe)
	elif b < desce:
		estado = CHEIA
		k = 1.0
	else:
		k = 1.0 - smoothstep(0.0, 1.0, (b - desce) / d.desce)
		estado = DESCE if k > 0.0 else SECA
	nivel = lerpf(d.baixa, d.alta, k) * _estica()
	_mat.set_shader_parameter("nivel", nivel)
	_mat.set_shader_parameter("lado", lado)
	_mat.set_shader_parameter("agora", t)
	_mat.set_shader_parameter("aviso", 1.0 if estado == AVISO else 0.0)
	_mat.set_shader_parameter("alta", alta())
	_mat.set_shader_parameter("descendo", 1.0 if estado == DESCE else 0.0)
	if estado == SOBE and antes != SOBE:
		voltas += 1
		return true
	return false

func recolher() -> void:
	visible = false

## Direção que entra na água, a partir do lado seco.
func para() -> Vector2:
	return PARA[lado]

## O eixo em que a água anda: 0 para os lados, 1 para cima e para baixo.
func eixo() -> int:
	return 0 if lado in [DIREITA, ESQUERDA] else 1

func _tamanho() -> float:
	return Parede.LARG if eixo() == 0 else Parede.ALT

func _estica() -> float:
	return _tamanho() / Parede.ALT

## Até onde a água chega quando está cheia, contado do lado seco.
func alta() -> float:
	return float(d.alta) * _estica()

## Quantos blocos o ponto (x, y) está dentro da água; negativo é a distância até ela. A mesma conta está em mare.gdshader.
func fundo(x: float, y: float) -> float:
	if not ativa():
		return -LONGE
	match lado:
		BAIXO: return y - nivel - _onda(x)
		CIMA: return Parede.ALT - y - nivel - _onda(x)
		DIREITA: return x - nivel - _onda(y)
	return Parede.LARG - x - nivel - _onda(y)

## Onde fica a beira da água, no eixo dela, à altura do ponto p; em pixels da tela. mais > 0 anda para dentro da água.
func beira(p: Vector2, mais := 0.0) -> float:
	var h := nivel + _onda(p[1 - eixo()] / Parede.LADO) + mais
	return (h if lado in [BAIXO, DIREITA] else _tamanho() - h) * Parede.LADO

func _onda(x: float) -> float:
	return sin(x * 0.35 + tempo * 1.3) * 0.7 + sin(x * 0.13 - tempo * 0.8) * 0.9

## p em pixels da tela. folga > 0 pede que o ponto esteja mais fundo.
func molha(p: Vector2, folga := 0.0) -> bool:
	return fundo(p.x / Parede.LADO, p.y / Parede.LADO) > folga
