class_name Chegada
extends Tela
## Entrada de cada quadro: ele é posto na mesa, a placa grava o nome e o ano corre até o dele, e a regra nova aparece, se houver.
## O primeiro quadro não traz texto: as regras chegam em frases curtas durante a run.

const LUGAR := Rect2(120, 226, 900, 506)
const CHEIO := Rect2(96, 54, 1728, 972)    ## onde o quadro fica durante a run
const T_POUSO := 0.75

var _placa := Plaqueta.new()
var _regra := Escrita.new()
var _numero := Letreiro.new("", 150, OURO, 12.0)
var _quadro: ImageTexture
var _bateu := false
var _pulou := false
var _sai := -1.0               ## instante em que a câmera entra no quadro
var _po: Array = []            ## poeira do pouso: [posição, velocidade, vida]
var _mesa: Texture2D = load("res://arte/mesa.png")

func _ready() -> void:
	add_child(_placa)
	_numero.position = Vector2(1120, 190)
	add_child(_numero)
	_regra.position = Vector2(1124, 380)
	_regra.cor = CREME
	_regra.fresca = OURO
	_regra.velocidade = 70.0
	_regra.tam = 44
	add_child(_regra)

func abrir() -> void:
	super()
	_bateu = false
	_pulou = false
	_sai = -1.0
	_po.clear()
	var q := prog.atual()
	_quadro = ImageTexture.create_from_image(Quadro.como_esta(q, prog.ficha().camadas))
	var antes := int(tr("ABERTURA_ANO")) if prog.quadro == 0 else int(prog.quadros[prog.quadro - 1].ano)
	_placa.gravar(Vector2(LUGAR.get_center().x, 806), q.nome, antes, int(q.ano), "", T_POUSO + 0.35)
	_numero.texto = tr("CHEGADA_NUMERO") % int(q.quadro)
	_numero.revelar(0.8, T_POUSO + 0.2)
	_regra.escrever([] if q.regra == "" else [q.regra], 690.0, T_POUSO + 1.6)
	for c: CanvasItem in [_placa, _numero, _regra]:
		c.modulate.a = 1.0

func pronta() -> bool:
	return _regra.pronto() and (_pulou or idade > T_POUSO + 2.8)

func adiantar() -> bool:
	if _sai >= 0.0:
		return true
	if not pronta():
		_pulou = true
		idade = maxf(idade, T_POUSO + 0.01)
		_placa.completar()
		_numero.completar()
		_regra.completar()
		return true
	# só o primeiro quadro vai direto para a run; nos outros a bancada vem antes
	if prog.quadro == 0:
		_sai = idade
		return true
	return false

func passo(dt: float) -> void:
	if not _bateu and idade > T_POUSO:
		_bateu = true
		musica.pousar()
		for i in 40:
			var lado := acaso.randf()
			_po.append([Vector2(lerpf(LUGAR.position.x - 40, LUGAR.end.x + 40, lado), LUGAR.end.y + 36), Vector2((lado - 0.5) * 900.0, acaso.randf_range(-190, 40)), acaso.randf_range(0.5, 1.0)])
	for p: Array in _po:
		p[0] += p[1] * dt
		p[1] *= exp(-3.5 * dt)
		p[2] -= dt
	if _sai >= 0.0:
		var a := clampf(1.0 - (idade - _sai) * 4.0, 0.0, 1.0)
		for c: CanvasItem in [_placa, _numero, _regra]:
			c.modulate.a = minf(c.modulate.a, a)
		if idade > _sai + 0.9:
			seguir.emit()

func _draw() -> void:
	var l := trecho(0.0, 0.4)
	var k := smoothstep(0.0, 0.85, idade - _sai) if _sai >= 0.0 else 0.0
	draw_rect(Rect2(0, 0, 1920, 1080), FUNDO)
	draw_texture_rect(_mesa, Rect2(-k * 500.0, -k * 280.0, 1920 + k * 1000.0, 1080 + k * 560.0), false, Color(l, l, l))
	# o quadro é largado de perto da câmera e encolhe até encostar na mesa
	var q := clampf(idade / T_POUSO, 0.0, 1.0)
	var r := LUGAR.grow_individual(160 * (1 - q * q), 90 * (1 - q * q), 160 * (1 - q * q), 90 * (1 - q * q))
	r = Rect2(r.position.lerp(CHEIO.position, k), r.size.lerp(CHEIO.size, k))
	if q > 0.0:
		var esp := lerpf(42.0, 96.0, k)
		Quadro.moldura(self, r, esp, l)
		draw_texture_rect(_quadro, r, false, Color(l, l, l))
		draw_rect(r, Color(Color("17171a"), k))        # termina como a parede suja da run
	# um fundo escuro por trás do texto, que senão disputa com os veios da mesa
	var alto := 762.0 if prog.atual().regra != "" else 330.0
	var sombra := (1.0 - clampf(k * 4.0, 0.0, 1.0)) * trecho(T_POUSO, T_POUSO + 0.5)
	draw_rect(Rect2(1086, 184, 774, alto), Color(FUNDO, 0.5 * sombra))
	draw_rect(Rect2(1086, 184, 6, alto), Color(OURO, 0.8 * sombra))
	for p: Array in _po:
		if p[2] > 0.0:
			draw_rect(Rect2((p[0] as Vector2).snapped(Vector2(6, 6)), Vector2(6, 6)), Color(0.83, 0.7, 0.57, p[2] * 0.7))
	if pronta() and _sai < 0.0:
		var a := 0.72 + 0.28 * sin(idade * 3.2)
		txt(tr("CARTA_COMECAR") if prog.quadro == 0 else tr("CARTA_VER_UPGRADES"), 1124, 184.0 + alto - 46.0, 42, Color(OURO, a))
