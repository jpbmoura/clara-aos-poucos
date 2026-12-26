class_name Diario
extends Node
## Só na versão de teste (característica "teste" da exportação): anota num arquivo de texto o tempo de cada rodada, as compras,
## onde a pessoa parou e se o jogo correu liso. Não envia nada: quem testa manda o arquivo se quiser. Só observa o jogo, sem mexer nele.
## Com `-- --demo --medir`, joga sozinho com todos os potes por um minuto e meio, anota a fluidez e fecha.

const NOME := "diario-do-teste.txt"
const LENTO := 1000.0 / 50.0       ## milissegundos: acima disto, quem joga a 60 quadros por segundo sente a engasgada
const MEDICAO := 90.0
const TELAS := { Atelie.INICIO: "menu", Atelie.CARTA: "carta ou chegada", Atelie.LOJA: "bancada", Atelie.VITORIA: "quadro pronto e carta", Atelie.FIM: "fim", Atelie.FINAL: "final", Atelie.CADERNO: "caderno", Atelie.ESCOLHA: "escolha do quadro" }

var jogo: Node2D
var caminho := ""
var medindo := false
var _arquivo: FileAccess
var _antes := 0                    ## microssegundos do último quadro desenhado
var _t := 0.0                      ## segundos desde que o jogo abriu
var _na_run := false
var _tela := -1
var _desde := 0.0                  ## quando a rodada de agora começou
var _tela_desde := 0.0             ## o mesmo, para a tela: as duas trocam no mesmo quadro
var _pausado := 0.0
var _pausas := 0
var _em_pausa := false
var _com_controle := 0.0
var _mais_manchas := 0
var _ms := PackedFloat32Array()    ## duração de cada quadro desenhado na rodada
var _niveis := {}
var _comprou := false
var _primeira_run := -1.0
var _quadro := 0
var _suave := false
var _ajuste := 0.0

static func ligado() -> bool:
	return OS.has_feature("teste")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	medindo = "--medir" in OS.get_cmdline_user_args()
	_abrir()
	_niveis = jogo.prog.niveis.duplicate()
	_comprou = _niveis.values().any(func(n: int) -> bool: return n > 0)
	_quadro = jogo.prog.quadro
	_suave = Opcoes.suave
	_ajuste = Opcoes.ajuste
	_cabecalho()
	if medindo:
		_preparar_medicao()
	_antes = Time.get_ticks_usec()

## Ao lado do jogo, onde é fácil de achar; se a pasta não deixar gravar, junto do progresso.
func _abrir() -> void:
	var lugares := [caminho] if caminho != "" else [OS.get_executable_path().get_base_dir().path_join(NOME), "user://" + NOME]
	for lugar: String in lugares:
		_arquivo = FileAccess.open(lugar, FileAccess.READ_WRITE if FileAccess.file_exists(lugar) else FileAccess.WRITE)
		if _arquivo:
			_arquivo.seek_end()
			return

func _cabecalho() -> void:
	var versao := OS.get_executable_path().get_base_dir().path_join("versao.txt")
	var tela := DisplayServer.screen_get_size()
	_linha("")
	_linha("==== %s, versão %s" % [Time.get_datetime_string_from_system(false, true), FileAccess.get_file_as_string(versao).strip_edges() if FileAccess.file_exists(versao) else "sem número"])
	_linha("Computador: %s, %s, %s, %.0f GB de memória, tela de %d x %d a %.0f Hz" % [OS.get_distribution_name(), OS.get_processor_name(), RenderingServer.get_video_adapter_name(), OS.get_memory_info().physical / 1073741824.0, tela.x, tela.y, DisplayServer.screen_get_refresh_rate()])
	if not medindo:
		_linha("Começa em %s, com %d%% limpo" % [_onde(), floori(jogo.prog.ficha().limpo * 100.0)])

func _linha(texto: String) -> void:
	if _arquivo:
		_arquivo.store_line(texto)
		_arquivo.flush()               # se o jogo travar, o que já aconteceu está salvo

func anotar(texto: String) -> void:
	_linha("[%s] %s" % [_relogio(_t), texto])

static func _relogio(s: float) -> String:
	return "%02d:%02d:%02d" % [int(s) / 3600, int(s) / 60 % 60, int(s) % 60]

func _onde() -> String:
	return "fim da história" if jogo.prog.acabou() else _nome(jogo.prog.quadro)

func _nome(i: int) -> String:
	var q: Dictionary = jogo.prog._quadros_pt.quadros[i]      # sempre em português, para os diários baterem entre si
	return "%s, parte %d de %d" % [q.nome, q.tela[0], q.tela[1]]

func _process(_dt: float) -> void:
	var agora := Time.get_ticks_usec()
	var ms := (agora - _antes) / 1000.0
	_antes = agora
	_t += ms / 1000.0
	_ver_pausa(ms / 1000.0)
	_ver_opcoes()
	if _na_run and not _em_pausa:
		_ms.append(ms)
		_mais_manchas = maxi(_mais_manchas, jogo.manchas.lista.size())
		_com_controle += ms / 1000.0 if Direcional.no_controle else 0.0
	var run: bool = jogo.fase in [jogo.RUN, jogo.FECHANDO, jogo.NO]      # a vitória só entra na ficha no fim do fecho
	if medindo:
		_na_run = run
		if _t > MEDICAO:
			_fechar_medicao()
		return
	if run != _na_run:
		if run:
			_comecou_rodada()
		else:
			_acabou_rodada()
	if jogo.atelie.tela != _tela:
		_trocou_tela()
	if jogo.prog.quadro != _quadro:
		_passou_quadro()

