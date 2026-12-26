extends SceneTree
## Passa por todas as telas fora da run como um jogador: menu, opções, abertura, pausa, carta, chegada, créditos e o final.
## Uso: godot --headless --fixed-fps 30 --path . -s res://testes/teste_telas.gd
## Apaga o progresso salvo: rode com XDG_DATA_HOME apontando para uma pasta vazia (ferramentas/conferir.sh faz isso).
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
	Opcoes.apresentadas = false
	j.musica.simula = true
	j.licoes.sem_cartoes = true
	j.prog.zerar()
	j._por_quadro()
	j._menu()
	for parte: Array in [["menu", _menu], ["conforto", _conforto], ["abertura", _abertura], ["atalhos", _atalhos], ["pausa", _pausa],
			["cartao", _cartao], ["guardar", _guardar], ["mao", _mao], ["bilhete", _bilhete], ["carta", _carta], ["bancada", _bancada], ["parede", _parede], ["caderno", _caderno], ["escolha", _escolha], ["fim", _fim], ["final", _final]]:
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
	_trocar_idioma(m)
	await _setas(m, "opcoes")
	await _setas(m, "conforto")
	m.abrir_opcoes()
	await _ate(m.lista.pronta)
	await _tecla("ui_down")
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
	var nomes: Array = j.atelie.creditos._linhas.map(func(l: Array) -> String: return l[0])
	_confere("os créditos só têm o nome de Jota", nomes == [tr("TITULO"), "João Pedro de Moura", tr("CREDITOS_OBRIGADO")])
	await _licencas(m)

func _licencas(m: Menu) -> void:
	m.abrir_opcoes()
	await _ate(m.lista.pronta)
	m._escolheu("licencas")
	var l: Licencas = j.atelie.licencas
	_confere("as opções levam às licenças", l.visible and not m.visible)
	var tudo := " ".join(l._linhas.map(func(x: Array) -> String: return x[0]))
	for s: String in ["Soft Type Project", "TakWolf", "Long Cang Project", "PERMISSION & CONDITIONS", "Godot Engine contributors"]:
		_confere("as licenças citam " + s, tudo.contains(s))
	await _espere(14.0 if _devagar else 2.0)
	await _tecla("ui_cancel")
	_confere("as licenças voltam às opções", m.visible and m._pagina == "opcoes")

## O contador só aparece com a opção ligada, e não some na pausa.
func _fps(m: Menu) -> void:
	var c: ContadorFps = j.find_children("*", "ContadorFps", true, false)[0]
	var qual: int = m.lista.itens.map(func(x: Dictionary) -> String: return x.id).find("fps")
	_confere("o FPS começa escondido", not c.visible)
	m.lista._ativar(qual)
	paused = true
	await process_frame
	await process_frame
	_confere("ligado, o FPS aparece também na pausa", c.visible and c._rotulo.text.ends_with(" FPS"))
	paused = false
	m.lista._ativar(qual)
	await process_frame
	await process_frame
	_confere("desligado, o FPS some", not c.visible)

