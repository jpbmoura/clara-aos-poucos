class_name DesenhoManchas
extends RefCounted
## Desenha as manchas em tinta viva com as folhas de arte/manchas/, feitas por arte-fonte/manchas.py.
## Cada folha tem sete linhas (cinco níveis de vida, clarão do golpe e contorno) e quatro colunas por variante.
## Só lê o estado das manchas: não sorteia nada, para a simulação continuar igual.

const PIXEL := 40.0 / 9.0      ## um pixel da arte, em unidades do mundo: 4 pixels da tela em 1080p
const LINHAS := 7
const VIDAS := 5
const CLARAO := 5
const CONTORNO := 6
const FASES := 4
const RITMO := 5.0             ## fases do balanço por segundo
const PARADO := 60.0          ## abaixo desta velocidade, o pêndulo está na ponta do arco
const PROTEGIDA := Color(0.55, 0.55, 0.72)      ## quase não sofre dano agora
const ESCURO := Color(0.02, 0.02, 0.03)

var quadro := 1                ## escolhe o desenho do nó
var claroes := 1.0             ## 0 a 1: a opção "Clarões"
var contraste := false
var _folhas := {}

func desenhar(em: CanvasItem, m: Mancha) -> void:
	var folha := _folha_de(m)
	var coluna := _variante(m, folha) * FASES + int(m.idade * RITMO + absf(m.vgiro) * 9.0) % FASES
	if m.caida > 0.0:
		# caída: só o contorno, e a tinta volta a crescer dentro dele
		var volta := 1.0 - m.caida / m.prazo()
		_carimbar(em, folha, CONTORNO, coluna, m.p, 1.0, Color(1, 1, 1, 0.5))
		_carimbar(em, folha, 0, coluna, m.p, volta, Color(1, 1, 1, 0.35 + 0.4 * volta))
		return
	if m.nasce > 0.0:
		# aviso: um contorno fecha sobre o lugar enquanto a tinta brota
		var falta := clampf(m.nasce / 0.8, 0.0, 1.5)
		_carimbar(em, folha, 0, coluna, m.p, maxf(0.2, 1.0 - falta), Color(1, 1, 1, 0.45))
		_carimbar(em, folha, CONTORNO, coluna, m.p, 1.0 + falta * 1.3, Color(1, 1, 1, 0.9 - falta * 0.4))
		return
	if m.tipo == "no_colo" and m.fechada:      # encolhido, mas à vista: é preciso achá-lo para chegar perto
		_carimbar(em, folha, _linha_da_vida(m), coluna, m.p, 0.72 + 0.2 * m.get("calma"), Color(0.62, 0.62, 0.78, 0.9))
		return
	if m.fechada:                     # atrás do vidro ou dentro do abrigo: só o vulto
		_carimbar(em, folha, VIDAS - 1, coluna, m.p, 0.8, Color(0.6, 0.6, 0.75, 0.75 if contraste else 0.4))
		return
	if m.tipo == "gota" and m.idade > m.validade - 3.0 and fmod(m.idade, 0.4) < 0.16:      # vai secar
		_carimbar(em, folha, CONTORNO, coluna, m.p, m.escala, Color(1, 1, 1, 0.6))
		return
	if m.tipo == "poca":              # rasa: a pintura aparece por baixo
		_carimbar(em, folha, 0, coluna, m.p, m.escala, Color(1, 1, 1, 0.7))
		return
	if m.mira != Vector2.ZERO:
		_mirar(em, m)
	if m.encalhe > 0.0:
		# encalhada: contorno claro que se fecha enquanto dura
		_carimbar(em, folha, CONTORNO, coluna, m.p, 1.12 + 0.08 * m.encalhe, Color(1.4, 1.4, 1.4, 0.75))
	var tamanho := (1.0 - 0.16 * m.clarao) * m.escala
	if contraste:
		_contornar(em, folha, coluna, m.p, tamanho)
	_carimbar(em, folha, _linha_da_vida(m), coluna, m.p, tamanho, Color.WHITE if m.resguardo >= 1.0 else PROTEGIDA)
	if m.get("acesa"):
		_vela(em, m)
	if m.clarao > 0.2:
		# o nó apanha sem parar: clarão fraco, para o desenho dele não sumir
		_carimbar(em, folha, CLARAO, coluna, m.p, tamanho, Color(1, 1, 1, m.clarao * m.clarao * (0.4 if m.firme or m.espelho else 0.8) * claroes))
	if m.anel or m.ouro:
		_orbitar(em, m)

## A mancha inteira, ampliada em pixels exatos para caber em `lado`: o retrato dela no cartão da primeira vez.
func retrato(em: CanvasItem, m: Mancha, centro: Vector2, lado: float, idade: float, forca: float) -> void:
	var folha := _folha_de(m)
	var arte := folha.get_height() / LINHAS
	var amplia := clampi(int(lado / arte), 1, 9)
	var coluna := _variante(m, folha) * FASES + int(idade * RITMO) % FASES
	_carimbar(em, folha, 0, coluna, centro, amplia / PIXEL, Color(1, 1, 1, forca))

