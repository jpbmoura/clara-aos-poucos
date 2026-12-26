extends SceneTree
## Confere dados/idiomas/: nada falta em nenhuma língua, toda letra existe nas fontes e os textos cabem onde aparecem.
var _falhas := 0
var _fonte: Font
var prog: Progresso

func _falha(texto: String) -> void:
	print("FALHOU %s: %s" % [Idioma.atual, texto])
	_falhas += 1

func _larg(s: String, tam: int) -> float:
	return _fonte.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x

## Cabe em uma linha.
func _cabe(s: String, tam: int, larg: float, onde: String) -> void:
	if _larg(s, tam) > larg:
		_falha("%s passa da largura (%d de %d): %s" % [onde, _larg(s, tam), larg, s])

## Cabe em um bloco de n linhas.
func _cabe_em(s: String, tam: int, larg: float, n: int, onde: String) -> void:
	var alto := _fonte.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, larg, tam).y
	# a altura vem da própria frase: a da fonte inclui o chinês, mais alto, e deixaria passar uma linha a mais
	var linha := _fonte.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).y
	if alto > linha * (n + 0.5):
		_falha("%s passa de %d linhas: %s" % [onde, n, s])

func _init() -> void:
	prog = Progresso.new()
	for id in Idioma.TODOS:
		Idioma.usar(id)
		prog.traduzir()
		_fonte = load("res://fontes/Jersey15-Regular.ttf")
		if id != "pt_BR":
			_completo()
		_numeros()
		_letras()
		_potes()
		_quadros()
		_telas()
		_grande()
		print("%s conferido" % id)
	quit(1 if _falhas > 0 else 0)

## Os números abreviados: K, M, B e T, menos em chinês, que conta de dez mil em dez mil.
func _numeros() -> void:
	var v := [9999.0, 10000.0, 12345.0, 370000.0, 99950000.0, 123456789.0, 1.2e9, 3.96e12]
	var certo := ["10K", "12.3K", "370K", "99.9M", "123.4M", "1.2B", "3.9T"]
	if Idioma.atual == "zh":
		certo = ["1万", "1.23万", "37万", "9995万", "1.23亿", "12亿", "3.96万亿"]
	var saiu := v.slice(1).map(Idioma.curto)
	if saiu != certo or Idioma.curto(v[0]) != Idioma.inteiro(v[0]):
		_falha("%s: números abreviados errados: %s" % [Idioma.atual, saiu])

func _completo() -> void:
	var t := Idioma.textos
	var q: Dictionary = (load("res://dados/quadros.json") as JSON).data
	var a: Dictionary = (load("res://dados/arvore.json") as JSON).data
	if t.nomes.size() != 10 or t.tintas.size() != a.tintas.size():
		_falha("faltam nomes de quadros ou de tintas")
	for tela: Dictionary in q.quadros:
		var novo: Dictionary = t.quadros.get(tela.id, {})
		for campo: String in ["regra", "carta", "carta_metade"]:
			if (tela[campo] == "") != (novo.get(campo, "") == ""):
				_falha("%s de %s falta ou sobra" % [campo, tela.id])
		if novo.get("pistas", []).size() != tela.pistas.size():
			_falha("pistas de %s: o número não bate" % tela.id)
	for u: Dictionary in a.upgrades:
		if not t.upgrades.has(u.id):
			_falha("falta o pote " + u.id)
		elif (u.unidade == "") != (t.upgrades[u.id].unidade == ""):
			_falha("unidade de %s falta ou sobra" % u.id)
		if not t.ramos.has(u.ramo):
			_falha("falta o ramo " + u.ramo)
	for parte: String in ["final", "licencas"]:
		var original: Dictionary = (load("res://dados/%s.json" % parte) as JSON).data
		if t[parte].size() != (original.carta if parte == "final" else original.partes).size():
			_falha("partes de %s: o número não bate" % parte)
	for c: Dictionary in (load("res://dados/steam.json") as JSON).data.conquistas:
		var novo: Dictionary = t.conquistas.get(c.id, {})
		if c.has("nome") and (novo.get("nome", "") == "" or novo.get("texto", "") == ""):
			_falha("falta a conquista " + c.id)
	if not str(t.get("conquista_quadro", "")).contains("{}"):
		_falha("falta o texto das conquistas de quadro")