## A página de conforto muda o jogo na hora, e o modo suave leva os três ajustes junto.
func _conforto() -> void:
	j._menu()
	var m: Menu = j.atelie.menu_inicial
	await _ate(m.lista.pronta)
	m.abrir_opcoes()
	await _ate(m.lista.pronta)
	m.lista.foco = 3
	await _tecla("ui_left")
	_confere("o ajuste da pincelada anda de 10 em 10 ms", is_equal_approx(Opcoes.ajuste, -0.01) and is_equal_approx(j.musica.ajuste, -0.01))
	await _tecla("ui_right")
	await _fps(m)
	m._escolheu("conforto")
	await _ate(m.lista.pronta)
	var ids: Array = m.lista.itens.map(func(x: Dictionary) -> String: return x.id)
	m.lista._ativar(ids.find("suave"))
	_confere("o modo suave baixa tremor, clarões e partículas", [Opcoes.tremor, Opcoes.claroes, Opcoes.particulas] == [0, 5, 5] and m.lista.itens[ids.find("claroes")].valor == 5 and is_equal_approx(j.part.parte, 0.5))
	m.lista._valer(ids.find("particulas"), 0)
	j.part.limpar()
	j._faiscas(Vector2.ZERO, Color.WHITE, 40, 5)
	_confere("com partículas no zero, nenhuma nasce", j.part.vivas == 0)
	m.lista._ativar(ids.find("suave"))
	_confere("sem o modo suave, tudo volta", [Opcoes.tremor, Opcoes.claroes, Opcoes.particulas] == [10, 10, 10])
	m.lista._ativar(ids.find("contraste"))
	_confere("o contraste chega às manchas", j.manchas.desenho.contraste)
	m.lista._ativar(ids.find("contraste"))
	j.solvente = 10.0
	j.solvente_cheio = 20.0
	m.lista._valer(ids.find("solvente"), 2)
	_confere("o solvente estendido aumenta o frasco na mesma proporção", is_equal_approx(j.solvente, 15.0) and is_equal_approx(j.solvente_cheio, 30.0))
	m.lista._valer(ids.find("solvente"), 0)
	_confere("e desligar desfaz", is_equal_approx(j.solvente, 10.0) and is_equal_approx(j.solvente_cheio, 20.0))
	await _tecla("ui_cancel")
	_confere("Esc volta do conforto para as opções", m._pagina == "opcoes")
	await _tecla("ui_cancel")
	_confere("e das opções para o menu", m._pagina == "inicio")

## Passa por todas as línguas nas opções e volta à do começo.
func _trocar_idioma(m: Menu) -> void:
	var vistos := {}
	var quadro_ok := true
	for i in Idioma.TODOS.size():
		m.lista._ativar(0)
		vistos[m._titulo.texto + m._resto.texto + m.lista.itens[1].texto] = true
		quadro_ok = quadro_ok and j.prog.quadros[0].nome == Idioma.parte("nomes", ["O Casamento"])[0]
	_confere("trocar a língua muda o título, as opções e os quadros na hora", vistos.size() == Idioma.TODOS.size() and quadro_ok)

## Em cada opção de escolha, a direita segue a ordem inteira e a esquerda a refaz de trás para a frente.
func _setas(m: Menu, pagina: String) -> void:
	m._escolheu(pagina)
	await _ate(m.lista.pronta)
	for i in m.lista.itens.size():
		if m.lista.itens[i].tipo != "chave":
			continue
		m.lista.foco = i
		var n: int = m.lista.itens[i].nomes.size()
		var ini: int = m.lista.itens[i].valor
		var ok := true
		for lado: int in [1, -1]:
			for k in n:
				await _tecla("ui_right" if lado == 1 else "ui_left")
				ok = ok and m.lista.itens[i].valor == posmod(ini + lado * (k + 1), n)
		_confere("as setas vão e voltam em " + m.lista.itens[i].id, ok)

func _abertura() -> void:
	j._menu()
	await _ate(j.atelie.menu_inicial.lista.pronta)
	await _espere(0.5)
	await _tecla("ui_accept")
	var a: Abertura = j.atelie.abertura
	var bv: BoasVindas = j.atelie.boas_vindas
	_confere("na primeira vez, antes da carta vêm volume e modo suave", bv.visible and not a.visible)
	await _ate(bv.lista.pronta)
	await _espere(1.0)
	await _tecla("ui_down")
	await _tecla("ui_left")
	_confere("o volume muda música e efeitos juntos", Opcoes.musica == Opcoes.efeitos and Opcoes.musica == 7)
	await _tecla("ui_right")
	await _tecla("ui_up")
	await _tecla("ui_up")
	await _espere(0.5)
	await _tecla("ui_accept")
	_confere("depois vem a abertura", a.visible)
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
		await _ate(c.pronta)
		await _espere(1.5)
	else:
		await _clique()
	await _clique()

func _digitar(qual: Key, com_alt := false) -> void:
	var ev := InputEventKey.new()
	ev.keycode = qual
	ev.alt_pressed = com_alt
	ev.pressed = true
	(j.pausa if j.pausa.visible else j)._unhandled_input(ev)
	await process_frame

