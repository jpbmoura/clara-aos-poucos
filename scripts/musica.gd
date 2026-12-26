class_name Musica
extends Node
## Música que nunca para: todas as camadas do tema tocam juntas o tempo todo, em laço,
## e cada situação do jogo só muda o volume delas. Também guarda o relógio da batida.
## Para trocar de tema: acrescente uma entrada em dados/musica.json e chame abrir_tema().

## Volume de cada camada (0 a 1) por situação. "abafada" é melodia + harmonia já filtradas; "piano" é o tema inteiro só no piano.
const MISTURA := {
	"menu": { "piano": 1.0 },
	"completo": { "melodia": 1.0, "harmonia": 1.0 },
	"run": { "melodia": 1.0, "harmonia": 1.0, "batida": 1.0 },
	"loja": { "abafada": 0.95 },
	"segredo": { "melodia": 1.0, "harmonia": 0.3 },
	"silencio": {},                                       # só na revelação de O Ateliê
}
const SITUACAO := { MENU: "menu", RUN: "run", LOJA: "loja", SEGREDO: "segredo", COMPLETO: "completo", SILENCIO: "silencio" }
const PRINCIPAL := "choro"      ## tema do menu, da carta final e dos créditos; saindo do menu, vale o do quadro
const T_TROCA := 0.9         ## segundos para uma camada entrar ou sair
const T_TEMA := 3.5          ## segundos da fusão entre dois temas, para a troca ao sair do menu ser sutil
const T_BATIDA := 0.25       ## a batida entra mais rápido, para o primeiro golpe já ter chão
const EFEITOS := -4.0        ## dB: os efeitos ficam abaixo do tema

var batida := 0.6            ## segundos por batida da música
var passo := 0.6             ## segundos entre dois golpes
var golpes := 1              ## golpes por batida
var laco := 1.0              ## duração do laço em segundos
var compasso := 4
const ADIANTA := 0.02        ## o quadro leva um instante até aparecer na tela

var tempo := 0.0             ## segundos de música que o jogador está ouvindo
var ajuste := 0.0            ## correção manual de atraso, em segundos
var tocando := false
var energia := 0.0
enum { MENU, RUN, LOJA, SEGREDO, COMPLETO, SILENCIO }
var modo := MENU:
	set(v):
		modo = v
		_escolher_tema()
var tema_do_quadro := "":     ## toca na run e, abafado, na bancada e nas cartas
	set(v):
		tema_do_quadro = v
		_escolher_tema()
var lugar := Vector2.ZERO    ## fração azul e fração restaurada sob o quadrado
var secando := 0.0           ## 0..1 nos últimos segundos de solvente
var simula := false          ## testes sem som: o relógio só anda com os quadros
var erro := 0.0              ## distância entre o relógio e o áudio, para diagnóstico

var _camadas := {}            ## nome: AudioStreamPlayer
var _vol := {}                ## nome: volume atual, de 0 a 1
var _fusao := 0.0             ## segundos que faltam da fusão entre temas
var _saindo: Array[Dictionary] = []   ## camadas do tema anterior, sumindo: { som, vol }
var tema := ""                ## nome do tema aberto
var _guia: AudioStreamPlayer  ## a primeira camada marca o tempo
var _acordes: Array = []      ## [{ em: batida, notas: [0..11] }]
var _bruto := 0.0
var _pos_ant := -1.0
var _notas: Array[AudioStreamPlayer] = []
var _vez := 0
var _fila: Array[Vector3] = []   ## hora, tom, volume
var _sons := {}
var _janela: JavaScriptObject   ## só no navegador; ver casca.html
var _raspa: AudioStreamPlayer
var _raspa_vol := 0.0
var _mar := 0.0              ## 0 a 1: barulho da água
var _ult_moeda := 0.0
var _grau_moeda := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS        # a pausa congela a run, não a música
	for b: String in ["Musica", "Efeitos"]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	if AudioServer.get_bus_effect_count(0) == 0:      # muitas manchas estourando juntas passavam do teto e chiavam
		AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	if OS.has_feature("web"):
		_janela = JavaScriptBridge.get_interface("window")
	for i in 12:
		_notas.append(_tocador(load("res://audio/nota.wav"), -10.0))
	for nome in ["golpe", "estouro", "moeda"]:
		_sons[nome] = _tocador(load("res://audio/%s.wav" % nome), -8.0)
	_raspa = _tocador(_laco("raspa"), -60.0)

func _escolher_tema() -> void:
	if tema_do_quadro != "":
		abrir_tema(PRINCIPAL if modo in [MENU, SILENCIO] else tema_do_quadro)

