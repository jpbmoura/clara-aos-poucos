extends SceneTree
## Testa as regras do quadro 4: demãos de azul, manchas em par e os nós, que voltam inteiros a cada run.
## Uso: godot --headless --path . -s res://testes/teste_regras.gd (não grava progresso)
const DT := 1.0 / 60.0
const CENTRO := Vector2(960, 540)
var _falhas := 0
var j: Node2D

func _confere(nome: String, ok: bool, detalhe := "") -> void:
	print("%s %s%s" % ["OK     " if ok else "FALHOU ", nome, "  (%s)" % detalhe if detalhe != "" else ""])
	_falhas += 0 if ok else 1

func _abrir(id: String) -> void:
	for i in j.prog.quadros.size():
		if j.prog.quadros[i].id == id:
			j.prog.quadro = i
	j._por_quadro()
	j._nova_run()
	j.manchas.lista.clear()
	j.manchas._fila.clear()
	if j.prog.ficha().no:              # a limpeza acima levou o nó: ele volta a acordar
		j._acordar_no()

func _init() -> void:
	j = (load("res://principal.tscn") as PackedScene).instantiate()
	j.simula = true
	j.prog.grava = false
	root.add_child(j)
	await process_frame
	j.set_process(false)
	_demaos()
	_pares()
	_segunda_metade()
	_douradas()
	_vale()
	_bordas()
	_gotas()
	_lados_da_mare()
	_balanco()
	_licoes()
	_fila()
	_rodas()
	_trens()
	_abrigos()
	_pano()
	_controle()
	_no()
	_golpes_dos_nos()
	quit(1 if _falhas > 0 else 0)

func _demaos() -> void:
	for id: String in ["casamento", "batizado1", "batizado2"]:
		j.prog.zerar()
		_abrir(id)
		var p: Parede = j.parede
		var i := 40 * Parede.LARG
		while p.no[i] == 1 or p.cor_falsa[i].a < 0.5:      # em O Casamento, parte da pintura não tem azul
			i += 1
		var c := Vector2(i % Parede.LARG + 0.5, 40.5)
		var passos := []
		while p.faltam(i) > 0 and passos.size() < 9:
			p.respingar(c, 1, j.mare)
			# o respingo escolhe com uma pitada de acaso: só interessa este bloco
			if i in p.quebrados:
				passos.append(p.camadas()[i])
		var espera := [1, 2] if id == "casamento" else [3, 1, 2]
		_confere("camadas de um bloco em " + id, passos == espera, str(passos))
		var antes := p.progresso()
		var guardado := p.camadas()
		p.sujar(guardado)
		_confere("camadas guardadas e repostas em " + id, p.camadas() == guardado and is_equal_approx(p.progresso(), antes))
		p.retratar()
		p.varrer(c, 200.0)
		_confere("varrer limpa tudo em " + id, is_equal_approx(p.progresso(), 1.0), "%.3f" % p.progresso())

func _par() -> Mancha:
	j.manchas.lista.clear()
	var m: Mancha = j.manchas.criar("gemea", CENTRO)
	m.ao_nascer()
	m.nasce = 0.0
	m.par.nasce = 0.0
	return m

func _espera(m: Mancha, s: float) -> void:
	for k in roundi(s / DT):
		for x: Mancha in [m, m.par]:
			x.mover(DT, Vector2.UP, 500.0)
	j.manchas._limpar_mortas()

func _pares() -> void:
	j.prog.zerar()
	_abrir("batizado1")
	var prazo: float = j.prog.ondas.tipos.gemea.prazo
	var m := _par()
	_confere("nascem duas, ligadas", j.manchas.lista.size() == 2 and m.par.par == m)
	var antes: int = j._estouros
	j.manchas.ferir(m, 1e6, 0)
	_confere("uma sozinha cai e não paga", j._estouros == antes and m.caida > 0.0 and not m.morta and j.ganho == 0.0)
	j.manchas.ferir(m, 1e6, 0)
	_confere("caída não é ferida nem alcançada", not m.morta and not j.manchas.alcancavel(m))
	_espera(m, prazo + 0.1)
	_confere("a outra refaz a que caiu", m.caida <= 0.0 and m.hp > 0.0 and m.fere and j.manchas.lista.size() == 2)
	j.manchas.ferir(m, 1e6, 0)
	_espera(m, prazo * 0.8)
	j.manchas.ferir(m.par, 1e6, 0)
	j.manchas._limpar_mortas()
	_confere("as duas a tempo estouram e pagam", j._estouros == antes + 2 and j.manchas.lista.is_empty())
	m = _par()
	antes = j._estouros
	m.p = CENTRO + Vector2(-50, 0)
	m.par.p = CENTRO + Vector2(50, 0)
	j.manchas.golpear(CENTRO, 90.0, 1e6)
	_confere("um golpe só leva as duas", j._estouros == antes + 2 and j.manchas.lista.is_empty())