## Os atalhos do teclado nos menus e na pausa.
func _atalhos() -> void:
	j._menu()
	var m: Menu = j.atelie.menu_inicial
	await _ate(m.lista.pronta)
	m.lista.foco = 0
	await _digitar(KEY_LEFT)
	_confere("no menu, a seta não mexe no ajuste da pincelada", Opcoes.ajuste == 0.0)
	Opcoes.tela_cheia = false
	await _digitar(KEY_ENTER, true)
	_confere("Alt+Enter muda a tela cheia sem escolher o item do menu", m.visible and Opcoes.tela_cheia)
	Opcoes.tela_cheia = false
	m.abrir_opcoes()
	await _ate(m.lista.pronta)
	await _digitar(KEY_G)
	_confere("a lista mostra o que o atalho mudou", m.lista.itens.filter(func(x: Dictionary) -> bool: return x.id == "golpes")[0].valor == 1)
	await _digitar(KEY_G)
	await _digitar(KEY_M)
	_confere("M desliga o som", AudioServer.is_bus_mute(0))
	m.lista._valer(1, Opcoes.musica - 1)
	_confere("mexer no volume liga o som de novo", not AudioServer.is_bus_mute(0))
	m.lista._valer(1, Opcoes.musica + 1)
	j._nova_run()
	await _espere(1.0)
	j._pausar()
	await _digitar(KEY_M)
	_confere("M também vale na pausa", AudioServer.is_bus_mute(0))
	await _digitar(KEY_M)
	j.pausa._contar()
	j._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _espere(4.0)
	_confere("perder a janela na contagem mantém a pausa", paused and j.pausa.visible)
	j.pausa._contar()
	await _ate(func() -> bool: return not paused, 5.0)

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

## A primeira gota congela a run e ganha um cartão; na segunda vez, nada para.
func _cartao() -> void:
	j.prog.zerar()
	j.prog.frases = []
	j.prog.quadro = 1
	j._por_quadro()
	j.licoes.sem_cartoes = false
	j._nova_run()
	j.manchas.lista.clear()
	j.manchas.criar("gota", Vector2(1500, 800)).nasce = 0.0
	await _espere(0.3)
	_confere("nenhum cartão antes de a run terminar de abrir", not paused)
	j.licoes._folga = 0.0
	j.manchas.lista.clear()
	j.manchas._fila.clear()
	j.manchas.criar("gota", Vector2(1500, 800)).nasce = 0.0
	var farpa: Mancha = j.manchas.criar("farpa", Vector2(300, 300))
	farpa.nasce = 0.5
	await process_frame
	await process_frame
	var s: float = j.solvente
	var c: Cartao = j.pausa.cartao
	_confere("a gota nova congela a run e mostra o cartão", paused and c.visible and c._titulo == tr("NOVA_GOTA"))
	_confere("o cartão não cobre a gota", not c.caixa().intersects(c._foco))
	await _digitar_na_pausa()
	_confere("um clique logo de cara não vale", c.visible and c._titulo == tr("NOVA_GOTA"))
	await _espere(0.6)
	await _digitar_na_pausa()
	_confere("a farpa que brotava vem em seguida, sem soltar a run", paused and c.visible and c._titulo == tr("NOVA_FARPA"))
	await _espere(0.6)
	await _digitar_na_pausa()
	_confere("depois do último cartão a run volta, na contagem", not c.visible and await _ate(func() -> bool: return not paused, 5.0))
	_confere("ler não gasta solvente", s - j.solvente < 0.2)
	j.manchas.criar("gota", Vector2(1500, 800)).nasce = 0.0
	await _espere(0.5)
	_confere("a segunda gota não para nada", not paused)
	j.licoes.sem_cartoes = true
	j._pausar()
	OS.delay_msec(3200)                    # tempo de verdade: mais que o SONO
	j.pausa._contar()
	await _ate(func() -> bool: return not paused, 5.0)
	await _espere(0.2)
	_confere("uma pausa longa não faz a run voltar pausada", not paused)
	j.licoes.soltar()
	j._secou()
	await _espere(3.0)
	j._nova_run()
	await _espere(0.5)
	j._pausar()
	OS.delay_msec(3200)
	j.pausa._escolheu("encerrar")
	await _espere(0.3)
	_confere("encerrar depois de uma pausa longa não volta à pausa", not paused and not j.pausa.visible)
	await _ate(func() -> bool: return j.atelie.tela == Atelie.LOJA, 5.0)

