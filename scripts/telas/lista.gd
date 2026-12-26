class_name Lista
extends Control
## Opções de um menu em coluna. Mouse, setas ou controle. O item escolhido ganha uma pincelada de tinta.
## Item: { id, texto, tipo } com tipo "acao", "barra" (0 a 10), "chave" (valores com nome em `nomes`)
## ou "passo" (de `min` a `max`, com um sinal de menos e um de mais; `nome` escreve o valor). `dica`, opcional, explica o item em uma frase.

signal escolheu(id: String)
signal mudou(id: String, valor: int)
signal passou                  ## o destaque foi para outro item

var itens: Array = []
var foco := 0
var tam := 58
var passo := 78.0
var coluna := 400.0            ## onde começam os valores das barras e chaves
var idade := 0.0
var _cor := {}                 ## id: 0 a 1, quanto da pincelada já foi dada
var _arrasta := false

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func mostrar(lista: Array, espera := 0.0, primeiro := 0) -> void:
	itens = lista
	foco = primeiro
	idade = -espera
	_cor = {}
	for x: Dictionary in itens:
		_cor[x.id] = 0.0
	size = Vector2(840, itens.size() * passo)
	queue_redraw()

## Os mesmos itens com outros textos: o destaque e a animação continuam onde estavam.
func trocar(lista: Array) -> void:
	itens = lista
	queue_redraw()

func completar() -> void:
	idade = maxf(idade, 2.0)

func pronta() -> bool:
	return idade > 0.25 + itens.size() * 0.07

func _faixa(i: int) -> Rect2:
	return Rect2(-40, i * passo, size.x + 40, passo)

func _barra(i: int) -> Rect2:
	return Rect2(coluna, i * passo + passo * 0.5 - 17, 330, 34)

## A explicação do item escolhido, ou nada.
func dica() -> String:
	return itens[foco].get("dica", "") if foco < itens.size() else ""

func sob(p: Vector2) -> int:
	for i in itens.size():
		if _faixa(i).has_point(p):
			return i
	return -1

## p nas medidas da lista. Devolve true se havia um item ali.
func clicar(p: Vector2) -> bool:
	var i := sob(p)
	if i < 0 or not pronta():
		return false
	_focar(i)
	if itens[i].tipo == "barra":
		if _barra(i).grow(16).has_point(p):
			_arrasta = true
			_por_barra(i, p)
	elif itens[i].tipo == "passo":
		if _barra(i).grow(16).has_point(p):
			_valer(i, itens[i].valor + (1 if p.x > _barra(i).get_center().x else -1))
	else:
		_ativar(i)
	return true

func mover(p: Vector2, apertado: bool) -> void:
	_arrasta = _arrasta and apertado
	if _arrasta:
		_por_barra(foco, p)
		return
	var i := sob(p)
	if i >= 0:
		_focar(i)

func tecla(ev: InputEvent) -> bool:
	if itens.is_empty():
		return false
	if ev.is_action_pressed("ui_down", true):
		_focar((foco + 1) % itens.size())
	elif ev.is_action_pressed("ui_up", true):
		_focar(posmod(foco - 1, itens.size()))
	elif ev.is_action_pressed("ui_accept"):
		if itens[foco].tipo in ["acao", "chave"] and pronta():
			_ativar(foco)
	elif itens[foco].tipo in ["barra", "passo"] and (ev.is_action_pressed("ui_left", true) or ev.is_action_pressed("ui_right", true)):
		_valer(foco, itens[foco].valor + (1 if ev.is_action_pressed("ui_right", true) else -1))
	elif itens[foco].tipo == "chave" and (ev.is_action_pressed("ui_left") or ev.is_action_pressed("ui_right")):
		_girar(foco, 1 if ev.is_action_pressed("ui_right") else -1)
	else:
		return false
	return true

func _focar(i: int) -> void:
	if i != foco:
		foco = i
		passou.emit()

func _ativar(i: int) -> void:
	if itens[i].tipo == "chave":
		_girar(i, 1)
	else:
		escolheu.emit(itens[i].id)