func _segunda_metade() -> void:
	j.prog.zerar()
	_abrir("berco")
	j._acordar_no()
	var c: Mancha = j.manchas.chefe
	c.nasce = 0.0
	c.compasso(0)
	var antes: int = j.manchas.lista.filter(func(m: Mancha) -> bool: return m.tipo == "verniz").size()
	c.hp = c.cheio * 0.4
	for k in 5:
		c.compasso(0)
	var depois: int = j.manchas.lista.filter(func(m: Mancha) -> bool: return m.tipo == "verniz").size()
	_confere("ferido, o nó de O Berço chama verniz", antes == 0 and depois == 3)
	_abrir("praia2")
	var m: Mare = j.mare
	var d: Dictionary = m.d
	m.preparar(d)
	var subidas := []
	for k in 80 * 8:
		var b := k / 8.0
		if b > 20.0:
			m.pressa = d.pressa
		if m.passo(b, 0.0):
			subidas.append(b)
	_confere("ferido, o nó de A Praia apressa a maré na virada do ciclo", subidas == [6.0, 22.0, 36.5, 48.5, 60.5, 72.5], str(subidas))

func _licoes() -> void:
	j.prog.zerar()
	j.prog.frases = []
	_abrir("casamento")
	var l: Licoes = j.licoes
	var tique := func(segundos: float) -> void:
		for k in roundi(segundos / DT):
			l.passo(DT)
			j.manchas.passo(DT)
	tique.call(2.0)
	var m: Mancha = l._alvo
	var antes := m.p
	tique.call(3.0)
	_confere("a run 1 começa com uma mancha parada, sozinha", j.manchas.lista == [m] and m.p == antes)
	_confere("o solvente ainda não corre e a frase fica na tela", not l.castiga() and l.text == tr("LICAO_GOLPE") and l.modulate.a == 1.0)
	m.morta = true
	tique.call(3.0)
	_confere("a segunda mancha avança", l._alvo != m and l._alvo.v.length() > 1.0 and l.text == tr("LICAO_CENTRO"))
	l._alvo.morta = true
	tique.call(0.1)
	_confere("depois dela o solvente corre e as ondas vêm", l.castiga() and not j.manchas.guiada)
	_confere("a run 1 só acaba com o preço da Força", l.segura(10.0) and not l.segura(30.0))
	l.soltar()
	_confere("encerrar pela pausa não fica preso", not l.segura(0.0))
	j.prog.zerar()
	_abrir("casamento")
	tique.call(2.0)
	_confere("quem recomeça não vê a frase de novo", l.modulate.a == 0.0 and l._alvo != null)
	for caso: Array in [["berco", "verniz"], ["praia1", ""], ["batizado1", "gemea"], ["quintal1", "balanco"], ["quintal2", ""], ["escola1", "fila"], ["baile1", "roda"], ["estacao1", "trem"], ["colo1", "abrigo"]]:
		_abrir(caso[0])
		j.manchas._proxima()
		var fila: Array = j.manchas._fila.map(func(x: Array) -> String: return x[1])
		_confere("estreia em %s: %s" % [caso[0], caso[1] if caso[1] else "nenhuma"], fila == [caso[1]] if caso[1] else fila.size() > 3, str(fila))

