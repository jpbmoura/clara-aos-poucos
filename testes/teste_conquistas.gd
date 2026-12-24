extends SceneTree
## Testa as conquistas com uma Steam de mentira e confere que o jogo segue igual sem ela.
## Uso: godot --headless --path . -s res://testes/teste_conquistas.gd
## Grava e apaga arquivos salvos: rode com XDG_DATA_HOME apontando para uma pasta vazia (ferramentas/conferir.sh faz isso).
const ACOES := { "ondas_leves": "MAO_LEVE", "golpe": "UM_PUXA_O_OUTRO", "ondas_limpas": "CASA_ARRUMADA", "dourada": "ACHADO", "folego": "DE_UM_FOLEGO_SO" }
var _falhas := 0

# gdlint: disable=function-name
## Faz o papel da extensão GodotSteam: os nomes são os dela.
class SteamFalsa extends Object:
	var status := 0
	var publicadas := {}           ## id: já ganha
	var enviadas := []
	var gravou := 0
	func steamInitEx(_id: int, _retornos: bool) -> Dictionary:
		return { "status": status, "verbal": "de mentira" }
	func getAchievement(id: String) -> Dictionary:
		return { "ret": publicadas.has(id), "achieved": publicadas.get(id, false) }
	func setAchievement(id: String) -> bool:
		publicadas[id] = true
		enviadas.append(id)
		return true
	func storeStats() -> bool:
		gravou += 1
		return true

func _confere(nome: String, ok: bool, detalhe: Variant = "") -> void:
	print("%s %s%s" % ["OK     " if ok else "FALHOU ", nome, "" if ok else "  (%s)" % str(detalhe)])
	_falhas += 0 if ok else 1

func _nova(p := Progresso.new()) -> Conquistas:
	var c := Conquistas.new()
	c.prog = p
	return c

func _init() -> void:
	_dados()
	_progresso()
	_acoes()
	_steam()
	_save()
	await _no_jogo()
	quit(1 if _falhas > 0 else 0)

func _dados() -> void:
	var c := _nova()
	var ids := {}
	for x: Dictionary in c.lista:
		ids[x.id] = true
	_confere("são 21, sem repetir", c.lista.size() == 21 and ids.size() == 21, ids.size())
	_confere("do quarto quadro em diante, ocultas", c.lista.all(func(x: Dictionary) -> bool: return x.get("oculta", false) == (x.quando == "quadro" and x.valor > 3)))
	var proibido := RegEx.create_from_string("(?i)clara|irm|mort|morr|cadeira|sister|death|dead|died|chair|hermana|muert|silla|克拉拉|姐|妹|死|椅")
	for idioma in Idioma.TODOS:
		Idioma.usar(idioma)
		c.prog.traduzir()
		var tudo := JSON.stringify([c.lista, Idioma.textos.get("conquistas", {}), Idioma.textos.get("nomes", [])], "", false)
		_confere("nada entrega a história em " + idioma, proibido.search(tudo) == null)
	Idioma.usar("pt_BR")

