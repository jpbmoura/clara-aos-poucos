class_name Quadro
extends RefCounted
## Desenha quadros emoldurados e monta a imagem de um quadro como o jogador o deixou.

## A tela com a sujeira de cada bloco. O azul aparece de leve por baixo dela; o que o nó esconde, não.
static func como_esta(q: Dictionary, camadas: PackedByteArray) -> Image:
	var limpa := _rgba(q.verdadeira)
	var im := limpa.duplicate() as Image
	im.blend_rect(_rgba(q.falsa), Rect2i(Vector2i.ZERO, im.get_size()), Vector2i.ZERO)
	var azul := im.duplicate() as Image
	im.blend_rect(sujeira(im.get_size()), Rect2i(Vector2i.ZERO, im.get_size()), Vector2i.ZERO)
	im.blit_rect_mask(azul, _mascara(camadas, false, im.get_size()), Rect2i(Vector2i.ZERO, im.get_size()), Vector2i.ZERO)
	im.blit_rect_mask(limpa, _mascara(camadas, true, im.get_size()), Rect2i(Vector2i.ZERO, im.get_size()), Vector2i.ZERO)
	return im

static func _rgba(caminho: String) -> Image:
	var im := (load(caminho) as Texture2D).get_image()
	im.convert(Image.FORMAT_RGBA8)
	return im

## Camada de sujeira: um tom por bloco, com a fresta entre eles.
static func sujeira(tam: Vector2i) -> Image:
	var dados := PackedByteArray()
	for i in Parede.TOTAL:
		var v := 24 + hash(i * 7919) % 14
		dados.append_array([v + 2, v, v + 4, 214 + hash(i) % 20])
	var im := Image.create_from_data(Parede.LARG, Parede.ALT, false, Image.FORMAT_RGBA8, dados)
	im.resize(tam.x, tam.y, Image.INTERPOLATE_NEAREST)
	return im

static func _mascara(camadas: PackedByteArray, so_limpo: bool, tam: Vector2i) -> Image:
	var dados := PackedByteArray()
	for c in camadas:
		var sim := c == 2 if so_limpo else c > 0
		dados.append_array([255, 255 if sim else 0])
	var im := Image.create_from_data(Parede.LARG, Parede.ALT, false, Image.FORMAT_LA8, dados)
	im.resize(tam.x, tam.y, Image.INTERPOLATE_NEAREST)
	im.convert(Image.FORMAT_RGBA8)
	return im

## O estado do quadro de número n na parede da casa: a última tela pronta dele, a que está em curso ou só sujeira.
static func na_parede(prog: Progresso, n: int) -> Image:
	var achou := -1
	for i in prog.quadros.size():
		if int(prog.quadros[i].quadro) == n and (achou < 0 or i < prog.quadro):
			achou = i
	if achou < 0 or achou > prog.quadro:       # o que ainda não chegou não se adivinha
		var im := Image.create_empty(288, 162, false, Image.FORMAT_RGBA8)
		im.fill(Color("264a6d"))
		im.blend_rect(sujeira(im.get_size()), Rect2i(Vector2i.ZERO, im.get_size()), Vector2i.ZERO)
		return im
	if achou < prog.quadro:
		return _rgba(prog.quadros[achou].verdadeira)
	return como_esta(prog.quadros[achou], prog.fichas[achou].camadas)

static func pronto(prog: Progresso, n: int) -> bool:
	for i in range(prog.quadro, prog.quadros.size()):
		if int(prog.quadros[i].quadro) == n:
			return false
	return prog.quadro > 0 and int(prog.quadros[prog.quadro - 1].quadro) >= n

## Moldura de madeira em volta de r, com a mesma sequência de tons da parede do jogo.
static func moldura(em: CanvasItem, r: Rect2, esp: float, luz := 1.0) -> void:
	em.draw_rect(Rect2(r.position + Vector2(-esp + esp * 0.4, -esp + esp * 0.6), r.size + Vector2.ONE * esp * 2.0), Color(Bancada.BREU.darkened(0.5), 0.7))
	var antes := 0.0
	for t: Array in Moldura.TONS:
		var fora := r.grow(esp * (1.0 - antes))
		var l: float = esp * (t[0] - antes)
		var claro := Color(t[1]) * luz
		var escuro := Color(t[1]) * luz * 0.78
		claro.a = 1.0
		escuro.a = 1.0
		em.draw_rect(Rect2(fora.position, Vector2(fora.size.x, l)), claro)
		em.draw_rect(Rect2(fora.position, Vector2(l, fora.size.y)), claro)
		em.draw_rect(Rect2(fora.position.x, fora.end.y - l, fora.size.x, l), escuro)
		em.draw_rect(Rect2(fora.end.x - l, fora.position.y, l, fora.size.y), escuro)
		antes = t[0]
