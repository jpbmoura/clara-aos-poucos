extends SceneTree
## Testa o código da fase de testes: quanto ele dá em cada ponto do jogo e que ele não existe na demo.
## Uso: godot --headless --fixed-fps 30 --path . -s res://testes/teste_codigo.gd (não grava progresso)
var _falhas := 0

func _confere(nome: String, ok: bool) -> void:
	print(("OK     " if ok else "FALHOU ") + nome)
	_falhas += 0 if ok else 1

func _init() -> void:
	var j: Node2D = (load("res://principal.tscn") as PackedScene).instantiate()
	j.simula = true
	root.add_child(j)
	await process_frame
	j.prog.grava = false
	Opcoes.grava = false
	var c: Codigo = j.find_children("*", "Codigo", true, false)[0]
	var ditos: Array[String] = []
	c.usou.connect(func(s: String) -> void: ditos.append(s))
	for quadro: int in [0, 2, 11, 24]:
		j.prog.zerar()
		j.prog.quadro = quadro
		if quadro == 24:                  # perto do fim, com quase tudo comprado
			for x: Dictionary in j.prog.upgrades:
				j.prog.niveis[x.id] = maxi(1, int(x.max) - 1)
		_confere("tela %d: palavra errada não dá nada" % quadro, not c.tentar("azul") and j.prog.pixels == 0.0 and j.prog.anil == 0 and j.prog.tinta == 0)
		_confere("tela %d: o código dá as três moedas" % quadro, c.tentar(" Tinta ") and j.prog.pixels > 0.0 and j.prog.anil > 0 and (j.prog.tinta > 0 or quadro == 24))
		_confere("tela %d: nenhuma ferramenta abre antes da hora" % quadro, j.prog.upgrades.all(func(x: Dictionary) -> bool: return x.moeda != "tinta" or j.prog.niveis[x.id] > 0 or not j.prog.visivel(x) or int(x.faixa) <= j.prog.quadro_num()))
		var total: float = j.prog.total
		j.prog.quadro = 24                # os quadros passam, sem ganhar mais nada
		var comprou := true
		while comprou:
			comprou = false
			for x: Dictionary in j.prog.upgrades:
				comprou = j.prog.comprar(x) or comprou
		_confere("tela %d: um uso só compra a árvore inteira" % quadro, j.prog.upgrades.all(j.prog.no_teto))
		_confere("tela %d: o total acompanha" % quadro, total >= j.prog.pixels and total > 0.0)
	_confere("o diário é avisado a cada uso", ditos.size() == 4 and ditos[0].begins_with("CÓDIGO usado: "))
	print("\n".join(ditos))
	_confere("no editor existe, sem o botão", Codigo.ligado() and not c._botao.visible)
	Demo.ativa = true
	_confere("na demo não existe", not Codigo.ligado())
	quit(1 if _falhas > 0 else 0)
