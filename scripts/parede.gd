class_name Parede
extends ColorRect
## A parede de blocos: guarda o que já foi limpo e informa o que cada estouro limpou.

const LARG := 96
const ALT := 54
const LADO := 20.0
const TOTAL := LARG * ALT
const COR_CAL := Color("86aed0")      ## a cal lisa das demãos de cima; a mesma cor está em parede.gdshader

var estado := PackedFloat32Array()   ## 4 valores por bloco; ver parede.gdshader
var resist := PackedFloat32Array()   ## variação por bloco, para a borda ficar irregular
var cor_falsa := PackedColorArray()
var cor_verdadeira := PackedColorArray()
var camadas_tiradas := 0
var total_camadas := TOTAL * 2
var demaos := 1                ## demãos de azul por bloco; a última é a pintura azul nítida, as de cima são cal lisa
var no := PackedByteArray()    ## 1 = nó: azul grosso que só se dissolve quando o resto está limpo
var _dissolver: Array = []
var retrato: ImageTexture     ## o quadro como está agora, para o ateliê
var agora := 0.0
var alcance := 1.0             ## telas maiores de jogar: o respingo procura sujeira mais longe

# resultado do último estouro
var quebrados := PackedInt32Array()
var camadas_golpe := 0         ## camadas tiradas no último estouro: pagam pixels

var _img: Image
var _img_falsa: Image
var _img_verdadeira: Image
var _tex: ImageTexture
var _sujo := true
var _mat: ShaderMaterial

func _init() -> void:
	size = Vector2(LARG, ALT) * LADO
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://scripts/parede.gdshader")
	material = _mat
	estado.resize(TOTAL * 4)
	resist.resize(TOTAL)

## Põe um quadro na parede. q vem de dados/quadros.json.
func abrir(q: Dictionary, camadas: PackedByteArray) -> void:
	var f: Texture2D = load(q.falsa)
	var v: Texture2D = load(q.verdadeira)
	# a pintura pode ter 1x1 ou 3x3 pixels por bloco (96x54 ou 288x162)
	assert(int(f.get_width()) % LARG == 0 and f.get_size() == v.get_size())
	cor_falsa = _cores(f)
	no.resize(TOTAL)
	no.fill(0)
	var area: Array = q.get("no", [0, 0, 0, 0])
	var im := f.get_image()
	var pp := im.get_width() / LARG
	for y in range(int(area[1]), int(area[1] + area[3])):
		for x in range(int(area[0]), int(area[0] + area[2])):
			no[y * LARG + x] = 1
			for sy in pp:
				for sx in pp:
					var c := im.get_pixel(x * pp + sx, y * pp + sy)
					c.a = 0.8                 # o shader desenha o azul mais grosso onde o alfa é 0,8
					im.set_pixel(x * pp + sx, y * pp + sy, c)
	_img_falsa = im
	_img_verdadeira = v.get_image()
	var com_no := ImageTexture.create_from_image(im)
	cor_verdadeira = _cores(v)
	param("falsa", com_no)
	param("verdadeira", v)
	var s := Color(q.sujeira)
	param("sujeira", Vector3(s.r, s.g, s.b))
	alcance = q.get("alcance", 1.0)
	demaos = int(q.get("demaos", 1))
	param("demaos", float(demaos))
	total_camadas = TOTAL
	for i in TOTAL:
		if cor_falsa[i].a > 0.5 and no[i] == 0:
			total_camadas += demaos
	sujar(camadas)

func _cores(t: Texture2D) -> PackedColorArray:
	var im := t.get_image()
	var r := PackedColorArray()
	var pp := im.get_width() / LARG
	for y in ALT:
		for x in LARG:
			r.append(im.get_pixel(x * pp + pp / 2, y * pp + pp / 2))
	return r

## Demãos que o azul deste bloco tem por cima da última, assim que a sujeira sai.
func _cal(i: int) -> int:
	return demaos - 1 if no[i] == 0 else 0