func _digitar_na_pausa() -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	j.pausa._unhandled_input(ev)
	await process_frame

## Fechar o jogo no meio da run: o arquivo fica como se ela tivesse acabado, e a run de verdade não muda.
func _guardar() -> void:
	j.prog.zerar()
	j.prog.grava = true
	j._por_quadro()
	j._nova_run()
	j.ganho = 1.0
	j.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	_confere("a primeira run não é gravada antes de pagar a Força", not FileAccess.file_exists(Progresso.ARQUIVO))
	j.prog.zerar()
	j.prog.ir_para(5, j.prog.atalhos["5"])
	j._por_quadro()
	var tinha: float = j.prog.pixels
	j._nova_run()
	_confere("sem limpar nada, a run não tem mínimo", j._minimo() == 0.0)
	j.parede.varrer(Vector2(48, 27), 12.0)
	var minimo: float = j._minimo()
	j.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	var so_limpou := Progresso.new()
	_confere("quem só limpou recebe o mínimo", minimo > 0.0 and so_limpou.carregar() and so_limpou.pixels == tinha + minimo)
	j.ganho = minimo * 3.0
	j.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	so_limpou = Progresso.new()
	_confere("quem ganhou mais que o mínimo não recebe nada além", so_limpou.carregar() and so_limpou.pixels < tinha + minimo * 3.5)
	j.ganho = 500.0
	j.ganho_anil = 2
	j.manchas.soltar_no(Vector2(960, 540), 100.0, "no", 0.4)
	j.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	var p := Progresso.new()
	_confere("fechar no meio grava a run", p.carregar() and p.ficha().runs == 1 and p.pixels >= tinha + 500.0 and p.anil == j.prog.anil + 2)
	_confere("a limpeza vai junto, e a crosta fica com a vida cheia", p.ficha().limpo > 0.0 and p.ficha().camadas == j.parede.camadas() and p.ficha().no_vida == 1.0)
	_confere("gravar não encerra a run", j.fase == j.RUN and j.prog.ficha().runs == 0 and j.prog.pixels == tinha and j.ganho == 500.0 and is_equal_approx(j.prog.ficha().no_vida, 1.0))
	j.prog.ficha().no = true
	j.fase = j.NO
	j._guardar_run()
	p = Progresso.new()
	_confere("fechar durante a vitória deixa a crosta a um golpe do fim", p.carregar() and p.quadro == j.prog.quadro and p.ficha().no and p.ficha().no_vida < 0.01)
	j.fase = j.RUN
	j.prog.ficha().no = false
	var s: float = j.solvente
	j._process(3600.0)
	_confere("o computador dormiu: a run volta pausada e com o solvente", paused and j.pausa.visible and j.solvente == s)
	j.prog.grava = false
	for c: String in [Progresso.ARQUIVO] + Progresso.COPIAS:
		if FileAccess.file_exists(c):
			DirAccess.remove_absolute(c)
	j.pausa._escolheu("encerrar")
	await _ate(func() -> bool: return j.atelie.tela == Atelie.LOJA, 5.0)

## Do Baile em diante, o pincel parado limpa e rende menos; antes dele, e com a crosta acordada, tanto faz.
func _mao() -> void:
	j.prog.zerar()
	j.prog.quadro = 5
	j._por_quadro()
	j._nova_run()
	for k in 600:
		j._aquecer(1.0 / 60.0)
	_confere("antes do Baile, parar não custa nada", j._vale_a_mao() == 1.0)
	j.prog.quadro = 12
	j._por_quadro()
	j._nova_run()
	_confere("a run começa com a mão quente", j._vale_a_mao() > 1.0)
	for k in 600:
		j._aquecer(1.0 / 60.0)
	var parado: float = j._vale_a_mao()
	_confere("do Baile em diante, parado rende menos da metade", parado < 0.5)
	for k in 180:
		j._pos.x = 400.0 + k * 5.0
		j._aquecer(1.0 / 60.0)
	_confere("mexer traz tudo de volta", j._vale_a_mao() > 1.0)
	j.manchas.soltar_no(Vector2(960, 540), 100.0, "no", 1.0)
	for k in 600:
		j._aquecer(1.0 / 60.0)
	_confere("com a crosta acordada, parar não custa", j._vale_a_mao() > 1.0)
	j.pausa._escolheu("encerrar")
	await _ate(func() -> bool: return j.atelie.tela == Atelie.LOJA, 5.0)

