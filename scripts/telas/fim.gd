class_name Fim
extends Tela
## Fim da demo: as telas do último quadro lado a lado, na parede da casa. Dali o jogador vai à bancada, onde o próximo pote se acende.

const BOTAO := Rect2(700, 880, 520, 84)

var _titulo := Letreiro.new("", 90)
var _telas: Array[Texture2D] = []
var _sala: Texture2D = load("res://arte/sala.png")

func _ready() -> void:
	add_child(_titulo.centrar(40))

func abrir() -> void:
	super()
	var q: Dictionary = prog.quadros[-1]
	_titulo.texto = tr("NOME_ANO") % [q.nome, q.ano]
	_titulo.revelar(0.9, 0.4)
	_telas.clear()
	var n: int = q.tela[1]
	for i in n:
		_telas.append(load(prog.quadros[prog.quadros.size() - n + i].verdadeira))

func adiantar() -> bool:
	if idade > 3.5:
		return false
	idade = maxf(idade, 3.6)
	_titulo.completar()
	return true

func clicar(p: Vector2) -> void:
	if not adiantar() and BOTAO.has_point(p):
		seguir.emit()

func tecla(ev: InputEvent) -> bool:
	if ev.is_action_pressed("ui_accept") or ev.is_action_pressed("ui_cancel"):
		if not adiantar():
			seguir.emit()
		return true
	return false

func _draw() -> void:
	draw_texture_rect(_sala, Rect2(0, 0, 1920, 1080), false, Color(0.55, 0.55, 0.6) * Color(Color.WHITE * trecho(0.0, 0.6), 1.0))
	var a := trecho(0.5, 1.1)
	var n := _telas.size()
	var larg := 1680.0 / n
	var alt := minf(472.0, larg * 9.0 / 16.0)
	Quadro.moldura(self, Rect2(120, 436 - alt / 2.0, 1680, alt), 36, a)
	for i in n:
		var f: Dictionary = prog.fichas[prog.fichas.size() - n + i]
		var r := Rect2(120 + i * larg, 436 - alt / 2.0, larg, alt)
		var l := trecho(0.7 + i * 0.7, 1.5 + i * 0.7)
		draw_texture_rect(_telas[i], r, false, Color(l, l, l))
		txt(tr("FIM_TELA") % [i + 1, f.runs, roundi(f.segundos / 60.0), f.onda], r.position.x, 764, 34, Color(AREIA, l), r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	var b := trecho(3.0, 3.5)
	if b > 0.0:
		botao(BOTAO, tr("FIM_BANCADA"), OURO, b)
