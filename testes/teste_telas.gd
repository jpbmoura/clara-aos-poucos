extends SceneTree
## Passa por todas as telas fora da run como um jogador: menu, opções, abertura, pausa, carta, chegada, créditos e o final.
## Uso: godot --headless --fixed-fps 30 --path . -s res://testes/teste_telas.gd
## Com tela e --write-movie, o mesmo roteiro vira um vídeo; `-- --devagar` deixa os textos correrem inteiros e `-- --so=final` escolhe uma parte.
var _falhas := 0
var _devagar := false
var j: Node2D

func _confere(nome: String, ok: bool) -> void:
	print(("OK     " if ok else "FALHOU ") + nome)
	_falhas += 0 if ok else 1

func _espere(segundos: float) -> void:
	for i in ceili(segundos * 30.0):
		await process_frame

## Roda até a condição valer. Devolve false se passar do limite.
func _ate(condicao: Callable, limite := 60.0) -> bool:
	for i in ceili(limite * 30.0):
		if condicao.call():
			return true
		await process_frame
	return false

func _clique(p := Vector2(960, 540)) -> void:
	j.atelie.clicar(p)
	await process_frame

func _tecla(acao: String) -> void:
	var ev := InputEventAction.new()
	ev.action = acao
	ev.pressed = true
	j._unhandled_input(ev)
	await process_frame

func _init() -> void:
	var so := ""
	for a in OS.get_cmdline_user_args():
		_devagar = _devagar or a == "--devagar"
		if a.begins_with("--so="): so = a.trim_prefix("--so=")
	j = (load("res://principal.tscn") as PackedScene).instantiate()
	root.add_child(j)
	await process_frame
	j.prog.grava = false
	Opcoes.grava = false
	j.musica.simula = true
	j.prog.zerar()
	j._por_quadro()
	j._menu()
	for parte: Array in [["menu", _menu], ["abertura", _abertura], ["pausa", _pausa], ["carta", _carta], ["fim", _fim], ["final", _final]]:
		if so == "" or so == parte[0]:
			await parte[1].call()
	quit(1 if _falhas > 0 else 0)

func _menu() -> void:
	var m: Menu = j.atelie.menu_inicial
	await _ate(m.lista.pronta)
	await _espere(1.0)
	_confere("menu sem progresso começa em Começar", m.lista.itens[0].texto == tr("MENU_COMECAR") and m.lista.itens.size() == 4)
	await _tecla("ui_down")
	await _espere(0.5)
	await _tecla("ui_accept")
	await _ate(m.lista.pronta)
	var antes := Opcoes.musica
	await _tecla("ui_left")
	_confere("a barra de volume muda a música", Opcoes.musica == antes - 1)
	await _tecla("ui_right")
	await _espere(1.0)
	await _tecla("ui_cancel")
	_confere("Esc volta das opções", m.lista.itens[0].id == "jogar")
	await _ate(m.lista.pronta)
	m._escolheu("creditos")
	_confere("créditos abrem", j.atelie.creditos.visible and not m.visible)
	await _espere(3.0)
	await _tecla("ui_cancel")
	_confere("créditos voltam ao menu", m.visible)

func _abertura() -> void:
	j._menu()
	await _ate(j.atelie.menu_inicial.lista.pronta)
	await _espere(0.5)
	await _tecla("ui_accept")
	var a: Abertura = j.atelie.abertura
	_confere("Começar abre a abertura", a.visible)
	await _espere(6.4 if _devagar else 0.5)
	if not _devagar:
		await _clique()                # pula o letreiro
		await _espere(1.4)
	await _clique()                    # abre o envelope
	await _espere(2.0)
	if _devagar:
		await _ate(a.papel.pronto)
		await _espere(2.0)
	else:
		await _clique()                # completa a carta
	_confere("carta de abertura inteira", a.papel.pronto() and a.papel.visible)
	await _clique()
	_confere("a chegada do quadro vem depois", await _ate(func() -> bool: return j.atelie.chegada.visible, 3.0))
	await _chegar()
	_confere("o primeiro quadro vai direto para a run", await _ate(func() -> bool: return j.fase == j.RUN, 3.0))

func _chegar() -> void:
	var c: Chegada = j.atelie.chegada
	if _devagar:
		await _ate(c._regra.pronto)
		await _espere(1.5)
	else:
		await _clique()
	await _clique()

func _pausa() -> void:
	if j.fase != j.RUN:
		j._nova_run()
	await _espere(3.0)
	var s: float = j.solvente
	var b: float = j._batida0
	j._pausar()
	await _espere(2.3)
	_confere("a pausa congela o solvente", j.solvente == s and paused)
	j.pausa._contar()
	_confere("a run volta depois da contagem", await _ate(func() -> bool: return not paused, 5.0))
	_confere("a volta cai no mesmo ponto do compasso", is_zero_approx(fposmod(j._batida0 - b + 0.001, 4.0) - 0.001))
	await _espere(1.0)
	_confere("o tempo parado não gasta solvente", s - j.solvente < 3.5)
	j._pausar()
	await _espere(0.5)
	j.pausa._escolheu("encerrar")
	_confere("encerrar leva à bancada", await _ate(func() -> bool: return j.atelie.tela == Atelie.LOJA, 5.0))

## Vence a tela atual sem lutar.
func _vencer() -> void:
	j._nova_run()
	await _espere(0.5)
	j._venceu_no(Vector2(960, 540))
	await _ate(func() -> bool: return j.atelie.tela == Atelie.VITORIA, 15.0)

func _carta() -> void:
	j.prog.zerar()
	j.prog.quadro = 1
	j._por_quadro()
	await _vencer()
	var c: CartaQuadro = j.atelie.carta_quadro
	_confere("a carta do quadro chega", c.visible)
	await _clique()
	_confere("clique da luta não pula a pintura", c.visible and c.idade < 0.0)
	if _devagar:
		await _ate(c.papel.pronto)
		await _espere(2.5)
	else:
		await _espere(2.0)
		await _clique()
	await _clique(CartaQuadro.BOTAO.get_center())
	_confere("o quadro seguinte chega", j.atelie.chegada.visible)
	await _chegar()
	_confere("nos outros quadros a bancada vem antes da run", j.atelie.tela == Atelie.LOJA)

func _fim() -> void:
	j.prog.quadro = j.prog.quadros.size() - 1
	j._por_quadro()
	await _vencer()
	await _espere(2.0)
	await _clique()
	await _clique(CartaQuadro.BOTAO.get_center())
	_confere("depois da última tela vem o fim", j.atelie.fim.visible)
	await _espere(5.0)
	await _clique(j.atelie.fim._bt_menu().get_center())
	_confere("o fim volta ao menu", j.atelie.menu_inicial.visible)
	await _espere(1.5)

func _final() -> void:
	var f: Final = j.atelie.final
	f.automatico = true
	j.atelie.abrir(Atelie.FINAL)
	var vistas := {}
	var chegou := await _ate(func() -> bool:
		vistas[f.parte] = true
		return j.atelie.creditos.visible, 60.0)
	_confere("o final chega aos créditos", chegou)
	_confere("o final passa pelo quadro, pela carta e pelo nome do jogo", vistas.size() == 3)