## O último bilhete chega com a parte, e não no meio dela: uma parte vencida em uma run só o perderia.
func _bilhete() -> void:
	j.prog.quadro = j.prog.quadros.size() - 1
	j.prog.ficha().metade = false
	j._por_quadro()
	j._t_fase = 3.0
	j._deslizar()
	_confere("o último bilhete já está na bancada da última parte", j.atelie.tela == Atelie.LOJA and j.atelie.carta == j.prog.atual().carta_metade and j.atelie.carta != "" and j.prog.ficha().metade)

## Vence a tela atual sem lutar.
func _vencer() -> void:
	j._nova_run()
	await _espere(0.5)
	j._venceu_no(Vector2(960, 540))
	await _ate(func() -> bool: return j.atelie.tela in [Atelie.VITORIA, Atelie.FINAL], 15.0)

func _carta() -> void:
	j.prog.zerar()
	j.prog.quadro = 1
	j._por_quadro()
	await _vencer()
	var c: CartaQuadro = j.atelie.carta_quadro
	_confere("a carta do quadro chega", c.visible)
	_confere("a limpeza final deixa as pistas para procurar depois", j.prog.fichas[1].pistas.is_empty())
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

func _manda(ev: InputEvent) -> void:
	j._unhandled_input(ev)
	await process_frame

func _alavanca(eixo: JoyAxis, v: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.axis = eixo
	ev.axis_value = v
	await _manda(ev)

func _botao_controle(b: JoyButton) -> void:
	for apertado: bool in [true, false]:
		var ev := InputEventJoypadButton.new()
		ev.button_index = b
		ev.pressed = apertado
		await _manda(ev)

## A árvore e os menus jogados só no controle.
func _bancada() -> void:
	j.prog.zerar()
	j.prog.ir_para(5, j.prog.atalhos["5"])
	j._por_quadro()
	j._menu()
	var m: Menu = j.atelie.menu_inicial
	await _ate(m.lista.pronta)
	for v: float in [0.3, 0.7, 0.8, 0.9, 1.0]:
		await _alavanca(JOY_AXIS_LEFT_Y, v)
	for par: Array in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B], ["ui_up", JOY_BUTTON_DPAD_UP], ["ui_right", JOY_BUTTON_DPAD_RIGHT]]:
		var bt := InputEventJoypadButton.new()
		bt.button_index = par[1]
		bt.device = 1
		_confere("o controle aciona " + par[0], InputMap.event_is_action(bt, par[0]))
	_confere("um empurrão na alavanca anda um item só", m.lista.foco == 1)
	await _espere(0.6)
	_confere("segurar a alavanca repete", m.lista.foco != 1)
	await _alavanca(JOY_AXIS_LEFT_Y, 0.0)
	j._abrir_loja("")
	await _espere(1.0)
	var b: Bancada = j.atelie.bancada
	var todos := {}
	var vistos := { "forca": true }
	var fila := ["forca"]
	for u in j.prog.upgrades:
		if j.prog.estado(u) != "":
			todos[u.id] = true
	while not fila.is_empty():
		var de: String = fila.pop_front()
		for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			b.sel = de
			b.andar(d)
			if not vistos.has(b.sel):
				vistos[b.sel] = true
				fila.append(b.sel)
	_confere("as setas chegam a todos os %d potes visíveis" % todos.size(), vistos.size() == todos.size())
	j.prog.pixels = 1e9
	b.sel = "forca"
	for u in j.prog.upgrades:
		if j.prog.pode(u) and u.moeda == "pixels":
			b.sel = u.id
	var antes: int = j.prog.niveis[b.sel]
	await _espere(0.5)
	await _botao_controle(JOY_BUTTON_A)
	_confere("A compra o pote da ficha", j.prog.niveis[b.sel] == antes + 1 and j.atelie.tela == Atelie.LOJA)
	await _botao_controle(JOY_BUTTON_DPAD_LEFT)
	await _espere(1.0)
	await _botao_controle(JOY_BUTTON_START)
	_confere("Start na bancada abre as opções", m.visible and m._pagina == "opcoes" and m.lista.itens.any(func(x: Dictionary) -> bool: return x.id == "vibracao"))
	await _espere(1.0)
	await _botao_controle(JOY_BUTTON_B)
	_confere("B volta das opções", m._pagina == "inicio")
	await _ate(m.lista.pronta)
	await _botao_controle(JOY_BUTTON_A)
	_confere("A continua o jogo", j.atelie.tela == Atelie.LOJA)
	await _espere(1.0)
	await _botao_controle(JOY_BUTTON_Y)
	_confere("Y começa a run", j.fase == j.RUN)
	await _botao_controle(JOY_BUTTON_B)
	_confere("B não faz nada na run", not paused)
	await _espere(1.0)
	var onde := Vector2(300, 300)
	j._pos = onde
	await _botao_controle(JOY_BUTTON_START)
	_confere("Start pausa a run", paused)
	j.pausa._contar()
	await _ate(func() -> bool: return not paused, 5.0)
	_confere("no controle, o pincel volta de onde parou", j._pos.distance_to(onde) < 1.0)
	Direcional.no_controle = false