func _linha_da_vida(m: Mancha) -> int:
	m = m.espelho if m.espelho else m
	return VIDAS - clampi(int(ceil(m.hp / m.cheio * VIDAS)), 1, VIDAS)

## O nó de O Colo, fechado: um círculo de contas marca até onde é perto, e outro se completa enquanto o cursor fica parado.
func calma(em: CanvasItem, m: Mancha) -> void:
	if not m.fechada:
		return
	var perto: float = m.campo.regras.tipos.no_colo.perto
	for k in 48:
		_gota(em, m.p + Vector2.from_angle(TAU * k / 48.0 + m.idade * 0.05) * perto, 2, m.cor, 0.35)
	for k in int(32 * float(m.get("calma"))):
		_gota(em, m.p + Vector2.from_angle(TAU * k / 32.0 - PI / 2.0) * (m.meia + 26.0), 3, Manchas.OURO, 0.95)

## O fio entre duas pontas: contas de tinta. Se uma ponta caiu, elas correm da que está de pé para ela.
func ligar(em: CanvasItem, a: Mancha, b: Mancha) -> void:
	if a.caida > 0.0:
		var troca := a
		a = b
		b = troca
	var acesa := b.caida > 0.0
	var forca := 0.4 if a.nasce > 0.0 else 1.0
	var n := maxi(3, int(a.p.distance_to(b.p) / 20.0))
	for k in range(1, n):
		var corre := acesa and posmod(k - int(a.idade * 24.0), 4) == 0
		var cede := Vector2(0, sin(PI * k / n) * 14.0)
		_gota(em, a.p.lerp(b.p, k / float(n)) + cede, 4 if corre else 2, a.cor.lerp(Color.WHITE, 0.6 if corre else 0.2), forca)

## A corda de quem balança: contas de tinta do pino até a mancha.
func pendurar(em: CanvasItem, m: Mancha) -> void:
	var n := maxi(3, int(m.p.distance_to(m.pino) / 26.0))
	for k in n:
		_gota(em, m.pino.lerp(m.p, k / float(n)), 2, m.cor.lerp(Color.WHITE, 0.2), 0.35 if m.nasce > 0.0 else 0.8)

## O rastro de quem dança em roda: contas atrás dela, sobre o círculo. Parada, na troca de sentido, não deixa nenhuma.
func rastro(em: CanvasItem, m: Mancha) -> void:
	var centro := (m.p + m.par.p) * 0.5
	var braco := m.p - centro
	var passo := -signf(braco.cross(m.v)) * minf(m.v.length() / 430.0, 1.0) * 0.17
	for k in range(2, 8):
		_gota(em, centro + braco.rotated(passo * k), 2, m.cor.lerp(Color.WHITE, 0.2), 0.9 - k * 0.1)

## O trilho de um trem: dois fios de contas de borda a borda, que piscam enquanto ele não parte.
func trilho(em: CanvasItem, m: Mancha) -> void:
	var forca := (0.55 + 0.35 * sin(m.idade * 12.0)) if m.parado > 0 else 0.3
	var largura := Parede.LARG * Parede.LADO
	for k in int(largura / 32.0):
		var x := k * 32.0 + 16.0
		_gota(em, Vector2(x, m.p.y - m.meia), 2, m.cor, forca)
		_gota(em, Vector2(x, m.p.y + m.meia), 2, m.cor, forca)
	if m.parado > 0:                 # setas do lado de onde ele vem
		for k in 5:
			var x := (60.0 + k * 34.0) if m.lado > 0.0 else largura - 60.0 - k * 34.0
			for d in 3:
				for s: float in [-1.0, 1.0]:
					_gota(em, Vector2(x - m.lado * d * 7.0, m.p.y + s * d * 7.0), 2, Color.WHITE, forca if posmod(k - int(m.idade * 8.0), 5) < 2 else 0.25)

## Janela por onde o nó passa. A da vez acende antes de ele chegar.
func janela(em: CanvasItem, r: Rect2, aberta: bool, a_caminho: bool) -> void:
	if aberta:
		em.draw_rect(r, Color(1.0, 0.85, 0.5, 0.22 if a_caminho else 0.12))
	em.draw_rect(r, Color(ESCURO, 0.8), false, 14.0)
	em.draw_rect(r, Color("ffd05c") if aberta else Color(0.5, 0.5, 0.55, 0.6), false, 6.0)

func _folha_de(m: Mancha) -> Texture2D:
	return _folha("ouro" if m.ouro else ("no_%d" % quadro if m.firme or m.espelho else m.tipo))