## Quantas camadas ainda faltam tirar do bloco até a verdadeira. A do nó não conta: ela se dissolve à parte.
func faltam(i: int) -> int:
	var c := estado[i * 4 + 1]
	if c > 1.5:
		return 0
	if no[i] == 1:
		return 1 if c < 0.5 else 0
	if c < 0.5:
		return 1 + (demaos if cor_falsa[i].a > 0.5 else 0)
	return 1 + int(estado[i * 4])

## Quanto vale uma camada em relação à de um quadro de uma demão só. Mais camadas, cada uma mais fraca: a duração não muda.
func parte_da_camada() -> float:
	return 2.0 / (1.0 + demaos)

## Repõe o quadro como ele ficou: camadas tem, por bloco, 0 sujeira, 1 azul nítido, 2 verdadeira,
## e de 3 em diante azul com mais uma, duas... demãos de cal por cima.
func sujar(camadas: PackedByteArray) -> void:
	var ruido := FastNoiseLite.new()
	ruido.seed = randi()
	ruido.frequency = 0.16
	for i in TOTAL:
		estado[i * 4] = clampi(camadas[i] - 2, 0, demaos - 1)
		estado[i * 4 + 1] = mini(camadas[i], 2) if camadas[i] < 3 else 1
		estado[i * 4 + 2] = -100.0
		estado[i * 4 + 3] = -100.0
		resist[i] = clampf(0.88 + ruido.get_noise_2d(i % LARG, i / LARG) * 0.55 + randf_range(-0.12, 0.12), 0.55, 1.3)
	camadas_tiradas = 0
	for i in TOTAL:
		if camadas[i] > 0:
			camadas_tiradas += 1 + (demaos if cor_falsa[i].a > 0.5 and no[i] == 0 else 0) - faltam(i)
	_sujo = true
	param("aberto", 0.0)
	param("seco", 0.0)
	param("onda", Vector3(0, 0, -100))
	param("choque", Vector3(0, 0, -10))

func camadas() -> PackedByteArray:
	var r := PackedByteArray()
	r.resize(TOTAL)
	for i in TOTAL:
		var cal := int(estado[i * 4])
		r[i] = int(estado[i * 4 + 1]) if cal == 0 else 2 + cal
	return r

func retratar() -> void:
	var pp := _img_verdadeira.get_width() / LARG
	var im := Image.create_empty(LARG * pp, ALT * pp, false, Image.FORMAT_RGBA8)
	im.fill(Color(0.13, 0.13, 0.145))
	var az := _img_falsa.duplicate() as Image
	az.convert(Image.FORMAT_RGBA8)
	var ve := _img_verdadeira.duplicate() as Image
	ve.convert(Image.FORMAT_RGBA8)
	var cal: Array[Image] = [null]
	for k in range(1, demaos):
		var b := Image.create_empty(pp, pp, false, Image.FORMAT_RGBA8)
		b.fill(Color(COR_CAL, 0.92 * k / (demaos - 1.0)))
		cal.append(b)
	for i in TOTAL:
		var c := int(estado[i * 4 + 1])
		if c > 0:
			var p := Vector2i(i % LARG, i / LARG) * pp
			im.blit_rect(ve if c == 2 else az, Rect2i(p, Vector2i(pp, pp)), p)
			if c == 1 and estado[i * 4] > 0.5:
				im.blend_rect(cal[int(estado[i * 4])], Rect2i(0, 0, pp, pp), p)
	im.convert(Image.FORMAT_RGB8)
	retrato = ImageTexture.create_from_image(im)

func param(nome: StringName, valor: Variant) -> void:
	_mat.set_shader_parameter(nome, valor)

func progresso() -> float:
	return camadas_tiradas / float(total_camadas)

func atualizar(t: float) -> void:
	agora = t
	param("agora", t)
	if _sujo:
		_sujo = false
		var bytes := estado.to_byte_array()
		if _img == null:
			_img = Image.create_from_data(LARG, ALT, false, Image.FORMAT_RGBAF, bytes)
			_tex = ImageTexture.create_from_image(_img)
			param("estado", _tex)
		else:
			_img.set_data(LARG, ALT, false, Image.FORMAT_RGBAF, bytes)
			_tex.update(_img)