func _ver_pausa(s: float) -> void:
	if jogo.pausa.visible:
		_pausado += s
		_pausas += 0 if _em_pausa else 1
	_em_pausa = jogo.pausa.visible

func _ver_opcoes() -> void:
	if Opcoes.suave != _suave:
		_suave = Opcoes.suave
		anotar("Modo suave %s" % ("ligado" if _suave else "desligado"))
	if not is_equal_approx(Opcoes.ajuste, _ajuste):
		_ajuste = Opcoes.ajuste
		anotar("Ajuste da pincelada: %d ms" % roundi(_ajuste * 1000.0))

func _comecou_rodada() -> void:
	_ver_compras()
	_na_run = true
	_desde = _t
	_pausado = 0.0
	_pausas = 0
	_com_controle = 0.0
	_mais_manchas = 0
	_ms.clear()
	if _primeira_run < 0.0:
		_primeira_run = _t

func _acabou_rodada() -> void:
	_na_run = false
	var de_novo: bool = jogo.prog.revendo()
	var f: Dictionary = jogo.prog.ficha() if de_novo else jogo.prog.fichas[_quadro]
	var s := "Rodada %d de %s: %s" % [f.runs, _nome(jogo.prog.qual() if de_novo else _quadro) + (" (de novo)" if de_novo else ""), _duracao(_t - _desde - _pausado)]
	s += ", onda %d, %d%% limpo, crosta %s, %s, até %d manchas" % [jogo.manchas.onda, floori(f.limpo * 100.0), "acordada" if f.no else "dormindo", _fluidez(), _mais_manchas]
	s += ", com controle" if _com_controle > (_t - _desde) * 0.5 else ""
	s += ", %d pausa(s), %s" % [_pausas, _duracao(_pausado)] if _pausas > 0 else ""
	anotar(s)

## Quanto tempo a pessoa ficou em cada tela: mostra se leu as cartas ou passou direto.
func _trocou_tela() -> void:
	if TELAS.has(_tela):
		if _tela == Atelie.LOJA:
			_ver_compras()
		anotar("%s: %s" % [_maiuscula(TELAS[_tela]), _duracao(_t - _tela_desde)])
	if jogo.atelie.tela != Atelie.NADA:
		_tela_desde = _t
	_tela = jogo.atelie.tela

func _maiuscula(s: String) -> String:
	return s.left(1).to_upper() + s.substr(1)

func _ver_compras() -> void:
	var novas := []
	for x: Dictionary in jogo.prog._arvore_pt.upgrades:
		if jogo.prog.niveis[x.id] > _niveis.get(x.id, 0):
			novas.append("%s %d" % [x.nome, jogo.prog.niveis[x.id]])
	_niveis = jogo.prog.niveis.duplicate()
	if novas.is_empty():
		return
	anotar("Comprou: %s" % ", ".join(novas))
	if not _comprou and _primeira_run >= 0.0:
		anotar("PRIMEIRA COMPRA: até %s depois do começo da primeira rodada" % _duracao(_t - _primeira_run))
	_comprou = true

func _passou_quadro() -> void:
	if jogo.prog.quadro > _quadro:
		var f: Dictionary = jogo.prog.fichas[_quadro]
		anotar("TERMINOU %s: %d rodadas, %s jogando, %d pista(s)" % [_nome(_quadro), f.runs, _duracao(f.segundos), f.pistas.size()])
	_quadro = jogo.prog.quadro

static func _duracao(s: float) -> String:
	return "%d s" % roundi(s) if s < 60.0 else "%d min %02d s" % [roundi(s) / 60, roundi(s) % 60]

## Média, o centésimo mais lento e a parte do tempo em quadros lentos.
func _fluidez() -> String:
	if _ms.is_empty():
		return "sem medida de fluidez"
	var soma := 0.0
	var lento := 0.0
	for x in _ms:
		soma += x
		lento += x if x > LENTO else 0.0
	var ordem := _ms.duplicate()
	ordem.sort()
	return "%d fps (1%% mais lento: %d), %.1f%% do tempo engasgando" % [roundi(1000.0 * _ms.size() / soma), roundi(1000.0 / ordem[int(ordem.size() * 0.99)]), 100.0 * lento / soma]

# ---------- a medição ----------

## A Praia com a maré, mas com a tinta e as manchas do último quadro e a árvore cheia: o pior caso, sem mostrar o fim da história.
func _preparar_medicao() -> void:
	var prog: Progresso = jogo.prog
	var ids: Array = prog.quadros.map(func(q: Dictionary) -> String: return q.id)
	var duro: Dictionary = prog.quadros[ids.find("atelie3")]
	prog.quadro = ids.find("praia1")
	for campo: String in ["dureza", "adere", "esponja", "demaos", "ritmo_ref", "manchas", "sorteio"]:
		prog.atual()[campo] = duro[campo]
	for x: Dictionary in prog.upgrades:
		prog.niveis[x.id] = int(x.max)
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	jogo._por_quadro()
	jogo._nova_run()

func _fechar_medicao() -> void:
	set_process(false)
	_linha("MEDIÇÃO com todos os potes: %s, até %d manchas" % [_fluidez(), _mais_manchas])
	get_tree().quit()

func _exit_tree() -> void:
	if medindo or _arquivo == null:
		return
	if _na_run:
		anotar("Fechou no meio de uma rodada de %s, aos %s dela" % [_onde(), _duracao(_t - _desde - _pausado)])
	else:
		_ver_compras()
		anotar("Fechou em: %s, %s" % [TELAS.get(_tela, "outra tela"), _onde()])
	_linha("Tempo com o jogo aberto: %s" % _duracao(_t))