## Procura as pistas nos quadros prontos até o desenho de Clara aparecer.
func _parede() -> void:
	j.prog.zerar()
	j.prog.ir_para(6, j.prog.atalhos["6"])
	j._por_quadro()
	j._menu()
	var m: Menu = j.atelie.menu_inicial
	await _ate(m.lista.pronta)
	m._escolheu("parede")
	var p: ParedeCasa = j.atelie.parede_casa
	_confere("o menu leva à parede", p.visible)
	await _espere(1.5)
	p.clicar(p._lugar(8).get_center())
	_confere("quadro que ainda não chegou não abre", p.aberto < 0)
	p.clicar(p._lugar(2).get_center())
	_confere("quadro pronto abre", p.aberto == 3)
	await _espere(1.0)
	var a := p._area(j.prog.quadros[2].pistas[1].area)
	p.procurar(a.get_center(), 0.2)
	_confere("passar depressa não acha", p.achadas() == 0)
	p.procurar(a.get_center(), 0.2)
	_confere("parar o cursor acha a pista", 1 in j.prog.fichas[2].pistas and p.pistas_de(3) == 1)
	await _espere(1.0)
	await _tecla("ui_right")
	_confere("a seta passa para a outra tela", p._tela == 1)
	await _espere(1.0)
	await _tecla("ui_cancel")
	_confere("Esc volta à parede", p.aberto < 0 and p.visible and not p.completa())
	await _espere(1.0)
	for f in j.prog.fichas:          # as que faltam, de uma vez, até as 30
		while f.pistas.size() < 3 and p.achadas() < ParedeCasa.TOTAL:
			f.pistas.append(f.pistas.size() + 3)
	_confere("com as 30, o desenho aparece", p.completa())
	await _espere(1.5)
	p.clicar(ParedeCasa.DESENHO.get_center())
	_confere("e abre de perto", p.aberto == 11)
	await _espere(1.5)
	await _tecla("ui_cancel")
	await _tecla("ui_cancel")
	_confere("a parede volta ao menu", m.visible)

