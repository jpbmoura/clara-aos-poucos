class_name Licoes
extends Label
## Os primeiros minutos (GDD, "Primeiros minutos"): a primeira run ensina por passos, e cada frase aparece uma vez só.
## Quem recomeça do zero não vê as frases de novo: as já vistas ficam no save, fora do progresso.

enum { PARADA, AVANCA, LIVRE } ## a mancha que não se mexe, a que avança devagar e a run de verdade

const DURA := 5.0
const RESPIRO := 1.4           ## segundos entre o primeiro estouro e a segunda mancha: tempo de ver o azul

var prog: Progresso
var manchas: Manchas
var etapa := LIVRE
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
		"gota": return tr("LICAO_GOTA")
		"anil": return tr("LICAO_ANIL")
		"pista": return tr("LICAO_PISTA")
		"no_colo": return tr("LICAO_NO_COLO")
		"mao": return tr("LICAO_MAO")
		"evapora": return tr("LICAO_EVAPORA")
		"pano": return tr("LICAO_PANO")
	return tr("LICAO_NO")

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
		if "gota" not in prog.frases and manchas.lista.any(func(m: Mancha) -> bool: return m.tipo == "gota" and m.nasce <= 0.0):
			dizer("gota")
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