## O respingo de um estouro tira n camadas, começando pelos blocos sujos mais próximos.
## Além do alcance nada é limpo: estourar uma mancha sobre a pintura pronta desperdiça parte dele.
## A água protege o que está embaixo dela.
func respingar(centro: Vector2, n: int, mare: Mare) -> void:
	quebrados.clear()
	camadas_golpe = 0
	var alc := (3.5 + sqrt(n / PI) * 1.7) * alcance
	var perto: Array[Vector2] = []       # x = distância com uma pitada de acaso, y = bloco
	for y in range(maxi(0, floori(centro.y - alc)), mini(ALT, ceili(centro.y + alc))):
		for x in range(maxi(0, floori(centro.x - alc)), mini(LARG, ceili(centro.x + alc))):
			if mare.fundo(x, y + 0.5) > 0.0:
				continue
			var i := y * LARG + x
			var c := estado[i * 4 + 1]
			if c > 1.5 or (no[i] == 1 and c > 0.5):
				continue
			var d := Vector2(x + 0.5, y + 0.5).distance_to(centro)
			if d < alc:
				perto.append(Vector2(d * resist[i], i))
	perto.sort()
	for k in mini(n, perto.size()):
		var i := int(perto[k].y)
		var e := i * 4
		if estado[e + 1] < 0.5 and cor_falsa[i].a > 0.5:
			estado[e] = _cal(i)
			estado[e + 1] = 1.0
		elif estado[e] > 0.5:
			estado[e] -= 1.0
		else:
			estado[e + 1] = 2.0
		estado[e + 2] = agora
		estado[e + 3] = agora + perto[k].x * 0.018 / alcance
		quebrados.append(i)
	camadas_golpe = quebrados.size()
	camadas_tiradas += camadas_golpe
	_sujo = _sujo or camadas_golpe > 0

## Quanto da área sob o quadrado já está limpa: x = pintura azul, y = pintura verdadeira.
func sob_o_pincel(centro: Vector2, meia: float) -> Vector2:
	var r := Vector2.ZERO
	for iy in 5:
		for ix in 5:
			var x := clampi(int(centro.x + (ix - 2) * meia * 0.45), 0, LARG - 1)
			var y := clampi(int(centro.y + (iy - 2) * meia * 0.45), 0, ALT - 1)
			var c := estado[(y * LARG + x) * 4 + 1]
			if c > 1.5:
				r.y += 0.04
			elif c > 0.5:
				r.x += 0.04
	return r

## Fecho da tela: tudo entre dois raios vira pintura verdadeira.
func varrer(centro: Vector2, raio0: float, raio1: float) -> void:
	quebrados.clear()
	camadas_golpe = 0
	for i in TOTAL:
		var k := i * 4
		if estado[k + 1] > 1.5 or (no[i] == 1 and estado[k + 1] > 0.5):
			continue
		var d := Vector2(i % LARG + 0.5, i / LARG + 0.5).distance_to(centro)
		if d < raio1:
			var n := faltam(i)
			camadas_tiradas += n
			camadas_golpe += n
			estado[k] = 0.0
			estado[k + 1] = 1.0 if no[i] == 1 else 2.0
			estado[k + 3] = agora
			quebrados.append(i)
	_sujo = _sujo or quebrados.size() > 0

## Dissolve o nó bloco a bloco, em ordem quase aleatória. t vai de 0 a 1.
func dissolver(t: float) -> void:
	quebrados.clear()
	if t <= 0.0 or _dissolver.is_empty():
		_dissolver = []
		for i in TOTAL:
			if no[i] == 1:
				_dissolver.append(i)
		_dissolver.shuffle()
	var ate := int(_dissolver.size() * clampf(t, 0.0, 1.0))
	for j in ate:
		var i: int = _dissolver[j]
		if estado[i * 4 + 1] < 1.5:
			estado[i * 4 + 1] = 2.0
			estado[i * 4 + 3] = agora
			quebrados.append(i)
	_sujo = true