## O caderno só guarda o que já chegou, compara as partes prontas e devolve a bancada como estava.
func _caderno() -> void:
	j.prog.zerar()
	j._por_quadro()
	j._abrir_loja("")
	await _espere(0.5)
	var c: Caderno = j.atelie.caderno
	await _clique(j.atelie.botao_caderno().get_center())
	_confere("a bancada abre o caderno", c.visible and j.atelie.tela == Atelie.CADERNO and not j.atelie.bancada.visible)
	_confere("no começo só há a primeira carta", c.paginas == [0] and c.textos(0).size() == 1)
	await _tecla("ui_cancel")
	_confere("Esc volta à bancada", j.atelie.tela == Atelie.LOJA and j.atelie.bancada.visible and not c.visible)
	j.prog.ficha().metade = true
	j.atelie._abrir_por_cima(c)
	_confere("o bilhete entra antes da carta, sem comparação", c.paginas == [0, 1] and c.textos(1).size() == 1 and not c.comparando())
	c.seguir.emit()
	j.prog.ir_para(3, j.prog.atalho)
	j.prog.quadro += 1                   # a primeira parte de A Praia pronta, a segunda em curso
	j._por_quadro()
	j._abrir_loja("")
	await _espere(0.5)
	j.atelie.bancada.sel = "largura"
	await _botao_controle(JOY_BUTTON_X)
	Direcional.no_controle = false
	_confere("X no controle abre no quadro mais novo", c.visible and c.paginas == [0, 1, 2, 3] and c.pagina == 3)
	_confere("a parte pronta se compara e a carta que falta não aparece", c.comparando() and c._telas.size() == 1 and c.textos(3).is_empty())
	await _espere(1.0)
	j.atelie.apontar(Caderno.LUGAR.position + Vector2(Caderno.LUGAR.size.x * 0.8, 200), false)
	await _espere(1.0)
	_confere("o cursor leva a divisão", absf(c.corte - 0.8) < 0.01)
	await _tecla("ui_accept")
	await _espere(1.0)
	_confere("a tecla mostra o quadro sem o azul", c.corte < 0.01)
	await _tecla("ui_left")
	_confere("a seta vira a página, com bilhete e carta", c.pagina == 2 and c.textos(2).size() == 2)
	await _espere(1.0)
	await _clique(c._aba(1).get_center())
	_confere("a aba leva à página", c.pagina == 1)
	await _clique(c._bt_voltar().get_center())
	_confere("a bancada volta com o mesmo pote", j.atelie.tela == Atelie.LOJA and j.atelie.bancada.sel == "largura")
	j.prog.quadro = j.prog.quadros.size() - 1
	var tudo := str(range(11).map(c.textos))
	_confere("antes do último nó, a carta final não está no caderno", not tudo.contains(Idioma.parte("final", (load("res://dados/final.json") as JSON).data.carta)[0]))

## Voltar a um quadro pronto cobre a tinta só durante a rodada: rende pigmento e não mexe na história nem no que está guardado.
func _escolha() -> void:
	j.prog.zerar()
	j._por_quadro()
	j._abrir_loja("")
	await _espere(0.5)
	await _clique(j.atelie.botao_escolher().get_center())
	_confere("no primeiro quadro não há o que escolher", j.atelie.tela == Atelie.LOJA)
	j.prog.ir_para(3, j.prog.atalho)
	j.prog.quadro += 1                   # O Casamento, O Berço e a primeira parte de A Praia prontos
	for i in 3:
		j.prog.fichas[i].camadas.fill(2)
		j.prog.fichas[i].limpo = 1.0
		j.prog.fichas[i].no = true
	j.prog.ficha().limpo = 0.3
	j._por_quadro()
	j._abrir_loja("")
	await _espere(0.5)
	var e: Escolha = j.atelie.escolha
	await _clique(j.atelie.botao_escolher().get_center())
	_confere("o retrato na bancada abre a escolha, no quadro em curso", e.visible and j.atelie.tela == Atelie.ESCOLHA and e.foco == 3)
	await _tecla("ui_cancel")
	_confere("Esc volta à bancada sem trocar", j.atelie.tela == Atelie.LOJA and j.atelie.bancada.visible and not j.prog.revendo())
	j.atelie._abrir_por_cima(e)
	await _clique(e.lugar(5).get_center())
	_confere("quadro que ainda não chegou não se escolhe", e.visible)
	await _tecla("ui_left")
	_confere("a seta anda pelas partes", e.foco == 2)
	await _clique(e.lugar(1).get_center())
	_confere("O Berço volta a ser o quadro da bancada", j.atelie.tela == Atelie.LOJA and j.prog.atual().id == "berco" and j.prog.quadro == 3 and j.prog.quadro_num() == 3)
	await _espere(0.5)
	var antes := [j.prog.pixels, j.prog.fichas[1].runs, j.prog.tinta]
	j._seguir()
	_confere("a rodada começa com tudo coberto", j.fase == j.RUN and j.parede.progresso() == 0.0 and j.manchas.chefe == null and j.manchas.dureza == j.prog.quadros[1].dureza)
	j.parede.respingar(Vector2(20, 20), 400, j.mare)
	j.ganho = 500.0
	j.prog.grava = true
	j._guardar_run()
	var p := Progresso.new()
	_confere("fechar no meio guarda o pigmento e deixa o quadro pronto", p.carregar() and p.quadro == 3 and p.pixels >= antes[0] + 500.0 and p.fichas[1].limpo == 1.0 and p.fichas[1].runs == antes[1] + 1 and j.prog.fichas[1].runs == antes[1])
	j.prog.grava = false
	j._secou()
	await _ate(func() -> bool: return j.atelie.tela == Atelie.LOJA, 5.0)
	var f: Dictionary = j.prog.fichas[1]
	_confere("na volta, o pigmento ficou e o quadro continua pronto", j.prog.pixels >= antes[0] + 500.0 and f.runs == antes[1] + 1 and f.limpo == 1.0 and f.camadas.count(2) == Parede.TOTAL and j.parede.camadas().count(2) == Parede.TOTAL)
	_confere("e a escolha vale para a rodada seguinte", j.prog.revendo() and j.prog.atual().id == "berco")
	j._seguir()
	j._venceu_no(j._pos)
	await _ate(func() -> bool: return j.atelie.tela != Atelie.NADA, 20.0)
	_confere("limpar tudo de novo volta à bancada, sem carta nem tinta", j.atelie.tela == Atelie.LOJA and j.prog.quadro == 3 and j.prog.tinta == antes[2] and f.limpo == 1.0)
	j.atelie._abrir_por_cima(e)
	await _clique(e.aba(2, 1).get_center())
	_confere("a aba da parte em curso retoma a história", not j.prog.revendo() and j.prog.atual().id == "praia2" and is_equal_approx(j.prog.ficha().limpo, 0.3))
	j._escolher_quadro(0)
	j._menu()
	_confere("o menu também retoma a história", not j.prog.revendo() and j.prog.atual().id == "praia2")

