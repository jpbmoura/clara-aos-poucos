class_name Letreiro
extends Control
## Uma ou mais linhas de texto que se limpam bloco a bloco. Serve para títulos, avisos e placas.

var texto := "":
	set(v):
		texto = v
		_medir()
var tam := 60
var cor := Tela.CREME
var contorno := 0
var alinha := HORIZONTAL_ALIGNMENT_LEFT
var fonte: Font = Tela.fonte
var t := 0.0
var _vai := 0.0                ## velocidade: positiva limpa, negativa cobre
var _espera := 0.0
var _mat := ShaderMaterial.new()

func _init(escrito := "", altura := 60, tinta := Tela.CREME, bloco := 6.0) -> void:
	tam = altura
	cor = tinta
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat.shader = load("res://scripts/telas/letreiro.gdshader")
	_mat.set_shader_parameter("bloco", bloco)
	_mat.set_shader_parameter("t", 0.0)
	material = _mat
	texto = escrito

## Ocupa a largura toda da tela, centrado na altura y.
func centrar(y: float) -> Letreiro:
	position = Vector2(0, y)
	size.x = 1920
	alinha = HORIZONTAL_ALIGNMENT_CENTER
	_medir()
	return self

func _medir() -> void:
	var l := fonte.get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam)
	# a varredura corre pela largura do texto, mesmo quando ele está no meio de uma faixa larga
	_mat.set_shader_parameter("tamanho", Vector2(l.x if alinha == HORIZONTAL_ALIGNMENT_LEFT else (size.x + l.x) * 0.5, l.y))
	queue_redraw()

func revelar(dura := 0.9, espera := 0.0) -> void:
	t = 0.0
	_vai = 1.0 / dura
	_espera = espera
	_mat.set_shader_parameter("t", t)

func sumir(dura := 0.6) -> void:
	_vai = -1.0 / dura
	_espera = 0.0

func completar() -> void:
	t = 1.0
	_vai = 0.0
	_espera = 0.0
	_mat.set_shader_parameter("t", t)

func pronto() -> bool:
	return t >= 1.0

func _process(dt: float) -> void:
	if _vai == 0.0:
		return
	_espera -= dt
	if _espera > 0.0:
		return
	t = clampf(t + _vai * dt, 0.0, 1.0)
	_mat.set_shader_parameter("t", t)
	if t == 0.0 or t == 1.0:
		_vai = 0.0

func _draw() -> void:
	var linhas := texto.split("\n")
	for i in linhas.size():
		var p := Vector2(0, tam * 0.8 + i * tam * 1.05)
		if contorno > 0:
			draw_string_outline(fonte, p, linhas[i], alinha, size.x if alinha != HORIZONTAL_ALIGNMENT_LEFT else -1.0, tam, contorno, Tela.FUNDO)
		draw_string(fonte, p, linhas[i], alinha, size.x if alinha != HORIZONTAL_ALIGNMENT_LEFT else -1.0, tam, cor)
