class_name Papel
extends Control
## Uma folha com texto escrito na hora: as cartas de Helena.

signal riscou

const TONS := { "folha": "f3e6cb", "luz": "fff8e4", "dobra": "dcc9a2", "titulo": "9c4323", "tinta": "3a2430", "fresca": "2f62a8" }

var escrita := Escrita.new()
var _lugar := Rect2()
var _titulo := ""
var _assina := ""
var _k := 0.0                  ## 0 fora da tela, 1 no lugar
var _vai := 0.0
var _espera := 0.0
var _torta := 0.0
var _t_nome := 0.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	add_child(escrita)
	escrita.riscou.connect(func() -> void: riscou.emit())

## A folha sobe até o lugar e o texto começa. A letra diminui se a carta não couber.
func entrar(lugar: Rect2, titulo: String, texto: Array, assina := "", espera := 0.0, tam := 46, torta := -0.6) -> void:
	_lugar = lugar
	_titulo = titulo
	_assina = assina
	_torta = deg_to_rad(torta)
	_espera = espera
	_k = 0.0
	_vai = 1.6
	_t_nome = 0.0
	size = lugar.size
	pivot_offset = size / 2.0
	escrita.cor = Color(TONS.tinta)
	escrita.fresca = Color(TONS.fresca)
	escrita.position = Vector2(54, 92 if titulo != "" else 50)
	var cabe := size.y - escrita.position.y - (96.0 if assina != "" else 36.0)
	escrita.tam = Letra.alvo(tam, 60)
	while escrita.escrever(texto, size.x - 108.0, espera + 0.7) > cabe and escrita.tam > 28:
		escrita.tam -= 2
	visible = true
	_por()

func sair() -> void:
	_vai = -2.2

func completar() -> void:
	_espera = 0.0
	_k = 1.0
	escrita.completar()
	_t_nome = 1.0
	_por()

func pronto() -> bool:
	return escrita.pronto()

func _process(dt: float) -> void:
	if not visible:
		return
	_espera -= dt
	if _espera <= 0.0 and _vai != 0.0:
		_k = clampf(_k + _vai * dt, 0.0, 1.0)
		_por()
		if _vai < 0.0 and _k <= 0.0:
			visible = false
	if escrita.pronto() and _assina != "":
		_t_nome = minf(1.0, _t_nome + dt * 1.3)
	queue_redraw()

func _por() -> void:
	var e := Tela.pousar(_k)
	position = _lugar.position + Vector2(0, (1.0 - e) * (1300.0 - _lugar.position.y))
	rotation = _torta + (1.0 - e) * 0.12

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(Rect2(Vector2(12, 14), size), Color(Bancada.BREU, 0.65))
	draw_rect(r, Color(TONS.folha))
	draw_rect(Rect2(0, 0, size.x, 6), Color(TONS.luz))
	# dobra do meio e canto virado
	draw_rect(Rect2(0, roundf(size.y * 0.5), size.x, 3), Color(Color(TONS.dobra), 0.5))
	for i in 9:
		draw_rect(Rect2(size.x - 54 + i * 6, size.y - 6 - i * 6, 54 - i * 6, 6), Color(TONS.dobra))
	if _titulo != "":
		draw_string(Tela.fonte, Vector2(54, 62), _titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, Letra.alvo(34), Color(TONS.titulo))
	if _assina != "" and _t_nome > 0.0:
		var n := ceili(_t_nome * _assina.length())
		draw_string(Tela.letra_de_mao, Vector2(size.x - 330, size.y - 42), _assina.left(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 64, Color(TONS.fresca).lerp(Color(TONS.tinta), 0.35))