func _fila() -> void:
	j.prog.zerar()
	_abrir("escola1")
	var m: Mancha = j.manchas.criar("fila", Vector2(900, 500))
	m.ao_nascer()
	var fila: Array = j.manchas.lista.filter(func(o: Mancha) -> bool: return o.tipo == "fila")
	var andar := func(segundos: float) -> void:
		for k in roundi(segundos / DT):
			for o: Mancha in fila:
				o.nasce = 0.0
				if not o.morta:
					j.manchas._mover(o, DT)
	andar.call(1.0)
	var papeis := func() -> Array: return fila.map(func(o: Mancha) -> int: return o.papel)
	_confere("a fila tem líder, meio e última", papeis.call() == [0, 1, 1, 1, 2], str(papeis.call()))
	_confere("a última vale o dobro", fila[4].valor == fila[3].valor * 2.0)
	_confere("a fila anda junta", fila[4].p.distance_to(fila[3].p) < 90.0)
	fila[2].morta = true
	fila[4].morta = true
	andar.call(0.5)
	_confere("sem a do meio e sem a última, a fila se fecha", papeis.call() == [0, 1, 1, 2, 2] and fila[3].frente == fila[1], str(papeis.call()))
	fila[0].morta = true
	andar.call(0.2)
	_confere("sem a líder, as outras se soltam", fila[1].papel == 3 and fila[3].papel == 3)
	_confere("soltas, nenhuma vale o dobro", fila[1].valor == fila[3].valor)
	_abrir("escola3")
	j._acordar_no()
	var c: Mancha = j.manchas.chefe
	_confere("o nó de A Escola vem no fim de uma fila", c.frente != null and j.manchas.lista.size() == 9, str(j.manchas.lista.size()))
	c.frente.frente.frente.papel = 3
	c.hp = c.cheio * 0.4
	c.mover(DT, Vector2.UP, 500.0)
	_confere("ferido, a fila do nó se solta", c.frente == null and j.manchas.lista.all(func(o: Mancha) -> bool: return o == c or o.papel == 3))

func _rodas() -> void:
	_abrir("baile1")
	var m: Mancha = j.manchas.criar("roda", Vector2(900, 540))
	m.ao_nascer()
	var o: Mancha = m.par
	m.nasce = 0.0
	o.nasce = 0.0
	var giros := []
	for k in 8 * 45:                             # dois compassos, 45 passos por batida
		j.manchas.batida = k / 45.0
		j.manchas._mover(m, 0.75 / 45.0)
		j.manchas._mover(o, 0.75 / 45.0)
		if k == 2 * 45 or k == 6 * 45:
			giros.append(signf((m.p - o.p).cross(m.v - o.v)))
	_confere("a roda troca de sentido a cada compasso", giros[0] == -giros[1] and giros[0] != 0.0, str(giros))
	_confere("as duas ficam em lados opostos", absf(m.p.distance_to(o.p) - 260.0) < 30.0, str(m.p.distance_to(o.p)))
	var antes := o.valor
	m.hp = 0.0
	j.manchas.ferir(m, 1.0, 9)
	_confere("quem perde o par vale o dobro por um instante", m.morta and o.par == null and o.valor == antes * 2.0)
	for k in 90:
		o.mover(DT, Vector2.UP, 500.0)
	_confere("depois volta ao valor de antes", o.valor == antes)

func _trens() -> void:
	_abrir("estacao1")
	j.manchas.alvo = Vector2(960, 540)
	var m: Mancha = j.manchas.criar("trem", Vector2(900, 540))
	m.ao_nascer()
	var trem: Array = j.manchas.lista.duplicate()
	var andar := func(segundos: float) -> void:
		for k in roundi(segundos / DT):
			for o: Mancha in trem:
				if not o.morta:
					j.manchas._mover(o, DT)
	andar.call(1.0)
	var fora := trem.all(func(o: Mancha) -> bool: return o.p.x < 0.0 or o.p.x > 1920.0)
	_confere("o trem espera fora da tela, com o trilho aceso", trem.size() == 5 and fora and m.parado == 1)
	m.compasso(0)
	andar.call(1.5)
	_confere("na batida forte ele parte, em linha", absf(m.p.x - 960.0) < 960.0 and trem.all(func(o: Mancha) -> bool: return o.p.y == m.p.y))
	_confere("os vagões mantêm a distância", absf(absf(trem[4].p.x - m.p.x) - 4 * 66.0) < 2.0, str(trem[4].p.x - m.p.x))
	var lado: float = m.lado
	m.morta = true
	var x: float = trem[1].p.x
	andar.call(0.5)
	_confere("sem a locomotiva, o resto segue devagar", absf(trem[1].p.x - x) < 200.0 and absf(trem[1].p.x - x) > 60.0, str(trem[1].p.x - x))
	andar.call(12.0)
	_confere("do outro lado, volta por outro trilho", trem[1].lado == -lado and trem[1].parado == 1)
	_abrir("estacao4")
	j._acordar_no()
	var c: Mancha = j.manchas.chefe
	c.nasce = 0.0
	j.manchas.batida = 10.0
	c.mover(DT, Vector2.UP, 500.0)
	_confere("o nó na janela aberta pode ser ferido", j.manchas.alcancavel(c))
	c.compasso(0)
	c.compasso(0)
	c.mover(DT, Vector2.UP, 500.0)
	var antes: float = c.hp
	j.manchas.ferir(c, 1000.0, 9)
	_confere("a caminho da outra janela, não", not j.manchas.alcancavel(c) and c.hp == antes)

