extends SceneTree
## Testa, um a um, os upgrades das tintas do quadro 4 em diante, e confere que todo pote da árvore tem código.
## Uso: godot --headless --path . -s res://testes/teste_upgrades.gd (não grava progresso)
const DT := 1.0 / 60.0
const CENTRO := Vector2(960, 540)
var _falhas := 0
var j: Node2D

func _confere(id: String, ok: bool, detalhe := "") -> void:
	print("%s %s%s" % ["OK     " if ok else "FALHOU ", id, "  (%s)" % detalhe if detalhe != "" else ""])
	_falhas += 0 if ok else 1

## Começa uma run vazia, com o cursor no centro e os níveis pedidos.
func _run(niveis := {}, limpo := false) -> void:
	for id: String in j.prog.niveis:
		j.prog.niveis[id] = niveis.get(id, 0)
	j.prog.quadro = 0
	j.prog.ficha().no = false
	j.prog.ficha().pistas = [0, 1, 2]      # senão o bônus de pista entra no ganho
	j._pos = CENTRO
	j.parede.sujar(j.parede.camadas())
	var c := PackedByteArray()
	c.resize(Parede.TOTAL)
	c.fill(2 if limpo else 0)
	j.parede.sujar(c)
	j._nova_run()
	j.manchas.onda = 1
	j.manchas.lista.clear()

func _mancha(p: Vector2, tipo := "comum", hp := 1000.0) -> Mancha:
	var m: Mancha = j.manchas.criar(tipo, p)
	m.nasce = 0.0
	m.cheio = hp
	m.hp = hp
	return m

## Anda só com as ferramentas e os anéis, com as manchas presas no lugar.
func _anda(s: float, por_segundo := Vector2.ZERO) -> void:
	for k in roundi(s / DT):
		j._pos += por_segundo * DT
		j.manchas.alvo = j._pos
		j.ferramentas.forca = j._forca
		j.ferramentas.passo(DT, j._pos)
		j.manchas._girar_aneis(DT)

func _bate(golpe := 0, limpo := false) -> void:
	j.ferramentas.forca = j._forca
	j.ferramentas.batida(golpe, j._forca, limpo)

## Dano sofrido, em partes da força do cursor.
func _dano(m: Mancha) -> float:
	return (m.cheio - m.hp) / j._forca

func _perto(a: float, b: float) -> bool:
	return absf(a - b) < 0.01 * maxf(1.0, absf(b))

func _init() -> void:
	j = (load("res://principal.tscn") as PackedScene).instantiate()
	j.simula = true
	j.prog.grava = false
	root.add_child(j)
	await process_frame
	j.set_process(false)
	_todos_tem_codigo()
	_ramos()
	_salvo_antigo()
	_medidas()
	_degraus()
	_vela(); _pendulo(); _giz(); _par(); _trilho(); _cantiga(); _obra()
	print("%d falhas" % _falhas)
	quit(1 if _falhas > 0 else 0)

func _todos_tem_codigo() -> void:
	var tudo := ""
	for a in DirAccess.get_files_at("res://scripts/"):
		if a.ends_with(".gd"):
			tudo += FileAccess.get_file_as_string("res://scripts/" + a)
	var sem := []
	for u: Dictionary in j.prog.upgrades:
		if not ('"%s"' % u.id) in tudo and not ("niveis.%s" % u.id) in tudo:
			sem.append(u.id)
	_confere("todo pote tem código", sem.is_empty(), ", ".join(sem))

## Cada tipo segue por um ramo só: todo pote sai de outro do mesmo tipo, menos o primeiro, que sai da Força.
func _ramos() -> void:
	var lugares := {}
	var saem := {}
	var ok := true
	for u: Dictionary in j.prog.upgrades:
		ok = ok and not lugares.has(Vector2(u.x, u.y))
		lugares[Vector2(u.x, u.y)] = u.id
		if u.pai != "" and j.prog.u(u.pai).ramo != u.ramo:
			ok = ok and u.pai == "forca"
			saem[u.ramo] = saem.get(u.ramo, 0) + 1
	_confere("um ramo para cada tipo", ok and saem.size() == j.prog.ramos.size() - 1 and saem.values().max() == 1, str(saem))

