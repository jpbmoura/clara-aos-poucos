class_name Mare
extends ColorRect
## A maré de A Praia: entra e recua no compasso da música, uma vez por baixo e outra por cima. Medidas em blocos.
## nivel, baixa e alta são contados a partir do lado seco: 0 é a borda oposta à água, 54 a borda de onde ela vem.

enum { SECA, AVISO, SOBE, CHEIA, DESCE }
const LONGE := 999.0
const BAIXO := 1
const CIMA := -1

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

## primeiro: lado da primeira maré da run. O jogo alterna, para runs curtas também verem os dois.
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
	nivel = d.baixa if ativa() else LONGE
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
	lado = _primeiro if _ciclos % 2 == 0 else -_primeiro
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
	nivel = lerpf(d.baixa, d.alta, k)
	_mat.set_shader_parameter("nivel", nivel)
	_mat.set_shader_parameter("de_cima", 1.0 if lado == CIMA else 0.0)
	_mat.set_shader_parameter("agora", t)
	_mat.set_shader_parameter("aviso", 1.0 if estado == AVISO else 0.0)
	_mat.set_shader_parameter("alta", float(d.alta))
	_mat.set_shader_parameter("descendo", 1.0 if estado == DESCE else 0.0)
	if estado == SOBE and antes != SOBE:
		voltas += 1
		return true
	return false

func recolher() -> void:
	visible = false

## Quantos blocos o ponto (x, y) está dentro da água; negativo é a distância até ela. A mesma conta está em mare.gdshader.
func fundo(x: float, y: float) -> float:
	if not ativa():
		return -LONGE
	return (y if lado == BAIXO else Parede.ALT - y) - nivel - _onda(x)

## Linha y da beira da água na coluna x; mais > 0 anda para dentro da água.
func beira(x: float, mais := 0.0) -> float:
	var h := nivel + _onda(x) + mais
	return h if lado == BAIXO else Parede.ALT - h

func _onda(x: float) -> float:
	return sin(x * 0.35 + tempo * 1.3) * 0.7 + sin(x * 0.13 - tempo * 0.8) * 0.9

## p em pixels da tela. folga > 0 pede que o ponto esteja mais fundo.
func molha(p: Vector2, folga := 0.0) -> bool:
	return fundo(p.x / Parede.LADO, p.y / Parede.LADO) > folga