func _progresso() -> void:
	var c := _nova()
	c.conferir()
	_confere("save vazio não ganha nada", c.prog.conquistas.is_empty(), c.prog.conquistas)
	for i in c.prog.quadros.size():
		c.prog.quadro = i
		c.conferir()
		var prontos := c.prog.conquistas.filter(func(id: String) -> bool: return id.begins_with("QUADRO")).size()
		if prontos != int(c.prog.quadros[i].quadro) - 1:
			_confere("só o quadro inteiro conta, em " + c.prog.quadros[i].id, false, prontos)
	c.prog.quadro = c.prog.quadros.size()
	c.conferir()
	_confere("os dez quadros", c.prog.conquistas.size() == 10, c.prog.conquistas)

	c = _nova()
	c.prog.niveis.forca = 9
	c.conferir()
	_confere("primeiro pote", c.prog.conquistas == ["PRIMEIRO_POTE"], c.prog.conquistas)
	c.prog.niveis.forca = 10
	c.conferir()
	_confere("pote cheio", c.prog.conquistas == ["PRIMEIRO_POTE", "POTE_CHEIO"], c.prog.conquistas)
	var ferramentas := c.prog.upgrades.filter(func(u: Dictionary) -> bool: return u.moeda == "tinta")
	_confere("há nove ferramentas", ferramentas.size() == 9, ferramentas.size())
	for u: Dictionary in ferramentas:
		_confere("caixa completa espera por " + u.id, not ("CAIXA_COMPLETA" in c.prog.conquistas))
		c.prog.niveis[u.id] = 1
		c.conferir()
	_confere("caixa completa", "CAIXA_COMPLETA" in c.prog.conquistas)

	c = _nova()
	var achadas := 0
	var quando := {}
	for i in c.prog.quadros.size():
		for k in c.prog.quadros[i].pistas.size():
			c.prog.fichas[i].pistas.append(k)
			achadas += 1
			c.conferir()
			for id: String in c.prog.conquistas:
				if not quando.has(id):
					quando[id] = achadas
	_confere("pistas: 1, 15 e 30", achadas == 30 and quando == { "OLHO_ATENTO": 1, "QUEM_PROCURA": 15, "NADA_ESCAPA": 30 }, quando)

func _acoes() -> void:
	var c := _nova()
	c.nova_run()
	for n in range(1, 4):
		c.onda_nova(n)
	c.tocou()
	c.onda_nova(4)
	for n in range(5, 7):
		c.onda_nova(n)
	_confere("um toque recomeça a conta", c.prog.conquistas.is_empty(), c.prog.conquistas)
	c.onda_nova(7)
	_confere("mão leve", c.prog.conquistas == [ACOES.ondas_leves], c.prog.conquistas)

	c = _nova()
	c.nova_run()
	c.onda_nova(1)
	for n in range(2, 6):
		c.tocou()
		c.onda_limpa()
		c.onda_nova(n)
	c.nova_run()
	c.onda_nova(1)
	c.tocou()
	c.onda_limpa()
	c.onda_nova(2)
	_confere("as ondas limpas são da mesma run", c.prog.conquistas.is_empty(), c.prog.conquistas)
	for n in range(3, 7):
		c.tocou()
		c.onda_limpa()
		c.onda_nova(n)
	_confere("casa arrumada", c.prog.conquistas == [ACOES.ondas_limpas], c.prog.conquistas)

	c = _nova()
	c.golpe(9)
	_confere("nove manchas não bastam", c.prog.conquistas.is_empty())
	c.golpe(10)
	_confere("um puxa o outro", c.prog.conquistas == [ACOES.golpe])

	c = _nova()
	c.no_acordou()
	c.nova_run()
	c.no_caiu()
	_confere("nó vencido na run seguinte não conta", c.prog.conquistas.is_empty())
	c.no_acordou()
	c.no_caiu()
	_confere("de um fôlego só", c.prog.conquistas == [ACOES.folego])

func _steam() -> void:
	_confere("sem a extensão, a ponte fica desligada", not Engine.has_singleton("Steam") and not _ligada(480).ligada)
	var s := SteamFalsa.new()
	Engine.register_singleton("Steam", s)
	_confere("sem AppID, a ponte fica desligada", PonteSteam.app_id() > 0 or not _ligada(0).ligada)
	s.status = 2
	_confere("com a Steam fechada, a ponte fica desligada", not _ligada(480).ligada)
	s.status = 0
	var c := _nova()
	c.ponte = _ligada(480)
	_confere("com a Steam aberta, a ponte liga", c.ponte.ligada)
	s.publicadas = { "PRIMEIRO_POTE": false, "ACHADO": true }
	c.prog.niveis.forca = 1
	c.conferir()
	_confere("a conquista vai para a Steam", s.enviadas == ["PRIMEIRO_POTE"] and s.gravou == 1, s.enviadas)
	c.fez("dourada", 1)
	c.golpe(10)
	_confere("a repetida e a não publicada não são enviadas", s.enviadas.size() == 1 and s.gravou == 1, s.enviadas)
	s.publicadas.UM_PUXA_O_OUTRO = false
	c.retomar()
	_confere("o que ficou para trás vai ao reabrir", s.enviadas == ["PRIMEIRO_POTE", "UM_PUXA_O_OUTRO"], s.enviadas)
	c.prog.grava = false
	s.publicadas.DE_UM_FOLEGO_SO = false
	c.no_acordou()
	c.no_caiu()
	_confere("testes e atalhos do editor não mandam nada", s.enviadas.size() == 2)
	c.prog.grava = true
	Demo.ativa = true
	c.retomar()
	_confere("na demo elas ficam só no save", s.enviadas.size() == 2 and "DE_UM_FOLEGO_SO" in c.prog.conquistas, s.enviadas)
	Demo.ativa = false
	c.retomar()
	_confere("e o jogo completo as entrega", s.enviadas.back() == "DE_UM_FOLEGO_SO", s.enviadas)
	Engine.unregister_singleton("Steam")
	s.free()