func _letras() -> void:
	var tudo := JSON.stringify([Idioma.textos, prog.abertura, prog.quadros, prog.upgrades, Idioma.NOMES], "", false)
	var csv := FileAccess.open("res://dados/textos.csv", FileAccess.READ)
	while not csv.eof_reached():
		tudo += "".join(csv.get_csv_line())
	var faltam := {}
	for c in tudo:
		if c.unicode_at(0) >= 32 and not _fonte.has_char(c.unicode_at(0)):
			faltam[c] = true
	if not faltam.is_empty():
		_falha("letras sem desenho na fonte: " + "".join(faltam.keys()))
	for c in tr("ASSINATURA"):
		if not (load("res://fontes/Kalam-Regular.woff2") as Font).has_char(c.unicode_at(0)):
			_falha("a assinatura não tem a letra " + c)

func _potes() -> void:
	for u: Dictionary in prog.upgrades:
		_cabe(u.nome, 48, Atelie.LF, "nome do pote")
		_cabe_em(u.texto, 28 if Idioma.atual == "zh" else 30, Atelie.LF, 2, "texto do pote " + u.id)
		_cabe(tr("POTE_ANTES") % u.nome, 36, Atelie.LF, "botão")
		_cabe(tr("POTE_ENCHA") % u.nome, 36, Atelie.LF, "botão")
		_cabe(tr("POTE_DESCOBRIR") % u.nome, 30, Atelie.LF, "ficha")
		for n in int(u.max):
			_cabe(prog.descreve(u.id, 1) if u.max == 1 else prog.descreve(u.id, n, true), 36, Atelie.LF, "medida do pote " + u.id)
		if not str(u.medida).contains("{}"):
			_falha("a medida do pote %s não diz quanto" % u.id)
	for t: Dictionary in prog.tintas:
		_cabe(tr("POTE_DEPOIS") % t.quadro, 36, Atelie.LF, "botão")
		_cabe(t.nome, 40, 520, "tinta na carta")

func _quadros() -> void:
	for q: Dictionary in prog.quadros:
		_cabe(tr("NOME_ANO") % [q.nome, q.ano], 48, Atelie.LF - _larg(tr("BANCADA_TELA") % [4, 4], 30), "nome do quadro")
		for p: Dictionary in q.pistas:
			_cabe(p.nome, 26, Atelie.LF - 30.0, "pista")
			_cabe(p.nome, 36, 790.0, "pista na parede")
		if _fonte.get_multiline_string_size(q.carta_metade, HORIZONTAL_ALIGNMENT_LEFT, 1100.0, 34).y > 112.0:
			_falha("o bilhete de %s passa do papel" % q.id)
		_carta([q.carta], Vector2(1190, 392), 40, 34, "carta de " + q.id)
		if Idioma.linhas(q.regra, _fonte, 44, 690.0).size() > 9:
			_falha("a regra de %s não cabe na chegada" % q.id)
	_carta([prog.abertura.texto, prog.abertura.ps], Vector2(1120, 940), 46, 40, "carta de abertura")
	_carta(_carta_final(), Vector2(1120, 680), 50, 38, "carta final")

## A folha diminui a letra até a carta caber; ela não pode ficar menor que `minimo`.
func _carta(texto: Array, folha: Vector2, tam: int, minimo: int, onde: String) -> void:
	var e := Escrita.new()
	e.tam = tam
	while e.escrever(texto, folha.x - 108.0) > folha.y - 188.0 and e.tam > 20:
		e.tam -= 2
	if e.tam < minimo:
		_falha("%s só cabe com letra %d" % [onde, e.tam])
	e.free()

func _carta_final() -> Array:
	return Idioma.parte("final", (load("res://dados/final.json") as JSON).data.carta)

