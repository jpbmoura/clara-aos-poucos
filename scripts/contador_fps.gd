class_name ContadorFps
extends CanvasLayer
## A opção "Mostrar FPS": quadros por segundo no canto de cima, à esquerda, por cima de todas as telas e também na pausa.

const LUGAR := Vector2(6, 4)           ## no canto da moldura, antes do "Onda" do painel
const TAM := 34
const OPACO := 0.75
const LARGURA := 76.0                  ## quanto o saldo da bancada anda para o lado, para dar lugar ao contador

var _rotulo := Label.new()

func _init() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_rotulo.position = LUGAR
	_rotulo.modulate.a = OPACO
	_rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rotulo.add_theme_font_override("font", load("res://fontes/Jersey15-Regular.ttf"))
	_rotulo.add_theme_font_size_override("font_size", TAM)
	_rotulo.add_theme_color_override("font_color", Painel.CREME)
	_rotulo.add_theme_color_override("font_outline_color", Painel.VAZIO)
	_rotulo.add_theme_constant_override("outline_size", 10)
	add_child(_rotulo)

func _process(_dt: float) -> void:
	visible = Opcoes.fps
	if visible:
		_rotulo.text = "%d FPS" % Engine.get_frames_per_second()      # o Godot refaz a conta uma vez por segundo