## Progresso de antes de a árvore ser reorganizada: o pote comprado continua à venda, mesmo sem o anterior de hoje.
func _salvo_antigo() -> void:
	_run({ forca = 1, embalo = 1, mestre = 2 })
	var p: Progresso = j.prog
	_confere("pote comprado antes da reorganização", p.aberto(p.u("embalo")) and p.aberto(p.u("mestre")) and not p.aberto(p.u("elo")))

## A ficha diz quanto o pote aumenta, sem mudar o valor que o jogo usa.
func _medidas() -> void:
	var p: Progresso = j.prog
	_confere("quanto o pote faz", p.descreve("forca", 0, true) == "+0% > +20% de força" and p.descreve("ressaca", 1, true) == "uma pancada a cada 6 > 4 batidas"
		and p.descreve("respingo", 1, true) == "+23% > +47% de área" and p.descreve("poca", 3) == "+100% de área" and _perto(p.efeito("respingo"), 30.0 + 7.0 * p.niveis.respingo)
		and p.descreve("tampa", 1) == "4% mais devagar" and _perto(p.valor("forca", 1), 120.0), p.descreve("forca", 0, true))

## Braço solto e Corpo todo na força, Enxágue e Enxurrada na limpeza: cada nível multiplica por mais que o anterior.
func _degraus() -> void:
	_run()
	var sem: float = j._forca
	for id: String in ["braco", "corpo", "enxague", "enxurrada"]:
		var ok := true
		for n in range(2, int(j.prog.u(id).max) + 1):
			var antes: float = j.prog.valor(id, n - 1)
			ok = ok and j.prog.valor(id, n) / antes > antes / j.prog.valor(id, n - 2) + 0.05
		_run({ id: 1 })
		var vezes: float = j._limpeza if id in ["enxague", "enxurrada"] else j._forca / sem
		_confere(id, ok and _perto(vezes, j.prog.u(id).passo), "%.2f vezes" % vezes)

func _vela() -> void:
	_run({ vela = 1 })
	var m := _mancha(CENTRO + Vector2(100, 0))
	_anda(1.0)
	_bate()
	_confere("vela", j.ferramentas._velas.size() == 1 and _perto(_dano(m), 0.5), "dano %.2f" % _dano(m))
	_anda(3.5)
	var acabou: bool = j.ferramentas._velas.is_empty()
	_run({ vela = 1, pavio = 5 })
	_anda(1.0)
	_anda(6.0)
	_confere("pavio", acabou and j.ferramentas._velas.size() == 1)
	_run({ vela = 1, chama = 6 })
	m = _mancha(CENTRO + Vector2(200, 0))
	_anda(1.0)
	_bate()
	_confere("chama", _perto(_dano(m), 1.4), "dano %.2f, a 200 pixels" % _dano(m))
	var quantas := []
	for n in [0, 3]:
		_run({ vela = 1, pavio = 5, procissao = n })
		for k in 5:
			_anda(0.7)
			_anda(0.2, Vector2(900, 0))
		quantas.append(j.ferramentas._velas.size())
	_confere("procissao", quantas == [1, 4], str(quantas))
	var ganhos := []
	for n in [0, 5]:
		_run({ benta = n })
		for k in 4:
			j.manchas.ferir(_mancha(CENTRO, "farpa", 1.0), 99.0, 0)
		var antes: float = j.ganho
		j.manchas.ferir(_mancha(CENTRO, "gota", 1.0), 99.0, 0)
		ganhos.append([antes / 4.0, j.ganho - antes])
	# no nível 5, a gota rende 1000% do que rendeu cada mancha, qualquer que seja o quadro
	_confere("benta", ganhos[1][1] - ganhos[0][1] > ganhos[1][0] * 9.0 and ganhos[1][1] - ganhos[0][1] < ganhos[1][0] * 11.0, str(ganhos))