func _abrigos() -> void:
	_abrir("colo1")
	var campo: Manchas = j.manchas
	campo.alvo = Vector2(200, 900)
	var a := campo.criar("abrigo", Vector2(1200, 500))
	a.ao_nascer()
	a.nasce = 0.0
	var m := campo.criar("comum", Vector2(1200, 700))
	m.nasce = 0.0
	var longe := campo.criar("comum", Vector2(400, 200))
	longe.nasce = 0.0
	var andar := func(segundos: float) -> void:
		for k in roundi(segundos / DT):
			for o: Mancha in campo.lista.duplicate():
				campo._molhar(o, DT)
				campo._mover(o, DT)
	var meia := a.meia
	andar.call(3.0)
	_confere("o abrigo guarda a pequena que está perto, e só ela", m.abrigo == a and longe.abrigo == null and a.p == Vector2(1200, 500))
	_confere("com ela dentro, cresce", a.meia > meia)
	var antes := m.hp
	campo.ferir(m, 1.0, 9)
	_confere("lá dentro ela não é ferida", m.hp == antes and not campo.alcancavel(m))
	a.hp = 0.0
	campo.ferir(a, 1.0, 9)
	_confere("ao estourar, solta a pequena atordoada", a.morta and m.abrigo == null and m.encalhe > 1.0 and campo.alcancavel(m))
	campo._limpar_mortas()
	andar.call(2.5)
	_confere("o atordoamento passa", m.encalhe <= 0.0 and m.v.length() > 10.0)
	a = campo.criar("abrigo", m.p)
	a.ao_nascer()
	a.nasce = 0.0
	andar.call(0.5)
	for k in 9:
		a.compasso(0)
	_confere("em paz por tempo demais, abre sozinho", a.morta and m.abrigo == null and m.fere)
	campo.passo(DT)
	_confere("e, já aberto, não guarda de novo as que soltou", a not in campo.lista and m.abrigo == null and not m.fechada and m.fere)
	_abrir("colo3")
	j._acordar_no()
	var c := campo.chefe
	c.nasce = 0.0
	campo.batida = 0.0
	campo.alvo = c.p + Vector2(250, 0)
	for k in 60:
		campo.alvo.x = c.p.x + 250.0 + (k % 2) * 30.0
		campo._mover(c, DT)
	_confere("com o cursor agitado, o nó de O Colo segue fechado", c.fechada)
	for k in 120:
		campo._mover(c, DT)
	_confere("com o cursor parado perto, ele abre", not c.fechada)
	campo.batida = 13.0
	campo._mover(c, DT)
	_confere("e depois se fecha", c.fechada)