func _folha(nome: String) -> Texture2D:
	if not _folhas.has(nome):
		var arq := "res://arte/manchas/%s.png" % nome
		if not ResourceLoader.exists(arq):      # tipo novo, ainda sem desenho
			arq = "res://arte/manchas/%s.png" % ("no_1" if nome.begins_with("no_") else "comum")
		_folhas[nome] = load(arq)
	return _folhas[nome]

func _variante(m: Mancha, folha: Texture2D) -> int:
	var n := folha.get_width() * LINHAS / folha.get_height() / FASES
	if m.tipo == "farpa":
		return posmod(roundi((m.angulo() - PI / 4.0) / TAU * n), n)
	if m.tipo == "balanco" or m.firme and quadro == 5:      # a tinta fica para trás do balanço
		return 1 if absf(m.v.x) < PARADO else (0 if m.v.x < 0.0 else 2)
	if m.tipo == "trem":      # locomotiva para cada lado; o vagão serve aos dois
		return 2 if m.get("papel") == 1 else (0 if m.v.x < 0.0 else 1)
	if m.tipo == "fila":
		return m.get("papel")      # líder em estrela, meio, última no anel, solta
	if m.tipo == "roda":
		if not m.par:
			return 3 + int(absf(m.vgiro) * 1000.0) % 2      # perdeu o par: uma metade só
		return _giro(m, (m.p + m.par.p) * 0.5)
	if m.tipo == "no_colo":
		return 0 if m.fechada else 1
	if quadro == 7 and (m.firme or m.espelho):
		return _giro(m, m.campo.casa_no)
	if m.firme and m.par:
		return 0 if m.p.x < m.par.p.x else 1      # as metades ficam com o rasgo para dentro
	return int(absf(m.vgiro) * 1000.0) % n

## Os braços do redemoinho ficam para trás: 0 no sentido do relógio, 1 parada, 2 no contrário.
func _giro(m: Mancha, centro: Vector2) -> int:
	if m.v.length() < PARADO:
		return 1
	return 0 if (m.p - centro).cross(m.v) > 0.0 else 2

func _carimbar(em: CanvasItem, folha: Texture2D, linha: int, coluna: int, p: Vector2, tamanho := 1.0, cor := Color.WHITE) -> void:
	var lado := folha.get_height() / float(LINHAS)
	var t := lado * PIXEL * tamanho
	em.draw_texture_rect_region(folha, Rect2(p - Vector2(t, t) * 0.5, Vector2(t, t)), Rect2(coluna * lado, linha * lado, lado, lado), cor)

## Contraste alto: um contorno branco e outro, preto, por fora. A linha do clarão é a silhueta cheia, e a borda escura da mancha cobre o primeiro pixel em volta.
func _contornar(em: CanvasItem, folha: Texture2D, coluna: int, p: Vector2, tamanho: float) -> void:
	for volta: Array in [[3.0, Color.BLACK], [2.0, Color.WHITE]]:
		for d: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			_carimbar(em, folha, CLARAO, coluna, p + d * PIXEL * volta[0], tamanho, volta[1])

## A chama sobre a metade acesa do nó de O Batizado: três gotas que tremem.
func _vela(em: CanvasItem, m: Mancha) -> void:
	var topo := m.p - Vector2(0, m.meia + 24.0)
	var treme := sin(m.idade * 9.0) * PIXEL
	_gota(em, topo, 6, Color("ff9a3c"), 1.0)
	_gota(em, topo + Vector2(treme * 0.5, -5.0 * PIXEL), 4, Manchas.OURO, 1.0)
	_gota(em, topo + Vector2(treme, -8.5 * PIXEL), 2, Color("fff6d0"), 1.0)

## A linha de uma investida anunciada.
func _mirar(em: CanvasItem, m: Mancha) -> void:
	for k in 14:
		_gota(em, m.p + m.mira * (50.0 + k * 40.0), 2, m.cor, 0.9 - k * 0.05)

## Respingos em volta das que importam.
func _orbitar(em: CanvasItem, m: Mancha) -> void:
	for k in 4:
		var a := m.idade * 1.3 + TAU * k / 4.0
		_gota(em, m.p + Vector2.from_angle(a) * (m.meia * 1.4 + 10.0), 2, Manchas.OURO if m.ouro else m.cor, 0.9)

func _gota(em: CanvasItem, p: Vector2, pixels: int, cor: Color, forca: float) -> void:
	var t := pixels * PIXEL * 0.5
	em.draw_rect(Rect2(p - Vector2(t + PIXEL * 0.7, t + PIXEL * 0.7), Vector2(t + PIXEL * 0.7, t + PIXEL * 0.7) * 2.0), Color(ESCURO, 0.7 * forca))
	em.draw_rect(Rect2(p - Vector2(t, t), Vector2(t, t) * 2.0), Color(cor, forca))
