class_name Escolha
extends Tela
## Os dez quadros, para escolher qual jogar: o que está em curso ou um já pronto, só para juntar pigmento.
## O que ainda não chegou aparece coberto e não abre.

signal escolheu(i: int)        ## posição em prog.quadros

const ABA := Vector2(60, 40)

var foco := 0                  ## a tela escolhida, em prog.quadros
var _partes: Array = []        ## por quadro: as telas dele já alcançadas
var _mostra: Array[int] = []   ## por quadro: a tela que aparece na moldura, ou -1
var _figuras := {}
var _coberto: ImageTexture
var _sala: Texture2D = load("res://arte/sala.png")

func abrir() -> void:
	super()
	_partes.clear()
	_mostra.clear()
	_figuras.clear()
	for n in 10:
		_partes.append([])
		_mostra.append(-1)
	for i in mini(prog.quadro + 1, prog.quadros.size()):
		var n := _quadro_de(i)
		_partes[n].append(i)
		_mostra[n] = i
		if i < prog.quadro:
			_figuras[i] = load(prog.quadros[i].verdadeira)
		else:
			_figuras[i] = ImageTexture.create_from_image(Quadro.como_esta(prog.quadros[i], prog.fichas[i].camadas))
	var im := Image.create_empty(288, 162, false, Image.FORMAT_RGBA8)
	im.fill(Color("264a6d"))
	im.blend_rect(Quadro.sujeira(im.get_size()), Rect2i(Vector2i.ZERO, im.get_size()), Vector2i.ZERO)
	_coberto = ImageTexture.create_from_image(im)
	_focar(prog.qual())

func _quadro_de(i: int) -> int:
	return int(prog.quadros[i].quadro) - 1

func _focar(i: int) -> void:
	foco = i
	_mostra[_quadro_de(i)] = i

# ---------- entrada ----------

func lugar(n: int) -> Rect2:
	return Rect2(132 + (n % 5) * 342, 176 + (n / 5) * 356, 288, 162)

## As partes de um quadro, em fila embaixo do nome.
func aba(n: int, k: int) -> Rect2:
	var r := lugar(n)
	var larga: float = _partes[n].size() * (ABA.x + 10.0) - 10.0
	return Rect2(Vector2(r.get_center().x - larga / 2.0 + k * (ABA.x + 10.0), r.end.y + 76), ABA)

func _bt_voltar() -> Rect2:
	return Rect2(1480, 990, 380, 60)

## A tela sob o ponto p, ou -1.
func _sob(p: Vector2) -> int:
	for n in 10:
		if _partes[n].size() > 1:
			for k in _partes[n].size():
				if aba(n, k).grow(5).has_point(p):
					return _partes[n][k]
		if _mostra[n] >= 0 and lugar(n).grow(20).has_point(p):
			return _mostra[n]
	return -1

func mover(p: Vector2, _apertado: bool) -> void:
	var i := _sob(p)
	if i >= 0 and i != foco:
		_focar(i)
		musica.passar()

func clicar(p: Vector2) -> void:
	if _bt_voltar().has_point(p):
		_voltar()
	elif _sob(p) >= 0:
		_focar(_sob(p))
		_escolher()

func tecla(ev: InputEvent) -> bool:
	if ev.is_action_pressed("ui_cancel"):
		_voltar()
	elif ev.is_action_pressed("ui_accept"):
		if Direcional.no_controle and _bt_voltar().has_point(get_local_mouse_position()):
			_voltar()
		else:
			_escolher()
	elif ev.is_action_pressed("ui_left", true) or ev.is_action_pressed("ui_right", true):
		_focar(posmod(foco + (1 if ev.is_action_pressed("ui_right", true) else -1), mini(prog.quadro + 1, prog.quadros.size())))
		musica.passar()
	elif ev.is_action_pressed("ui_up") or ev.is_action_pressed("ui_down"):
		var n := _quadro_de(foco) + (5 if ev.is_action_pressed("ui_down") else -5)
		if n >= 0 and n < 10 and _mostra[n] >= 0:
			_focar(_mostra[n])
			musica.passar()
	else:
		return false
	return true

func _escolher() -> void:
	musica.confirmar()
	escolheu.emit(foco)

func _voltar() -> void:
	musica.passar()
	seguir.emit()

# ---------- desenho ----------

func _draw() -> void:
	var l := trecho(0.0, 0.3) * 0.7
	draw_texture_rect(_sala, Rect2(0, 0, 1920, 1080), false, Color(l, l, l))
	txt(tr("BOTAO_ESCOLHER"), 0, 96, 64, CREME, 1920, HORIZONTAL_ALIGNMENT_CENTER)
	for n in 10:
		_quadro(n)
	_explicar()
	var v := _bt_voltar()
	txt(tr("MENU_VOLTAR"), v.position.x, v.position.y + 42, 40, CREME if v.has_point(get_local_mouse_position()) else AREIA, v.size.x, HORIZONTAL_ALIGNMENT_RIGHT)

func _quadro(n: int) -> void:
	var r := lugar(n)
	var i := _mostra[n]
	var forte := 1.0 if i >= 0 else 0.45
	if i >= 0 and i == foco:
		draw_rect(r.grow(28), OURO)
	Quadro.moldura(self, r, 18, forte)
	draw_texture_rect(_coberto if i < 0 else _figuras[i], r, false, Color(forte, forte, forte))
	if i < 0:
		return
	txt(prog.quadros[i].nome, r.position.x - 20, r.end.y + 62, 34, OURO if i == foco else CREME, r.size.x + 40, HORIZONTAL_ALIGNMENT_CENTER)
	if _partes[n].size() < 2:
		return
	for k in _partes[n].size():
		var a := aba(n, k)
		var aqui: bool = _partes[n][k] == foco
		draw_rect(a, OURO if aqui else Bancada.TABUA)
		txt(str(int(prog.quadros[_partes[n][k]].tela[0])), a.position.x, a.position.y + 31, 32, FUNDO if aqui else CREME, a.size.x, HORIZONTAL_ALIGNMENT_CENTER)

## Embaixo, o que acontece se a tela em foco for escolhida.
func _explicar() -> void:
	var q: Dictionary = prog.quadros[foco]
	var nome := tr("NOME_ANO") % [q.nome, q.ano]
	if q.tela[1] > 1:
		nome += "   " + tr("BANCADA_TELA") % [q.tela[0], q.tela[1]]
	txt(nome, 132, 940, 44, OURO, 1656)
	txt(tr("ESCOLHA_PRONTO") if foco < prog.quadro else tr("ESCOLHA_ATUAL") % floori(prog.fichas[foco].limpo * 100.0), 132, 988, 34, CREME, 1340 if Opcoes.texto_grande else 1656)