## Com o texto grande, nada passa do lugar, e carta nenhuma fica com letra menor que a do tamanho normal.
func _grande() -> void:
	Opcoes.texto_grande = true
	for u: Dictionary in prog.upgrades:
		var tam := Letra.bloco(_fonte, u.texto, 28, Vector2(Atelie.LF, Atelie.ALTO_TEXTO))
		if _fonte.get_multiline_string_size(u.texto, HORIZONTAL_ALIGNMENT_LEFT, Atelie.LF, tam).y > Atelie.ALTO_TEXTO:
			_falha("texto grande do pote %s passa da ficha" % u.id)
	for q: Dictionary in prog.quadros:
		_carta([q.carta], CartaQuadro.FOLHA_GRANDE.size, Letra.alvo(40, 60), 42, "carta grande de " + q.id)
	_carta([prog.abertura.texto, prog.abertura.ps], Abertura.FOLHA_GRANDE.size, Letra.alvo(46, 60), 48, "carta de abertura grande")
	_carta(_carta_final(), Final.FOLHA_GRANDE.size, Letra.alvo(50, 60), 52, "carta final grande")
	Opcoes.texto_grande = false

## Com a história terminada, cada página tem tudo o que pode ter.
func _caderno() -> void:
	var c := Caderno.new()
	c.prog = prog
	prog.quadro = prog.quadros.size()
	c.abrir()
	for i in c.paginas.size():
		c._virar(i)
		if c._letra < Caderno.LETRA_MENOR:
			_falha("a página %d do caderno só cabe com letra %d" % [i, c._letra])
	prog.quadro = 0
	c.free()

## Todo tipo de mancha tem cartão, e o texto dele cabe em quatro linhas ao lado do retrato, também com a letra grande.
func _cartoes() -> void:
	var ids: Array = prog.ondas.tipos.keys().filter(func(t: String) -> bool: return t not in Novidades.SEM_FICHA)
	var novidades := Novidades.new()
	for id: String in ids + ["ouro", "pano", "evapora", "mao"]:
		var ficha := novidades.ficha(id)
		if ficha.is_empty():
			_falha("%s não tem cartão em novidades.gd" % id)
			continue
		_cabe_em(ficha[1], 52, Cartao.LARG - Cartao.MARGEM * 2.0 - Cartao.RETRATO, 5, "cartão de %s" % id)
		_cabe(ficha[0], 64, Cartao.LARG - Cartao.MARGEM * 2.0 - Cartao.RETRATO, "título do cartão de %s" % id)