## Carrega um tema de dados/musica.json. Com a música tocando, um tema da mesma duração entra
## na mesma posição enquanto o outro some, e o relógio não muda. Os outros começam do início.
func abrir_tema(nome: String) -> void:
	if nome == tema:
		return
	var t: Dictionary = (load("res://dados/musica.json") as JSON).data[nome]
	var mesmo_ritmo := is_equal_approx(batida, t.batida) and is_equal_approx(laco, t.batida * t.batidas)
	var continua := tocando and mesmo_ritmo
	var onde := fposmod(_bruto, laco)
	for c: String in _camadas:
		_saindo.append({ som = _camadas[c], vol = _vol[c] })
	_camadas = {}
	_vol = {}
	tema = nome
	_fusao = T_TEMA if continua else 0.0
	batida = t.batida
	laco = t.batida * t.batidas
	compasso = int(t.compasso)
	_acordes = t.acordes
	if not mesmo_ritmo:
		mudar_golpes(int(t.golpes_por_batida))
	for c: String in t.camadas:
		var s: AudioStreamOggVorbis = load(t.camadas[c])
		s.loop = true
		_camadas[c] = _tocador(s, -60.0, "Musica")
		_vol[c] = 0.0
	_guia = _camadas.values()[0]
	if continua:
		for a: AudioStreamPlayer in _camadas.values():
			a.play(onde)
	elif tocando:
		comecar()

func mudar_golpes(n: int) -> void:
	golpes = n
	passo = batida / n

func _laco(nome: String) -> AudioStreamWAV:
	var s: AudioStreamWAV = load("res://audio/%s.wav" % nome)
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = s.data.size() / (4 if s.stereo else 2)
	return s

func _tocador(s: AudioStream, db: float, canal := "Efeitos") -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new()
	a.stream = s
	a.volume_db = db
	a.bus = canal
	add_child(a)
	return a

func comecar() -> void:
	if _janela:
		_janela.muralNova()
	for a: AudioStreamPlayer in _camadas.values():
		a.play()
	if not _raspa.playing:
		_raspa.play()
	_bruto = 0.0
	tempo = 0.0
	_fila.clear()
	tocando = true

func _process(dt: float) -> void:
	if not tocando:
		return
	# O relógio anda com os quadros e é puxado de leve para a posição real do áudio.
	_bruto += dt
	var pos := _posicao()
	if not simula and pos != _pos_ant and pos > 0.0:
		erro = fposmod(pos - _bruto + laco * 0.5, laco) - laco * 0.5
		_bruto += erro if absf(erro) > 0.06 else erro * 0.08
	_pos_ant = pos
	tempo = _bruto if simula else _bruto - _atraso() + ADIANTA + ajuste

	while _fila.size() > 0 and _fila[0].x <= _bruto:
		var n: Vector3 = _fila.pop_front()
		var a := _notas[_vez]
		_vez = (_vez + 1) % _notas.size()
		a.pitch_scale = pow(2.0, (n.y - 69.0) / 12.0)
		a.volume_db = n.z
		a.play()

	energia = maxf(0.0, energia - dt * 0.22)
	_fusao = maxf(0.0, _fusao - dt)
	var lento := T_TEMA if _fusao > 0.0 and modo not in [RUN, SILENCIO] else T_TROCA
	var alvo: Dictionary = MISTURA[SITUACAO[modo]]
	for c: String in _camadas:
		var v: float = alvo.get(c, 0.0)
		if modo == RUN:
			# o arpejo aparece sobre a pintura restaurada e quando as manchas estouram
			if c == "brilho":
				v = clampf(maxf(lugar.x * 0.35 + lugar.y, energia * 0.7), 0.0, 1.0) * (1.0 - secando)
			elif c == "harmonia":
				v = 1.0 - 0.5 * secando
		var t := T_BATIDA if c == "batida" and modo == RUN else lento
		_vol[c] = move_toward(_vol[c], v, dt / t)
		var alto: float = v * _curva(_vol[c] / v) if _fusao > 0.0 and v > 0.0 else _vol[c]
		(_camadas[c] as AudioStreamPlayer).volume_db = linear_to_db(maxf(0.0001, alto))
	for x: Dictionary in _saindo:
		x.vol = move_toward(x.vol, 0.0, dt / lento)
		x.som.volume_db = linear_to_db(maxf(0.0001, _curva(x.vol)))
		if x.vol <= 0.0:
			x.som.queue_free()
	_saindo = _saindo.filter(func(x: Dictionary) -> bool: return x.vol > 0.0)
	_raspa_vol = maxf(0.0, _raspa_vol - dt * 5.0)
	_raspa.volume_db = linear_to_db(maxf(0.001, maxf(_raspa_vol * 0.16, _mar * 0.22)))
	_raspa.pitch_scale = 1.0 - 0.5 * _mar

