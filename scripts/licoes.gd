class_name Licoes
extends Label
## Os primeiros minutos (GDD, "Primeiros minutos"): a primeira run ensina por passos, e cada frase aparece uma vez só.
## Daí em diante, mancha, crosta ou regra que aparece pela primeira vez congela a rodada e ganha um cartão (novidades.gd).
## Quem recomeça do zero não vê nada disso de novo: o que já foi visto fica no save, fora do progresso.

signal novidade(ficha: Array[String], m: Mancha, id: String)

enum { PARADA, AVANCA, LIVRE } ## a mancha que não se mexe, a que avança devagar e a run de verdade

const DURA := 5.0
const FOLGA := 3.0             ## segundos de jogo entre um cartão e outro
const ENTRADA := 0.8           ## e antes do primeiro: congelar no quadro em que a run abre deixaria a tela anterior pintada
const RESPIRO := 1.4           ## segundos entre o primeiro estouro e a segunda mancha: tempo de ver o azul

var prog: Progresso
var manchas: Manchas
var sem_cartoes := false       ## o jogador automático não lê
var etapa := LIVRE
var _novidades := Novidades.new()
var _folga := 0.0
var _garante := false          ## a run só acaba com o dinheiro da primeira compra
var _alvo: Mancha
var _espera := 0.0
var _t := 0.0

func _init() -> void:
	position = Vector2(0, 866)
	size = Vector2(1920, 84)
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate.a = 0.0
	add_theme_font_override("font", load("res://fontes/Jersey15-Regular.ttf"))
	add_theme_font_size_override("font_size", 56)
	add_theme_color_override("font_color", Color("fff1d6"))
	add_theme_color_override("font_outline_color", Color(0.035, 0.035, 0.043, 0.95))
	add_theme_constant_override("outline_size", 22)

## Chamado no começo de cada run, depois de manchas.comecar().
func comecar() -> void:
	_t = 0.0
	_folga = ENTRADA
	_alvo = null
	var ficha := prog.ficha()
	_garante = prog.quadro == 0 and ficha.runs == 0 and prog.niveis.forca == 0
	etapa = PARADA if _garante else LIVRE
	manchas.guiada = _garante
	_espera = 0.5
	manchas.estreia = _estreia(int(ficha.runs))

## Do segundo quadro em diante, a mancha que nunca apareceu vem sozinha na primeira onda. Se a tela traz duas, uma por run.
func _estreia(run: int) -> String:
	if prog.quadro == 0:
		return ""
	var antigas := {}
	for q: Dictionary in prog.quadros.slice(0, prog.quadro):
		for tipo in q.manchas:
			antigas[tipo] = true
	var novas: Array = prog.atual().manchas.filter(func(tipo: String) -> bool: return not antigas.has(tipo))
	return novas[run] if run < novas.size() else ""

func dizer(id: String) -> void:
	if id in prog.frases:
		return
	prog.frases.append(id)
	text = _frase(id)
	add_theme_font_size_override("font_size", Letra.linha(get_theme_font("font"), text, 56, size.x - 60.0, 68))
	_t = DURA

func _frase(id: String) -> String:
	match id:
		"golpe": return tr("LICAO_GOLPE")
		"centro": return tr("LICAO_CENTRO")
		"solvente": return tr("LICAO_SOLVENTE")
	return tr("LICAO_PISTA")

## Mostra o cartão, se ele ainda não foi visto. Devolve false quando não há o que mostrar.
func explicar(id: String, m: Mancha = null) -> bool:
	if sem_cartoes or etapa != LIVRE or _folga > 0.0 or Novidades.MARCA + id in prog.frases:
		return false
	var ficha := _novidades.ficha(id)
	if ficha.is_empty():
		return false
	prog.frases.append(Novidades.MARCA + id)
	_folga = FOLGA
	novidade.emit(ficha, m, id)
	return true

## Procura na tela uma mancha que nunca foi explicada. `brotando` conta também as que ainda estão nascendo:
## vale quando um cartão acabou de ser lido, para a seguinte não parar o jogo de novo logo depois.
func procurar(brotando := false) -> bool:
	if sem_cartoes or etapa != LIVRE:
		return false
	if brotando:
		_folga = 0.0
	for m in manchas.lista:
		if m.morta or m.molhada or (m.nasce > 0.0 and not brotando) or manchas.pano.esconde(m.p) and not m.firme:
			continue
		if explicar(Novidades.de(m), m):
			return true
	_folga = FOLGA if brotando else _folga
	return false

## O solvente só corre, e o toque só custa, depois da segunda mancha.
func castiga() -> bool:
	return etapa == LIVRE

## Ainda falta dinheiro para a primeira Força.
func segura(ganho: float) -> bool:
	return _garante and prog.pixels + roundf(ganho) < prog.custo(prog.u("forca"))

## O jogador mandou encerrar: a garantia não o prende.
func soltar() -> void:
	_garante = false
	etapa = LIVRE

func passo(dt: float) -> void:
	_t = maxf(_t - dt, 0.6 if _t > 0.0 and etapa != LIVRE and _alvo else 0.0)      # a frase espera a pessoa agir
	modulate.a = clampf(_t * 3.0, 0.0, 1.0)
	if etapa == LIVRE:
		_folga -= dt
		if manchas.ativa and not procurar() and manchas.pano.ativo:
			explicar("pano")
		return
	if _alvo == null:
		_espera -= dt
		if _espera <= 0.0:
			_por_mancha()
	elif _alvo.morta:
		_alvo = null
		_espera = RESPIRO
		etapa += 1
		if etapa == LIVRE:
			manchas.guiada = false
			dizer("solvente")

func _por_mancha() -> void:
	var lado := 1.0 if manchas.alvo.x < Manchas.TELA.get_center().x else -1.0
	var longe := 260.0 if etapa == PARADA else 620.0
	_alvo = manchas.criar("comum", (manchas.alvo + Vector2(lado * longe, 0)).clamp(Manchas.TELA.position, Manchas.TELA.end))
	if etapa == PARADA:
		_alvo.quieta = true
		dizer("golpe")
	else:
		_alvo.veloz *= 0.7
		dizer("centro")