func _telas() -> void:
	_caderno()
	_cabe(tr("CADERNO_AZUL") + "    " + tr("CADERNO_SEM_AZUL"), 36, Caderno.LUGAR.size.x, "versões no caderno")
	_cabe(tr("CADERNO_DICA"), 36, 1400.0, "dica do caderno")
	for s: String in [tr("BOTAO_CADERNO") + "  [%s]" % tr("BOTAO_QUADRADO"), tr("BOTAO_MENU") + "  [%s]" % tr("BOTAO_CIRCULO")]:
		_cabe(s, 24, Atelie.LF * 0.5 - 8.0, "botão pequeno da bancada")
	for s: String in [tr("BOTAO_CONTINUAR"), tr("BOTAO_COMECAR_TELA"), tr("BOTAO_COMECAR_QUADRO"), tr("BOTAO_DE_NOVO")]:
		_cabe(s, 44, Atelie.LF - 20.0, "botão da bancada")
	for s: String in [tr("BOTAO_VER_QUADRO"), tr("BOTAO_PROXIMA_TELA"), tr("BOTAO_PROXIMO_QUADRO")]:
		_cabe(s, 44, 420.0, "botão da carta")
	for s: String in [tr("OPCAO_IDIOMA"), tr("OPCAO_MUSICA"), tr("OPCAO_EFEITOS"), tr("OPCAO_TELA_CHEIA"), tr("OPCAO_FPS"), tr("OPCAO_SUAVE"), tr("OPCAO_GOLPES"), tr("OPCAO_TEXTO"), tr("OPCAO_VELOCIDADE"), tr("OPCAO_VIBRACAO"), tr("MENU_LICENCAS")]:
		_cabe(s, 46, 380.0, "opção")
	for s: String in [tr("OPCAO_CONFORTO"), tr("OPCAO_AJUSTE"), tr("OPCAO_TREMOR"), tr("OPCAO_CLAROES"), tr("OPCAO_PARTICULAS"), tr("OPCAO_CONTRASTE"), tr("OPCAO_LETRA"), tr("OPCAO_SOLVENTE")]:
		_cabe(s, 46, 380.0, "opção")
	for s: String in [tr("OPCAO_IDIOMA"), tr("BOAS_VOLUME"), tr("OPCAO_SUAVE")]:
		_cabe(s, 58, 380.0, "opção da primeira vez")
	for s: String in [tr("OPCAO_TEXTO_ANIMADO"), tr("OPCAO_TEXTO_NA_HORA")]:
		_cabe(s, 46, 420.0, "valor da opção")
	for s: String in [tr("MENU_CONTINUAR"), tr("MENU_NOVO"), tr("MENU_PAREDE"), tr("BOTAO_ESCOLHER"), tr("MENU_APAGAR_SIM"), tr("MENU_APAGAR_NAO")]:
		_cabe(s, 58, 760.0, "menu")
	for s: String in [tr("MENU_COMO_JOGAR"), tr("MENU_TECLAS"), tr("MENU_CONTROLE"), tr("DICA_AJUSTE"), tr("DICA_SUAVE"), tr("DICA_CONTRASTE"), tr("DICA_SOLVENTE")]:
		_cabe(s, 34, 1580.0, "linha de ajuda")
	_cabe_em(tr("MENU_APAGAR_AVISO"), 42, 740.0, 3, "aviso de apagar")
	_cabe(tr("BANCADA_LIMPO") % 100 + "  (+10)  " + tr("BANCADA_RUN") % [120, 99], 30, Atelie.LF, "quanto está limpo e a run")
	_cabe(tr("BOTAO_ESCOLHER") + "  [E]", 32, Atelie.LF, "faixa do retrato")
	_cabe(tr("ESCOLHA_PRONTO"), 34, 1340.0, "explicação da escolha")
	_cabe(tr("ESCOLHA_ATUAL") % 100, 34, 1340.0, "explicação da escolha")
	_cabe(tr("BANCADA_DE_NOVO"), 24, Atelie.LF, "aviso de quadro pronto")
	_cabe(tr("BANCADA_NO"), 28, Atelie.LF, "aviso do nó")
	_cabe(tr("RESUMO_RECORDE") % [24, 999, Idioma.inteiro(12345678)] + tr("RESUMO_ANIL") % 12, 22, Atelie.LF, "resumo da run")
	_cabe(tr("PAREDE_PISTAS") % [3, 3], 34, 330.0, "pistas na parede")
	_cabe(tr("CARTA_VER_UPGRADES"), 42, 720.0, "convite da chegada")
	for s: String in [tr("LICAO_GOLPE"), tr("LICAO_CENTRO"), tr("LICAO_SOLVENTE"), tr("LICAO_PISTA")]:
		_cabe(s, 56, 1800.0, "frase da run")
	_cartoes()
	_cabe(tr("FIM_CONVITE"), 60, Atelie.FICHA - 60.0, "convite do fim da demo")
	_cabe(tr("FIM_BANCADA"), 44, 500.0, "botão do fim da demo")
	_cabe(tr("FIM_PAGINA"), 44, Atelie.LF - 20.0, "botão da página")
	for s: String in [tr("DEMO_CONTINUAR"), tr("DEMO_DO_ZERO")]:
		_cabe(s, 58, 760.0, "menu")
	for q: Dictionary in Demo.cortar(prog.quadros):
		_cabe_em(tr("DEMO_PERGUNTA") % q.nome, 42, 740.0, 3, "pergunta da demo")
	_cabe(tr("TITULO"), 170, 1800.0, "nome do jogo")