## Vai para o valor seguinte (1) ou o anterior (-1), dando a volta nas pontas.
func _girar(i: int, lado: int) -> void:
	_valer(i, posmod(itens[i].valor + lado, itens[i].nomes.size()))

func _por_barra(i: int, p: Vector2) -> void:
	var b := _barra(i)
	_valer(i, roundi((p.x - b.position.x) / b.size.x * 10.0))

func _valer(i: int, v: int) -> void:
	v = clampi(v, itens[i].get("min", 0), itens[i].get("max", 10))
	if v != itens[i].valor:
		itens[i].valor = v
		mudou.emit(itens[i].id, v)

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	idade += dt
	for i in itens.size():
		_cor[itens[i].id] = move_toward(_cor[itens[i].id], 1.0 if i == foco and pronta() else 0.0, dt * (6.0 if i == foco else 4.0))
	queue_redraw()

func _draw() -> void:
	for i in itens.size():
		var x: Dictionary = itens[i]
		var k := clampf((idade - i * 0.07) / 0.3, 0.0, 1.0)
		k = 1.0 - pow(1.0 - k, 3.0)
		if k <= 0.0:
			continue
		var y := i * passo
		var dx := (1.0 - k) * -50.0
		var pinta: float = _cor[x.id]
		var larg := Tela.fonte.get_string_size(x.texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
		if pinta > 0.0:
			_pincelada(Vector2(-26 + dx, y + passo * 0.5), (larg + 62.0) * (1.0 - pow(1.0 - pinta, 2.0)), tam * 1.02, i)
		var base := y + passo * 0.5 + tam * 0.32
		var cor := Tela.CREME.lerp(Tela.FUNDO, clampf(pinta * 1.6, 0.0, 1.0))
		draw_string(Tela.fonte, Vector2(dx, base), x.texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(cor, k))
		if x.tipo == "barra":
			var b := _barra(i)
			for n in 10:
				var cheio: bool = n < x.valor
				draw_rect(Rect2(b.position + Vector2(n * 33.0 + dx, 0), Vector2(27, 34)), Color(Tela.OURO if cheio else Bancada.TABUA, k))
				if cheio:
					draw_rect(Rect2(b.position + Vector2(n * 33.0 + dx, 0), Vector2(27, 6)), Color(Tela.CREME, k * 0.7))
		elif x.tipo == "passo":
			var b := _barra(i)
			for sinal: Array in [["-", HORIZONTAL_ALIGNMENT_LEFT, x.min], ["+", HORIZONTAL_ALIGNMENT_RIGHT, x.max]]:
				draw_string(Tela.fonte, Vector2(b.position.x + dx, base), sinal[0], sinal[1], b.size.x, tam, Color(Tela.OURO, k * (0.35 if x.valor == sinal[2] else 1.0)))
			draw_string(Tela.fonte, Vector2(b.position.x + dx, base), x.nome.call(x.valor), HORIZONTAL_ALIGNMENT_CENTER, b.size.x, tam, Color(Tela.OURO, k))
		elif x.tipo == "chave":
			draw_string(Tela.fonte, Vector2(coluna + dx, base), x.nomes[x.valor], HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(Tela.OURO, k))

## Marca de broxa: linhas de 6 pixels com as pontas desiguais.
func _pincelada(p: Vector2, comp: float, alt: float, semente: int) -> void:
	var n := roundi(alt / 6.0)
	for j in n:
		var h := hash(semente * 131 + j * 17)
		var ini := float(h % 4) * 6.0
		var fim := comp - float((h / 7) % 6) * 6.0
		if j == 0 or j == n - 1:
			ini += 18.0
			fim -= 24.0
		if fim > ini:
			draw_rect(Rect2(snappedf(p.x + ini, 6.0), p.y - alt * 0.5 + j * 6.0, fim - ini, 6.0), Tela.OURO if (h / 3) % 5 else Color("f2bd48"))