func _pendulo() -> void:
	_run({ pendulo = 1 })
	var m := _mancha(CENTRO + Vector2(0, 200))
	var longe := _mancha(CENTRO + Vector2(0, 340))
	_anda(TAU / Ferramentas.V_PENDULO)
	_confere("pendulo", _perto(_dano(m), 0.6) and _dano(longe) == 0.0, "dano %.2f por volta" % _dano(m))
	_run({ pendulo = 1, peso = 8 })
	m = _mancha(CENTRO + Vector2(0, 200))
	_anda(TAU / Ferramentas.V_PENDULO)
	_confere("peso", _perto(_dano(m), 1.8), "dano %.2f" % _dano(m))
	_run({ pendulo = 1, corda = 5 })
	longe = _mancha(CENTRO + Vector2(0, 340))
	_anda(TAU / Ferramentas.V_PENDULO)
	_confere("corda", _dano(longe) > 0.0)
	_run({ pendulo = 1, dois = 1 })
	m = _mancha(CENTRO + Vector2(0, 200))
	_anda(TAU / Ferramentas.V_PENDULO)
	_confere("dois", _perto(_dano(m), 1.2), "dano %.2f por volta" % _dano(m))
	var ganhos := []
	for vel in [0.0, 600.0]:
		_run({ impulso = 5 })
		j.ferramentas.vel = vel
		j.manchas.ferir(_mancha(CENTRO, "comum", 1.0), 99.0, 0)
		ganhos.append(j.ganho)
	_confere("impulso", _perto(ganhos[1] / ganhos[0], 1.6), str(ganhos))

func _giz() -> void:
	_run({ giz = 1 })
	j._pos = Vector2(500, 540)
	var m := _mancha(Vector2(700, 540))
	_anda(0.5, Vector2(800, 0))
	var d := _dano(m)
	_confere("giz", d >= 0.25 and d <= 0.51, "dano %.2f" % d)
	_anda(2.0)
	var sumiu: bool = j.ferramentas._risco.size() <= 1
	_run({ giz = 1, traco = 5 })
	j._pos = Vector2(500, 540)
	_anda(0.5, Vector2(800, 0))
	_anda(2.0)
	_confere("traco", sumiu and j.ferramentas._risco.size() > 10)
	_run({ giz = 1, gizgrosso = 8 })
	j._pos = Vector2(500, 540)
	m = _mancha(Vector2(700, 590))
	_anda(0.4, Vector2(800, 0))
	_confere("gizgrosso", _dano(m) >= 0.88, "dano %.2f, ao lado do risco" % _dano(m))
	_run({ fila = 1 })
	m = _mancha(CENTRO)
	var igual := _mancha(CENTRO + Vector2(700, 0))
	var outra := _mancha(CENTRO + Vector2(-700, 0), "borrao")
	j.manchas.ferir(m, j._forca, 0)
	_confere("fila", _perto(_dano(m), 1.0) and _perto(_dano(igual), 0.25) and _dano(outra) == 0.0)
	var boas := []
	for n in 4:
		_run({ recreio = n })
		var c := 0
		for o in range(1, 11):
			j.manchas.onda = o
			c += 1 if j.manchas.no_recreio() else 0
		boas.append(c)
	j.manchas.onda = 4
	var facil: Mancha = j.manchas.criar("comum", CENTRO)
	_confere("recreio", boas == [0, 2, 4, 6] and facil.valor == 10.0, "ondas boas em dez: %s" % str(boas))

func _par() -> void:
	_run({ par = 1 })
	j._pos = Vector2(400, 540)
	_anda(DT)
	var m := _mancha(Vector2(1520, 540))
	_bate()
	_confere("par", _perto(_dano(m), 0.5), "dano %.2f" % _dano(m))
	_run({ par = 1, passo = 8 })
	j._pos = Vector2(400, 540)
	_anda(DT)
	m = _mancha(Vector2(1520, 540))
	_bate()
	_confere("passo", _perto(_dano(m), 1.3), "dano %.2f" % _dano(m))
	_run({ par = 1, giro = 1 })
	m = _mancha(CENTRO + Vector2(400, 0))
	_anda(1.0)
	_confere("giro", _perto(_dano(m), 2.0), "dano %.2f" % _dano(m))
	_run({ salao = 5 })
	_confere("salao", _perto(j.manchas.enxame, 1.75))

