extends SceneTree
## Testa o diário da versão de teste: joga sozinho até a segunda rodada e lê o que ficou escrito.
## Uso: godot --headless --fixed-fps 30 --path . -s res://testes/teste_diario.gd (não grava progresso)
const ARQUIVO := "user://diario-conferencia.txt"
var _falhas := 0
var j: Node2D

func _confere(nome: String, ok: bool) -> void:
	print(("OK     " if ok else "FALHOU ") + nome)
	_falhas += 0 if ok else 1

func _init() -> void:
	DirAccess.remove_absolute(ARQUIVO)
	j = (load("res://principal.tscn") as PackedScene).instantiate()
	j.simula = true
	j._demo = true
	root.add_child(j)
	await process_frame
	j.prog.grava = false
	Opcoes.grava = false
	j.prog.zerar()
	j._por_quadro()
	_confere("fora da versão de teste não há diário", not Diario.ligado() and j.find_children("*", "Diario", true, false).is_empty())
	var d := Diario.new()
	d.jogo = j
	d.caminho = ARQUIVO
	j.add_child(d)
	j._nova_run()
	var parou := false
	for i in 30 * 600:
		if j.atelie.tela == Atelie.LOJA and not parou:
			parou = true
			await process_frame
			d._t += 7.0                # sete segundos olhando os potes
		if j.prog.ficha().runs >= 1 and j.fase == j.RUN:
			break
		await process_frame
	_confere("a primeira rodada acaba e a segunda começa", j.prog.ficha().runs >= 1 and j.fase == j.RUN)
	await process_frame
	Opcoes.suave = not Opcoes.suave
	await process_frame
	Opcoes.suave = not Opcoes.suave
	j.prog.quadro = 1                  # como se a crosta tivesse caído
	await process_frame
	j.remove_child(d)
	d.free()
	var texto := FileAccess.get_file_as_string(ARQUIVO)
	print(texto)
	for trecho: String in ["Computador: ", "Rodada 1 de O Casamento, parte 1 de 1: ", " fps (1% mais lento: ", "Comprou: Força", "PRIMEIRA COMPRA: ", "Bancada: 7 s", "Modo suave ligado", "TERMINOU O Casamento, parte 1 de 1: 1 rodadas", "Fechou no meio de uma rodada", "Tempo com o jogo aberto: "]:
		_confere("anota \"%s\"" % trecho, texto.contains(trecho))
	DirAccess.remove_absolute(ARQUIVO)
	quit(1 if _falhas > 0 else 0)
