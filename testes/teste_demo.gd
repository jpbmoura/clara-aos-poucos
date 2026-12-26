extends SceneTree
## A demo do começo ao fim: para em A Praia, acende a Vela, guarda o progresso em arquivo próprio, e o jogo completo o traz.
## Uso: godot --headless --fixed-fps 30 --path . -s res://testes/teste_demo.gd
## Apaga os arquivos salvos: rode com XDG_DATA_HOME apontando para uma pasta vazia (ferramentas/conferir.sh faz isso).
var _falhas := 0
var j: Node2D

func _confere(nome: String, ok: bool) -> void:
	print(("OK     " if ok else "FALHOU ") + nome)
	_falhas += 0 if ok else 1

func _espere(segundos: float) -> void:
	for i in ceili(segundos * 30.0):
		await process_frame

func _ate(condicao: Callable, limite := 30.0) -> bool:
	for i in ceili(limite * 30.0):
		if condicao.call():
			return true
		await process_frame
	return false

func _limpa() -> void:
	for c: String in [Progresso.ARQUIVO, Progresso.REJEITADO] + Progresso.COPIAS:
		for caminho: String in [c, Demo.arquivo(c)]:
			if FileAccess.file_exists(caminho):
				DirAccess.remove_absolute(caminho)

func _abrir_jogo(demo: bool) -> void:
	if j:
		j.free()
	Demo.ativa = demo
	j = (load("res://principal.tscn") as PackedScene).instantiate()
	root.add_child(j)
	await process_frame
	Opcoes.grava = false
	Opcoes.apresentadas = true
	j.musica.simula = true

func _init() -> void:
	_limpa()
	await _abrir_jogo(true)
	_confere("a demo tem quatro telas, até A Praia", j.prog.quadros.size() == 4 and j.prog.quadros[-1].id == "praia2")
	var jogo := Progresso.new()
	jogo.quadro = 2
	jogo.pixels = 5.0
	Demo.ativa = false
	jogo.salvar()                      # um save do jogo completo, que a demo não pode tocar
	Demo.ativa = true
	var antes := FileAccess.get_file_as_string(Progresso.ARQUIVO)
	await _terminar()
	_confere("a demo não escreve no save do jogo completo", FileAccess.get_file_as_string(Progresso.ARQUIVO) == antes)
	_confere("o progresso da demo fica no arquivo dela", FileAccess.file_exists("user://demo.json"))
	await _de_volta()
	await _trazer()
	await _no_meio()
	_limpa()
	quit(1 if _falhas > 0 else 0)

## Derruba a crosta de A Praia e segue até a bancada.
func _terminar() -> void:
	j.prog.ir_para_praia()
	j.prog.quadro = 3
	j.prog.pixels = 0.0
	j.prog.tinta = 0
	j._por_quadro()
	j._nova_run()
	await _espere(0.5)
	j._venceu_no(Vector2(960, 540))
	_confere("depois da crosta vem a carta", await _ate(func() -> bool: return j.atelie.tela == Atelie.VITORIA) and j.prog.acabou() and not j.prog.terminou())
	await _espere(2.0)
	j.atelie.carta_quadro.adiantar()
	j.atelie.clicar(CartaQuadro.BOTAO.get_center())
	_confere("depois da carta, o quadro inteiro", j.atelie.fim.visible)
	await _espere(4.0)
	j.atelie.clicar(Fim.BOTAO.get_center())
	_na_bancada("depois do quadro, a bancada")
	_no_caderno()

## O caderno da demo para em A Praia e devolve a bancada com o convite.
func _no_caderno() -> void:
	j.atelie._abrir_por_cima(j.atelie.caderno)
	var c: Caderno = j.atelie.caderno
	_confere("o caderno da demo vai até A Praia, com a carta dela", c.visible and c.paginas == [0, 1, 2, 3] and c.pagina == 3 and c._telas.size() == 2 and c.textos(3).size() == 2)
	_confere("e a carta final não está nele", c.textos(10).is_empty())
	c.seguir.emit()
	_na_bancada("a bancada volta do caderno como estava")
	_confere("com o convite no lugar do bilhete", j.atelie._papel.visible)

func _na_bancada(nome: String) -> void:
	_confere(nome, j.atelie.tela == Atelie.LOJA)
	_confere("a Vela acende e é o pote da ficha", j.prog.estado(j.prog.u("vela")) == "pode" and j.atelie.bancada.sel == "vela")

## O botão da bancada volta ao menu enquanto não há página; dali, Continuar traz de novo à bancada.
func _de_volta() -> void:
	Demo.dados.pagina = ""
	await _espere(1.0)
	j.atelie.clicar(j.atelie.botao().get_center())
	_confere("sem página, o botão volta ao menu e nenhuma run começa", j.atelie.tela == Atelie.INICIO and j.fase != j.RUN)
	await _ate(j.atelie.menu_inicial.lista.pronta)
	_confere("a demo não pergunta por outro progresso", j.atelie.menu_inicial._pagina == "inicio")
	j.atelie.menu_inicial._escolheu("jogar")
	_na_bancada("Continuar volta à última bancada")
	j.prog.pixels = 321.0
	j.atelie.bancada.tentar("vela")
	_confere("a Vela pode ser comprada", j.prog.niveis.vela == 1)

func _trazer() -> void:
	await _abrir_jogo(false)
	_confere("quem já tem save do jogo completo não é perguntado", j.prog.parou_na_demo() == "" and j.prog.quadro == 2)
	DirAccess.remove_absolute(Progresso.ARQUIVO)
	await _abrir_jogo(false)
	var m: Menu = j.atelie.menu_inicial
	_confere("sem save próprio, o jogo completo pergunta por A Praia", m._pagina == "demo" and m._aviso.contains(j.prog.quadros[3].nome))
	m._escolheu("voltar")
	_confere("dá para recusar e começar do zero", m._pagina == "inicio" and j.prog.quadro == 0)
	m._abrir_pagina("demo")
	m._escolheu("trazer")
	_confere("as conquistas merecidas na demo vêm junto", "QUADRO_03" in j.prog.conquistas)
	_confere("o progresso vem inteiro", j.prog.quadro == 4 and j.prog.pixels == 321.0 and j.prog.niveis.vela == 1 and j.prog.fichas[3].runs > 0)
	_confere("e O Batizado chega", j.atelie.chegada.visible and j.prog.atual().id == "batizado1")
	_confere("a demo continua guardada", FileAccess.file_exists("user://demo.json"))
	await _abrir_jogo(false)
	_confere("na vez seguinte, o save já é do jogo completo", j.prog.quadro == 4 and j.prog.parou_na_demo() == "")
	j._zerar()
	_confere("apagar tudo não traz a pergunta de volta", j.prog.parou_na_demo() == "")

## Quem parou a demo no meio de um quadro continua nele.
func _no_meio() -> void:
	_limpa()
	Demo.ativa = true
	var p := Progresso.new()
	p.quadro = 1
	p.fichas[1].runs = 2
	p.fichas[1].camadas[10] = 2
	p.salvar()
	await _abrir_jogo(false)
	_confere("parado em O Berço, a pergunta diz O Berço", j.prog.parou_na_demo() == j.prog.quadros[1].nome)
	j.atelie.menu_inicial._escolheu("trazer")
	_confere("e a bancada dele abre, com o que já estava limpo", j.atelie.tela == Atelie.LOJA and j.prog.quadro == 1 and j.prog.ficha().camadas[10] == 2)