func _trilho() -> void:
	_run({ trilho = 1 })
	var m := _mancha(CENTRO + Vector2(600, 20))
	var acima := _mancha(CENTRO + Vector2(0, -300))
	_bate(1)
	_anda(1.0)
	var fraco := _dano(m)
	_bate(0)
	_anda(1.0)
	_confere("trilho", fraco == 0.0 and _perto(_dano(m), 0.8) and _dano(acima) == 0.0, "dano %.2f" % _dano(m))
	_run({ trilho = 1, locomotiva = 10 })
	m = _mancha(CENTRO + Vector2(600, 0))
	_bate(0)
	_anda(1.0)
	_confere("locomotiva", _perto(_dano(m), 2.8), "dano %.2f" % _dano(m))
	_run({ trilho = 1, dupla = 1 })
	acima = _mancha(CENTRO + Vector2(0, -300))
	_bate(0)
	_anda(1.0)
	_confere("dupla", _perto(_dano(acima), 0.8))
	_run({ apito = 3 })
	m = _mancha(CENTRO + Vector2(600, 0))
	for k in 8:
		_bate(k % 4)
	var antes := m.p
	j.manchas.ativa = true
	for k in 170:
		j.manchas.passo(DT)
	var quieta := m.p == antes
	for k in 60:
		j.manchas.passo(DT)
	_confere("apito", quieta and m.p != antes, "parada por 3 s")
	_run({ bagagem = 8 })
	j.manchas.onda = 10
	j.ganho = 100.0
	j._encerrar()
	_confere("bagagem", _perto(j.ganho, 260.0), "100 pixels viram %d em dez ondas" % roundi(j.ganho))

func _cantiga() -> void:
	_run({ cantiga = 1 }, true)
	var m := _mancha(CENTRO + Vector2(500, 0))
	_bate(0, false)
	var sujo: int = j.ferramentas._notas.size()
	_bate(0, true)
	_anda(1.5)
	_confere("cantiga", sujo == 0 and _perto(_dano(m), 0.6), "dano %.2f" % _dano(m))
	_run({ cantiga = 1, voz = 10 }, true)
	m = _mancha(CENTRO + Vector2(500, 0))
	_bate(0, true)
	_anda(1.5)
	_confere("voz", _perto(_dano(m), 2.1), "dano %.2f" % _dano(m))
	_run({ cantiga = 1, refrao = 1 }, true)
	m = _mancha(CENTRO + Vector2(500, 0))
	_bate(0, true)
	_anda(2.0)
	_confere("refrao", _perto(_dano(m), 1.2), "dano %.2f" % _dano(m))
	var andou := []
	for n in [0, 6]:
		_run({ colo = n })
		m = _mancha(CENTRO + Vector2(300, 0))
		m.v = Vector2(-100, 0)
		var antes := m.p.x
		j.manchas._mover(m, DT)
		andou.append(antes - m.p.x)
	_confere("colo", _perto(andou[1] / andou[0], 0.4), "anda %d%% do normal" % roundi(andou[1] / andou[0] * 100.0))
	var ganhos := []
	for n in [0, 8]:
		_run({ manta = n }, true)
		j.manchas.ferir(_mancha(CENTRO, "comum", 1.0), 99.0, 0)
		ganhos.append(j.ganho)
	_confere("manta", _perto(ganhos[1] / ganhos[0], 2.6), str(ganhos))

func _obra() -> void:
	_run({ obra = 1, mare = 1 })
	var m := _mancha(CENTRO + Vector2(800, 0))
	for k in 15:
		_bate(k % 4)
	_anda(1.5)
	var antes := _dano(m)
	_bate(3)
	_anda(1.5)
	_confere("obra", antes == 0.0 and _perto(_dano(m), 1.0), "uma vez a cada 16 golpes")
	_run({ obra = 1, luz = 1, mare = 1, vela = 1, pendulo = 1, giz = 1, par = 1, trilho = 1, cantiga = 1 }, true)
	m = _mancha(CENTRO + Vector2(150, 0))
	_anda(1.0)
	for k in 16:
		_bate(k % 4, true)
		_anda(0.3)
	_confere("obra com tudo junto", _dano(m) > 10.0, "dano %.1f em 16 golpes" % _dano(m))
	_run()
	var f: float = j._forca
	var r: float = j._rende()
	var meia: float = j._meia
	_run({ poucos = 20 })
	_confere("poucos", _perto(j._forca / f, pow(1.1, 20)) and _perto(j._rende() / r, pow(1.1, 20)), "força e pixels, x%.1f no nível 20" % (j._forca / f))
	_confere("poucos, área do pincel", _perto(pow(j._meia / meia, 2.0), pow(1.03, 20)), "x%.2f no nível 20" % pow(j._meia / meia, 2.0))