func _pano() -> void:
	_abrir("colo1")
	_confere("só O Ateliê tem pano", not j.pano.ativo)
	_abrir("atelie3")
	var campo: Manchas = j.manchas
	var pano: Pano = j.pano
	var meio := Vector2(pano.centro, 500)
	campo.alvo = Vector2(meio.x, 900)
	_confere("o pano esconde o que está longe do pincel", pano.ativo and pano.esconde(meio) and not pano.esconde(campo.alvo + Vector2(20, 0)))
	_confere("e só o que está embaixo dele", not pano.esconde(Vector2(meio.x + pano.largura * 0.5 + 10.0, 500)))
	for k in 4:
		pano.compasso(0)
	for k in roundi(4.0 / DT):
		pano.passo(DT)
	_confere("depois de alguns compassos, muda de lugar", absf(pano.centro - meio.x) > 200.0)
	j._acordar_no()
	var c := campo.chefe
	c.nasce = 0.0
	var fora := 0
	for k in roundi(20.0 / DT):
		if k % 90 == 0:
			pano.compasso(0)
		pano.passo(DT)
		c.idade += DT
		campo._mover(c, DT)
		if k > 120 and not pano.cobre(c.p):
			fora += 1
	_confere("o nó de O Ateliê anda sob o pano", fora < 100, "%d quadros fora" % fora)
	c.hp = c.cheio * 0.4
	for k in roundi(4.0 / DT):
		pano.passo(DT)
	_confere("na segunda metade, o pano cobre metade da tela", is_equal_approx(pano.largura, 960.0))
	pano.cair()
	_confere("vencido o nó, o pano cai", not pano.ativo and not pano.esconde(c.p))

func _controle() -> void:
	_confere("alavanca solta não move o pincel", Controle.curva(Vector2(0.1, -0.1)) == Vector2.ZERO)
	_confere("alavanca no fim anda na velocidade cheia, também na diagonal", is_equal_approx(Controle.curva(Vector2(0, 1)).length(), 1.0)
		and is_equal_approx(Controle.curva(Vector2(1, 1)).length(), 1.0))
	_confere("meia alavanca é mais fina", Controle.curva(Vector2(0.5, 0)).x < 0.4 and Controle.curva(Vector2(0.5, 0)).x > 0.1)

func _balanco() -> void:
	j.prog.zerar()
	_abrir("quintal1")
	var m: Mancha = j.manchas.criar("balanco", Vector2(900, 620))
	m.ao_nascer()
	m.nasce = 0.0
	_confere("o balanço nasce embaixo do pino", m.p == Vector2(900, 620) and m.pino.x == 900.0)
	var embaixo := []
	var pontas := []
	for k in 16 * 60:                            # 16 batidas, 60 passos por batida
		j.manchas.batida = k / 60.0
		j.manchas._mover(m, 0.75 / 60.0)
		if k > 8 * 60 and k % 240 == 0:
			embaixo.append(absf(m.p.x - m.pino.x) < 30.0)
		if k > 8 * 60 and k % 240 == 120:
			pontas.append(m.v.length() < 40.0 and absf(m.p.x - m.pino.x) > 300.0)
	_confere("passa embaixo na batida forte e para nas pontas", embaixo == [true] and pontas == [true, true], "%s %s" % [embaixo, pontas])
	_abrir("quintal3")
	j._acordar_no()
	var c: Mancha = j.manchas.chefe
	c.nasce = 0.0
	var altos := []
	for vida: float in [1.0, 0.6, 0.3]:
		c.hp = c.cheio * vida
		for k in 6 * 60:
			c.mover(DT, Vector2.UP, 500.0)
		altos.append(absf(c.onde_bater().y))
	_confere("ferido, o nó de O Quintal balança mais alto", altos[0] > altos[1] and altos[1] > altos[2] and altos[2] < 240.0, str(altos))

func _no() -> void:
	j.prog.zerar()
	_abrir("praia2")
	j._acordar_no()
	var chefe: Mancha = j.manchas.chefe
	chefe.nasce = 0.0
	var verniz: Mancha = j.manchas.criar("verniz", chefe.p)
	verniz.nasce = 0.0
	verniz.cheio = 1e6
	j.manchas.ferir(verniz, 1e7, 0)
	_confere("a descarga do verniz não acaba com o nó", chefe.hp > chefe.cheio * 0.9, "resta %.2f" % (chefe.hp / chefe.cheio))
	for id: String in ["casamento", "berco", "praia2", "batizado2", "quintal3", "escola3", "baile3", "estacao4", "colo3", "atelie3"]:
		j.prog.zerar()
		_abrir(id)
		j._acordar_no()
		var c: Mancha = j.manchas.chefe
		c.nasce = 0.0
		c.fechada = false
		var alvo := c.par if c.par else c
		alvo.nasce = 0.0
		alvo.resguardo = 1.0
		j.manchas.ferir(alvo, c.cheio * 0.4, 0)
		_confere("o nó sofre em " + id, absf(c.hp / c.cheio - 0.6) < 0.001, "resta %.2f" % (c.hp / c.cheio))
		j.prog.ficha().no = true
		j._encerrar()
		_abrir(id)
		c = j.manchas.chefe
		_confere("na run seguinte o nó volta com a vida cheia em " + id, c != null and c.hp == c.cheio)
		for m: Mancha in j.manchas.lista:
			m.nasce = 0.0
		c.fechada = false
		(c.par if c.par else c).resguardo = 1.0
		j.fase = j.RUN
		j.manchas.ferir(c.par if c.par else c, c.cheio, 0)
		_confere("o nó vencido fecha a tela em " + id, j.fase == j.FECHANDO)