## O último nó cai e o final abre sozinho, sem placa nem carta de quadro antes; depois, o menu guarda o final.
func _fim() -> void:
	j.prog.quadro = j.prog.quadros.size() - 1
	j._por_quadro()
	var f: Final = j.atelie.final
	f.automatico = true
	await _vencer()
	_confere("depois do último nó vem o final", f.visible and not j.atelie.carta_quadro.visible)
	await _passar_final()
	await _espere(1.0)
	j.atelie.creditos.seguir.emit()
	var m: Menu = j.atelie.menu_inicial
	_confere("os créditos voltam ao menu", m.visible)
	_confere("terminado o jogo, o menu troca Continuar por Rever o final", m.lista.itens[0].id == "final" and m.lista.itens.any(func(x: Dictionary) -> bool: return x.id == "parede"))
	m._escolheu("escolher")
	_confere("terminada a história, o menu deixa escolher um quadro", j.atelie.escolha.visible)
	await _clique(j.atelie.escolha.lugar(9).get_center())
	await _espere(0.5)
	_confere("e a bancada dele abre", j.atelie.tela == Atelie.LOJA and j.prog.revendo() and not j.atelie._papel.visible)
	j._menu()
	await _ate(m.lista.pronta)
	m._escolheu("caderno")
	var c: Caderno = j.atelie.caderno
	_confere("e o caderno se abre dali, com a carta final na última página", c.visible and c.paginas.size() == 11 and c.pagina == 0 and c.textos(10).size() == 2)
	c._virar(10)
	await _tecla("ui_down")
	_confere("a seta para baixo passa à outra parte", c._parte == 1)
	await _tecla("ui_cancel")
	_confere("e volta ao menu", m.visible and not c.visible)
	await _espere(1.5)

func _final() -> void:
	j.atelie.menu_inicial._escolheu("final")
	_confere("e o final abre de novo pelo menu", j.atelie.final.visible)
	await _passar_final()

func _passar_final() -> void:
	var f: Final = j.atelie.final
	var vistas := {}
	var chegou := await _ate(func() -> bool:
		vistas[f.parte] = true
		return j.atelie.creditos.visible, 60.0)
	_confere("o final chega aos créditos", chegou)
	_confere("o final passa pelo quadro, pela carta e pelo nome do jogo", vistas.size() == 3)