func _ligada(id: int) -> PonteSteam:
	var p := PonteSteam.new()
	p.ligar(id)
	return p

func _save() -> void:
	var p := Progresso.new()
	p.quadro = 1
	p.conquistas = ["ACHADO"]
	p.salvar()
	var q := Progresso.new()
	_confere("o save guarda as conquistas da run", q.carregar() and q.conquistas == ["ACHADO"], q.conquistas)
	q.zerar()
	_confere("recomeçar do zero não as apaga", q.conquistas == ["ACHADO"])
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Progresso.ARQUIVO))
	d.erase("conquistas")
	var f := FileAccess.open(Progresso.ARQUIVO, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var c := _nova()
	_confere("save de antes das conquistas abre", c.prog.carregar() and c.prog.conquistas.is_empty())
	c.comecar(c.prog)
	_confere("e recebe as que já merecia", c.prog.conquistas == ["QUADRO_01"], c.prog.conquistas)
	for caminho: String in [Progresso.ARQUIVO] + Progresso.COPIAS:
		if FileAccess.file_exists(caminho):
			DirAccess.remove_absolute(caminho)

## Os avisos da run chegam às conquistas.
func _no_jogo() -> void:
	var j: Node2D = (load("res://principal.tscn") as PackedScene).instantiate()
	j.simula = true
	j.prog.grava = false
	root.add_child(j)
	await process_frame
	j.set_process(false)
	j.prog.zerar()
	j._por_quadro()
	j._nova_run()
	j.manchas.lista.clear()
	for k in 10:
		var m: Mancha = j.manchas.criar("comum", Vector2(960, 540))
		m.nasce = 0.0
		m.ouro = k == 0
	j._golpe(Vector2(48, 27), 1e9, true)
	_confere("no jogo: dez manchas em uma pincelada, uma dourada", j.prog.conquistas == ["ACHADO", "UM_PUXA_O_OUTRO"], j.prog.conquistas)
	for n in range(1, 7):
		j._onda_limpa(n)
		j._onda_nova(n)
	_confere("no jogo: ondas limpas e sem encostar", "MAO_LEVE" in j.prog.conquistas and "CASA_ARRUMADA" in j.prog.conquistas, j.prog.conquistas)
	j._comprou({})
	j.prog.niveis.forca = 1
	j._comprou({})
	_confere("no jogo: a compra conta", "PRIMEIRO_POTE" in j.prog.conquistas)
	_na_parede(j)
	j.queue_free()

## Quem terminou o jogo sem as pistas ainda pode achar as 30 na parede da casa.
func _na_parede(j: Node2D) -> void:
	j.prog.quadro = j.prog.quadros.size()
	for f: Dictionary in j.prog.fichas:
		f.pistas = []
	var parede: ParedeCasa = j.atelie.parede_casa
	for n in 10:
		parede.foco = n
		parede._entrar()
		for t in parede._telas.size():
			parede._abrir_tela(t)
			for pista: Dictionary in j.prog.quadros[parede._telas[t]].pistas:
				for k in 5:
					parede.procurar(parede._area(pista.area).get_center(), 0.2)
		parede._voltar()
	_confere("no jogo: as 30 pistas na parede da casa", parede.achadas() == 30 and "NADA_ESCAPA" in j.prog.conquistas, parede.achadas())