## Sobe depressa e chega devagar: dois temas em fusão somam sempre o mesmo volume, sem buraco no meio.
func _curva(v: float) -> float:
	return sin(clampf(v, 0.0, 1.0) * PI * 0.5)

func _posicao() -> float:
	if _janela:
		var p: float = _janela.muralPosicao()
		if p >= 0.0:
			return p
	return _guia.get_playback_position() + AudioServer.get_time_since_last_mix()

func _atraso() -> float:
	if _janela:
		return minf(_janela.muralAtraso(), 0.3)
	return minf(AudioServer.get_output_latency(), 0.3)

## Notas do acorde que está soando na hora h, da mais grave para a mais aguda.
func _notas_do_acorde(h: float, de := 60, ate := 91) -> Array[int]:
	var b := fposmod(h, laco) / batida + 0.01
	var classes: Array = _acordes[0].notas
	for a in _acordes:
		if a.em <= b:
			classes = a.notas
	var r: Array[int] = []
	for m in range(de, ate):
		if classes.has(float(m % 12)) or classes.has(m % 12):
			r.append(m)
	return r

## n notas do acorde, subindo, a partir de uma altura de 0 a 1.
func _subir(n: int, altura: float, db: float, cada := 0.25) -> void:
	var semi := batida * 0.25
	var ini := ceilf(_bruto / semi - 0.35) * semi
	for k in n:
		var h := ini + k * batida * cada
		var ns := _notas_do_acorde(h)
		_fila.append(Vector3(h, ns[mini(roundi(altura * (ns.size() - 5)) + k, ns.size() - 1)], db - k * 0.8 + EFEITOS))

func mar(v: float) -> void:
	_mar = v

## O nó se dissolve em sete batidas.
func duracao_no() -> float:
	return 2.2 if simula else batida * 7.0

func raspar(n: int) -> void:
	_raspa_vol = minf(1.0, _raspa_vol + n * 0.02)

## altura 0 (chão) a 1 (topo): quem limpa em cima toca mais agudo.
func golpe(quebrou: int, atingiu: int, altura: float, forte: bool) -> void:
	if atingiu > 0:
		_som("golpe", -9.0 + (2.0 if forte else 0.0), randf_range(0.94, 1.06))
	if quebrou == 0:
		return
	energia = minf(1.0, energia + 0.10 + quebrou / 160.0)
	_som("estouro", clampf(-20.0 + quebrou * 0.13, -20.0, -9.0), randf_range(0.92, 1.12))
	_subir(clampi(1 + quebrou / 12, 1, 4), altura, -9.0)
	if _fila.size() > 8:
		_fila = _fila.slice(-8)

func moeda() -> void:
	if _bruto - _ult_moeda < 0.05:
		return
	_grau_moeda = _grau_moeda + 1 if _bruto - _ult_moeda < 0.3 else 0
	_ult_moeda = _bruto
	var ns := _notas_do_acorde(_bruto, 83, 107)
	_som("moeda", -19.0, pow(2.0, (ns[mini(_grau_moeda, ns.size() - 1)] - 100.0) / 12.0))

func final() -> void:
	modo = COMPLETO
	_subir(9, 0.0, -5.0, 0.125)

func segredo() -> void:
	modo = SEGREDO

func compra() -> void:
	_som("moeda", -8.0, 0.8)
	_subir(2, 0.5, -11.0)

## O destaque do menu passou para outro item.
func passar() -> void:
	_som("moeda", -20.0, 0.6)

func confirmar() -> void:
	_som("moeda", -11.0, 0.9)
	_subir(2, 0.4, -14.0)

## Um quadro encosta na mesa.
func pousar() -> void:
	_som("golpe", -4.0, 0.5)

func pista() -> void:
	_subir(4, 0.6, -9.0)

func secou() -> void:
	_som("estouro", -10.0, 0.45)
	_som("golpe", -5.0, 0.6)

func _som(nome: String, db: float, tom: float) -> void:
	var a: AudioStreamPlayer = _sons[nome]
	a.volume_db = db + EFEITOS
	a.pitch_scale = tom
	a.play()

func volumes() -> Dictionary:
	return _vol