## Pepita: toda onda traz tantas douradas quanto o nível do pote, sem mudar o tamanho da onda.
func _douradas() -> void:
	_abrir("praia1")
	var campo: Manchas = j.manchas
	for nivel in 6:
		campo.comecar()
		campo.pepita = nivel
		var certas := true
		for k in 6:
			campo._fila.clear()
			campo._proxima()
			certas = certas and campo._fila.filter(func(q: Array) -> bool: return q[2]).size() == nivel
		_confere("%d douradas em cada onda" % nivel, certas)
	campo.pepita = 0

## Quem dá mais trabalho rende mais: pelo tipo, pela onda e pela casca.
func _vale() -> void:
	_abrir("atelie3")
	var campo: Manchas = j.manchas
	var porte := func(tipo: String) -> float: return float(campo.regras.tipos[tipo].valor)
	var vida := func(tipo: String) -> float: return float(campo.regras.tipos[tipo].vida)
	var certo := true
	for a: String in ["comum", "farpa", "fila", "balanco", "verniz", "borrao", "mestre"]:
		for b: String in ["comum", "farpa", "fila", "balanco", "verniz", "borrao", "mestre"]:
			certo = certo and (vida.call(a) <= vida.call(b) or porte.call(a) >= porte.call(b))
	_confere("mais vida, mais pigmento", certo)
	campo.onda = 1
	var cedo := campo.criar("comum", Vector2(400, 400))
	campo.onda = 12
	var tarde := campo.criar("comum", Vector2(500, 400))
	_confere("a mesma mancha rende mais numa onda alta", cedo.vale() == cedo.valor and tarde.vale() > cedo.vale() * 1.5)
	tarde.ouro = true
	_confere("a dourada vale dez", is_equal_approx(tarde.vale(), 10.0 * tarde.valor * pow(tarde.cheio / tarde.normal, 0.3)))

## Colado na borda ou no canto, o pincel também é alcançado.
func _bordas() -> void:
	for lugar: Vector2 in [Vector2(0, 540), Vector2(1920, 540), Vector2(960, 0), Vector2(960, 1080), Vector2.ZERO, Vector2(1920, 0), Vector2(0, 1080), Vector2(1920, 1080)]:
		_abrir("berco")
		var campo: Manchas = j.manchas
		campo.alvo = lugar
		var m := campo.criar("comum", lugar.lerp(Vector2(960, 540), 0.4))
		m.nasce = 0.0
		var tocou := [false]
		var ouve := func(_m: Mancha) -> void: tocou[0] = true
		campo.tocou.connect(ouve)
		for k in 600:
			campo._mover(m, DT)
			campo._encostar(m)
		campo.tocou.disconnect(ouve)
		_confere("a mancha chega ao pincel em %s" % lugar, tocou[0])

## A maré reveza os quatro lados, e a beira concorda com o que está molhado.
func _lados_da_mare() -> void:
	_abrir("praia1")
	var m: Mare = j.mare
	var vistos := []
	m.preparar(m.d, Mare.BAIXO)
	for ciclo in 4:
		m.passo(ciclo * float(m.d.ciclo) + float(m.d.seca) + float(m.d.sobe) + 1.0, 1.0)
		vistos.append(m.lado)
		var p := Vector2(960, 540)
		p[m.eixo()] = m.beira(p, 2.0)
		var q := p
		q[m.eixo()] = m.beira(p, -2.0)
		_confere("maré do lado %d: molha para lá da beira, e só para lá" % m.lado, m.molha(p) and not m.molha(q))
		_confere("maré do lado %d: a borda de onde ela vem está na água" % m.lado, m.molha(Vector2(960, 540) + m.para() * Vector2(940, 530)))
	_confere("a maré vem dos quatro lados", vistos == [Mare.BAIXO, Mare.DIREITA, Mare.CIMA, Mare.ESQUERDA])

