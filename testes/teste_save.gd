extends SceneTree
## Testa o arquivo salvo. Uso: godot --headless --path . -s res://testes/teste_save.gd
## Apaga os arquivos salvos deste computador no começo e no fim: rode com XDG_DATA_HOME apontando para uma pasta vazia (ferramentas/conferir.sh faz isso).
var _falhas := 0

func _confere(nome: String, ok: bool) -> void:
	print(("OK     " if ok else "FALHOU ") + nome)
	_falhas += 0 if ok else 1

func _novo(pixels: float) -> Progresso:
	var p := Progresso.new()
	p.quadro = 1
	p.pixels = pixels
	p.niveis.forca = 3
	p.fichas[1].runs = 3
	p.fichas[1].camadas[10] = 2
	p.fichas[1].pistas = [1]
	return p

func _escreve(caminho: String, texto: String) -> void:
	var f := FileAccess.open(caminho, FileAccess.WRITE)
	f.store_string(texto)
	f.close()

func _limpa() -> void:
	for c: String in [Progresso.ARQUIVO, Progresso.REJEITADO] + Progresso.COPIAS:
		if FileAccess.file_exists(c):
			DirAccess.remove_absolute(c)

func _igual(p: Progresso, pixels: float) -> bool:
	return p.quadro == 1 and p.pixels == pixels and p.niveis.forca == 3 and p.ficha().runs == 3 and p.ficha().camadas[10] == 2 and p.ficha().pistas == [1]

## Progresso com outra lista de telas, como numa versão futura do jogo.
func _com_telas(ids: Array) -> Progresso:
	var p := Progresso.new()
	var todas := p.quadros
	p.quadros = []
	for id in ids:
		var q: Dictionary = todas[0].duplicate()
		q.id = id
		p.quadros.append(q)
	p.zerar()
	return p

## Quem já jogava com o modo suave recebe os três ajustes dele; o que o jogador escolheu depois volta como estava.
func _opcoes() -> void:
	_escreve(Opcoes.ARQUIVO, "[tela]\nsuave=true\n[som]\nmusica=6\n")
	Opcoes.carregar()
	_confere("opções antigas com modo suave ganham os ajustes", Opcoes.musica == 6 and [Opcoes.tremor, Opcoes.claroes, Opcoes.particulas] == [0, 5, 5])
	Opcoes.tremor = 3
	Opcoes.contraste = true
	Opcoes.texto_grande = true
	Opcoes.solvente = 2
	Opcoes.salvar()
	Opcoes.mudar_suave(false)
	Opcoes.contraste = false
	Opcoes.texto_grande = false
	Opcoes.solvente = 0
	Opcoes.carregar()
	_confere("as opções de conforto são guardadas", [Opcoes.suave, Opcoes.tremor, Opcoes.claroes, Opcoes.contraste, Opcoes.texto_grande, Opcoes.solvente] == [true, 3, 5, true, true, 2])
	_todas_as_opcoes()
	DirAccess.remove_absolute(Opcoes.ARQUIVO)

## Cada opção, com um valor diferente do de fábrica, volta igual depois de fechar o jogo.
func _todas_as_opcoes() -> void:
	var mudadas := { idioma = "es", musica = 3, efeitos = 0, ajuste = -0.05, tela_cheia = false, fps = true, suave = false, tremor = 2, claroes = 4, particulas = 6, contraste = true,
		texto_grande = true, solvente = 1, texto_na_hora = true, golpes = 2, apresentadas = true, velocidade = 9, vibracao = false }
	var classe: GDScript = load("res://scripts/telas/opcoes.gd")
	for nome: String in mudadas:
		classe.set(nome, mudadas[nome])
	Opcoes.salvar()
	var outras := { idioma = "", musica = 8, efeitos = 8, ajuste = 0.0, tela_cheia = true, fps = false, suave = true, tremor = 10, claroes = 10, particulas = 10, contraste = false,
		texto_grande = false, solvente = 0, texto_na_hora = false, golpes = 1, apresentadas = false, velocidade = 5, vibracao = true }
	for nome: String in outras:
		classe.set(nome, outras[nome])
	Opcoes.carregar()
	for nome: String in mudadas:
		_confere("a opção %s é guardada" % nome, classe.get(nome) == mudadas[nome])

