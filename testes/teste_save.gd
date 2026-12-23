extends SceneTree
## Testa o save do protótipo: ida e volta, arquivo corrompido e tela acrescentada depois.
var _falhas := 0

func _confere(nome: String, ok: bool) -> void:
	print(("OK     " if ok else "FALHOU ") + nome)
	_falhas += 0 if ok else 1

func _novo(pixels: float) -> Progresso:
	var p := Progresso.new()
	p.pixels = pixels
	p.ficha().runs = 3
	p.ficha().camadas[10] = 2
	return p

func _init() -> void:
	_novo(1234.0).salvar()
	var q := Progresso.new()
	_confere("ida e volta", q.carregar() and q.pixels == 1234.0 and q.ficha().camadas[10] == 2)
	var r := Progresso.new()
	r.quadros = r.quadros.duplicate()
	r.quadros.append(r.quadros[0])
	r.zerar()
	_confere("tela nova no jogo mantém o progresso", r.carregar() and r.pixels == 1234.0)
	_novo(1.0).salvar()
	_novo(2.0).salvar()
	var f := FileAccess.open(Progresso.ARQUIVO, FileAccess.WRITE)
	f.store_string("{ quebrado")
	f.close()
	_confere("arquivo corrompido volta para a cópia anterior", Progresso.new().carregar())
	quit(1 if _falhas > 0 else 0)