## A gota é de quem encosta: não espera a batida, não resiste e não seca na frente do pincel.
func _gotas() -> void:
	_abrir("atelie3")
	var campo: Manchas = j.manchas
	campo.onda = 20
	campo.alvo = Vector2(960, 540)
	j.solvente = 10.0
	j.licoes.etapa = Licoes.LIVRE
	var g := campo.criar("gota", Vector2(975, 540))
	campo._encostar(g)
	_confere("ainda nascendo, a gota não é colhida", not g.morta)
	g.nasce = 0.0
	campo._encostar(g)
	_confere("encostar colhe a gota e devolve solvente", g.morta and j.solvente > 10.0)
	g = campo.criar("gota", Vector2(1080, 540))
	g.nasce = 0.0
	campo.golpear(Vector2(1080, 540), 20.0, 1.0)
	_confere("o golpe mais fraco basta, em qualquer onda", g.morta)
	g = campo.criar("gota", Vector2(1100, 540))
	g.nasce = 0.0
	g.idade = 60.0
	campo._mover(g, DT)
	_confere("perto do pincel, ela não seca", not g.morta)
	g.p = Vector2(1700, 540)
	campo._mover(g, DT)
	_confere("longe dele, seca", g.morta)
	j.solvente = j.solvente_cheio
	g = campo.criar("gota", campo.alvo)
	g.nasce = 0.0
	campo._encostar(g)
	_confere("com o frasco cheio, não passa do cheio", g.morta and j.solvente == j.solvente_cheio)

## Acorda o nó da tela, já pronto para lutar.
func _chefe(id: String) -> Mancha:
	j.prog.zerar()
	_abrir(id)
	j._acordar_no()
	for m: Mancha in j.manchas.lista:
		m.nasce = 0.0
	return j.manchas.chefe

## Anda o campo sem ondas; `a_cada_passo` move o cursor ou observa.
func _luta(segundos: float, a_cada_passo := Callable()) -> void:
	var campo: Manchas = j.manchas
	campo.guiada = true
	for k in roundi(segundos / DT):
		var antes := floori(campo.batida)
		campo.batida += DT * 80.0 / 60.0
		if floori(campo.batida) != antes:
			campo.compasso(posmod(floori(campo.batida), 4))
		if a_cada_passo.is_valid():
			a_cada_passo.call()
		campo.passo(DT)

func _quantas(tipo: String) -> int:
	return j.manchas.lista.filter(func(m: Mancha) -> bool: return m.tipo == tipo and not m.morta).size()