func _init() -> void:
	_confere("na primeira vez, o jogo abre em tela cheia", Opcoes.tela_cheia)
	_limpa()
	_confere("sem arquivo, começa do zero", not Progresso.new().carregar())
	_novo(1234.0).salvar()
	var q := Progresso.new()
	_confere("ida e volta", q.carregar() and _igual(q, 1234.0))

	var g := _novo(5.0)
	g.fichas[1].camadas[11] = 3
	g.fichas[1].no_vida = 0.0
	g.salvar()
	q = Progresso.new()
	_confere("demão de cal e o nó que já caiu são guardados", q.carregar() and q.ficha().camadas[11] == 3 and q.ficha().no_vida < 0.01)
	g.fichas[1].no_vida = 0.4
	g.salvar()
	q = Progresso.new()
	_confere("nó ferido de um save antigo volta com a vida cheia", q.carregar() and q.ficha().no_vida == 1.0)
	_novo(1234.0).salvar()

	var r := _com_telas(["casamento", "berco", "praia1", "praia2", "batizado1"])
	_confere("tela nova no fim mantém o progresso", r.carregar() and _igual(r, 1234.0))
	r = _com_telas(["casamento", "novidade", "berco", "praia1"])
	_confere("tela nova no meio não troca o progresso de lugar", r.carregar() and r.quadro == 1 and r.fichas[2].runs == 3 and r.fichas[1].runs == 0)
	var fim := _com_telas(["casamento", "berco"])
	fim.quadro = 2
	fim.salvar()
	r = _com_telas(["casamento", "berco", "praia1"])
	_confere("quem terminou a demo continua na tela seguinte", r.carregar() and r.quadro == 2 and not r.acabou())

	_limpa()
	_novo(1.0).salvar()
	_novo(2.0).salvar()
	_escreve(Progresso.ARQUIVO, "{ quebrado")
	q = Progresso.new()
	_confere("arquivo corrompido volta para a cópia anterior", q.carregar() and _igual(q, 1.0))
	_confere("o arquivo corrompido fica guardado", FileAccess.file_exists(Progresso.REJEITADO))
	_limpa()
	_novo(1.0).salvar()
	_novo(2.0).salvar()
	_novo(3.0).salvar()
	_escreve(Progresso.ARQUIVO, "")
	_escreve(Progresso.COPIAS[0], "[1, 2")
	q = Progresso.new()
	_confere("duas perdas seguidas voltam para a segunda cópia", q.carregar() and _igual(q, 1.0))
	DirAccess.remove_absolute(Progresso.COPIAS[0])
	_confere("queda de luz entre as trocas: só resta a cópia", Progresso.new().carregar())
	_limpa()
	_escreve(Progresso.ARQUIVO, '{"versao":2,"prontas":[],"telas":{},"niveis":{},"pixels":"muitos"}')
	_confere("campo com tipo errado não trava", not Progresso.new().carregar())

	_limpa()
	var a := _novo(77.0)
	var fichas := []
	for f in a.fichas:
		var c: Dictionary = f.duplicate()
		c.camadas = Marshalls.raw_to_base64((f.camadas as PackedByteArray).compress(FileAccess.COMPRESSION_DEFLATE))
		fichas.append(c)
	_escreve(Progresso.ARQUIVO, JSON.stringify({ "versao": 1, "quadro": 1, "pixels": 77.0, "anil": 2, "tinta": 1, "total": 80.0, "niveis": a.niveis, "fichas": fichas }))
	q = Progresso.new()
	_confere("arquivo do protótipo (versão 1) é convertido", q.carregar() and _igual(q, roundf(77.0 * Progresso.CRESCEU[1])) and q.anil == 2)
	_limpa()
	_novo(1000.0).salvar()
	var texto := FileAccess.get_file_as_string(Progresso.ARQUIVO).replace('"versao":3', '"versao":2')
	_escreve(Progresso.ARQUIVO, texto)
	q = Progresso.new()
	_confere("na versão 3 o pigmento guardado cresce como os preços", texto.contains('"versao":2') and q.carregar() and _igual(q, roundf(1000.0 * Progresso.CRESCEU[1])))
	q.salvar()
	var de_novo := Progresso.new()
	_confere("e só uma vez", de_novo.carregar() and _igual(de_novo, q.pixels))
	_confere("números abreviados", [0.0, 950.0, 9999.0, 12345.0, 999999.0, 1.2e9, 3.96e12].map(Progresso.numero) == ["0", "950", "9.999", "12.3K", "999.9K", "1.2B", "3.9T"])
	_opcoes()
	_limpa()
	quit(1 if _falhas > 0 else 0)