## O golpe que só cada nó tem.
func _golpes_dos_nos() -> void:
	var campo: Manchas = j.manchas
	campo.alvo = Vector2(200, 950)
	var c := _chefe("casamento")
	var viu := { "mira": false, "tonta": false }
	_luta(16.0, func() -> void:
		viu.mira = viu.mira or c.mira != Vector2.ZERO
		viu.tonta = viu.tonta or (viu.mira and c.encalhe > 0.0))
	_confere("O Casamento: o nó mira, investe e fica tonto na borda", viu.mira and viu.tonta, str(viu))
	_luta(4.0)
	_confere("e volta a andar depois", c.encalhe > 0.0 or c.v.length() > 10.0)

	c = _chefe("berco")
	var hp := c.hp
	campo.ferir(c, 10.0, 9)
	_confere("O Berço: com as peças, o nó quase não sofre", _quantas("peca") == 3 and absf(hp - c.hp - 4.0) < 0.01, str(hp - c.hp))
	for m: Mancha in campo.lista.duplicate():
		if m.tipo == "peca":
			campo.ferir(m, 1e6, 9)
	_luta(0.1)
	hp = c.hp
	campo.ferir(c, 10.0, 9)
	_confere("sem elas, sofre o dano inteiro", _quantas("peca") == 0 and absf(hp - c.hp - 10.0) < 0.01)
	_luta(16.0)
	_confere("e o móbile se refaz", _quantas("peca") == 3 and c.resguardo < 1.0)

	c = _chefe("praia2")
	c.molhada = false
	for k in 3:
		c.compasso(1)
	_confere("A Praia: fora da água o nó deixa poças", _quantas("poca") == 1)
	var poca: Mancha = campo.lista.filter(func(m: Mancha) -> bool: return m.tipo == "poca")[0]
	poca.nasce = 0.0
	campo.alvo = poca.p + Vector2(20, 0)
	var dentro := campo.em_poca()
	campo.golpear(poca.p, 200.0, 1e6)
	campo.alvo = poca.p + Vector2(200, 0)
	_confere("a poça só pega quem está em cima e nada a estoura", dentro and not campo.em_poca() and not poca.morta)

	c = _chefe("batizado2")
	hp = c.hp
	campo.ferir(c.par, 100.0, 0)
	var apagada := hp - c.hp
	hp = c.hp
	campo.ferir(c, 100.0, 0)
	_confere("O Batizado: a metade acesa sofre muito mais", c.acesa and not c.par.acesa and hp - c.hp > apagada * 4.0, "%.0f e %.0f" % [hp - c.hp, apagada])
	c.compasso(0)
	c.compasso(0)
	_confere("e a vela troca de lado", c.par.acesa and not c.acesa and c.par.resguardo > c.resguardo)

	c = _chefe("quintal3")
	c.compasso(0)
	var xs := campo.lista.filter(func(m: Mancha) -> bool: return m.tipo == "folha").map(func(m: Mancha) -> float: return m.p.x)
	_confere("O Quintal: folhas caem com espaço para passar", xs.size() == 6 and xs[1] - xs[0] > 250.0)
	campo.alvo = Vector2(40, 1000)
	_luta(8.0)
	_confere("e somem embaixo", _quantas("folha") <= 24, str(_quantas("folha")))

	c = _chefe("escola3")
	campo.alvo = Vector2(300, 900)
	for k in 6:
		c.compasso(k % 4)
		campo.alvo.x += 150.0
	var borras := campo.lista.filter(func(m: Mancha) -> bool: return m.tipo == "borra")
	_confere("A Escola: a borra nasce onde o pincel esteve", borras.size() == 1 and borras[0].p == Vector2(450, 900) and borras[0].nasce > 0.0, str(borras.map(func(m: Mancha) -> Vector2: return m.p)))

	c = _chefe("baile3")
	campo.alvo = Vector2(40, 1000)
	_luta(1.5)
	var vultos := campo.lista.filter(func(m: Mancha) -> bool: return m.tipo == "vulto")
	_confere("O Baile: dois vultos dançam longe do nó", vultos.size() == 2 and vultos[0].p.distance_to(c.p) > 300.0)
	campo.ferir(vultos[0], 1e9, 9)
	_confere("o vulto estoura sem ferir o nó", vultos[0].morta and c.hp == c.cheio)
	_luta(14.0)
	_confere("e volta na troca de lugares", _quantas("vulto") == 2)

	c = _chefe("estacao4")
	campo.alvo = Vector2(40, 1000)
	c.hp = c.cheio * 0.6
	_luta(60.0)
	_confere("A Estação: quem embarca devolve vida, até o teto", c.hp > c.cheio * 0.61 and c.hp < c.cheio * 0.801, "%.2f" % (c.hp / c.cheio))

	c = _chefe("colo3")
	c.fechada = false
	c.disparar(6, "laco")
	var laco: Mancha = campo.lista[-1]
	var longe := 0.0
	for k in 60 * 8:
		laco.idade += DT
		laco.mover(DT, Vector2.UP, 900.0)
		laco.p += laco.v * DT
		longe = maxf(longe, laco.p.distance_to(c.p))
		if laco.morta:
			break
	_confere("O Colo: o pingo vai longe e volta", longe > 250.0 and laco.morta, "%.0f" % longe)

	c = _chefe("atelie3")
	var golpes := []
	for vida: float in [0.9, 0.6, 0.4]:
		c.hp = c.cheio * vida
		golpes.append(c.golpe())
	_confere("O Ateliê: cada quarto da vida usa outro golpe", golpes == [0, 1, 2], str(golpes))
