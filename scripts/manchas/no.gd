extends Mancha
## O nó, chefe do quadro. Atira na batida forte; na maré, fica no lugar dele e só cospe para o lado seco.

func _init() -> void:
	cor = Manchas.ANIL
	empilha = true
	firme = true
	anel = true
	folga_agua = -1.0
	tempo_encalhe = 0.0

func mover(dt: float, dir: Vector2, _dist: float) -> void:
	if campo.mare.ativa():
		# fica na parte que a água cobre
		var casa := campo.casa_no
		v = v.lerp(Vector2(sin(idade * 0.55) * 210.0, (casa.y - p.y) * 1.2 + sin(idade * 1.1) * 40.0), minf(1.0, dt * 2.0))
		v.x += (casa.x - p.x) * 0.25 * dt
	else:
		v = (v + dir * 26.0 * dt).normalized() * veloz

func compasso(tempo: int) -> void:
	if tempo != 0:
		return
	var ferido := hp <= cheio * 0.5
	disparar(10 if ferido else 6)
	if ferido and "verniz" in campo.tipos and not campo.mare.ativa():
		_chamar()

## O Berço: na segunda metade da vida, chama um verniz por compasso para perto dele, até três por vez.
func _chamar() -> void:
	if campo.lista.filter(func(m: Mancha) -> bool: return m.tipo == "verniz").size() < 3:
		campo.criar("verniz", (p + Vector2.from_angle(randf() * TAU) * 260.0).clamp(Manchas.TELA.position, Manchas.TELA.end))

func disparar(n: int) -> void:
	var ini := randf() * TAU
	var volta := TAU
	if molhada:
		n = 5
		ini = -PI * 0.83 if campo.mare.lado == Mare.BAIXO else PI * 0.17
		volta = PI * 0.82
	for k in n:
		var g := campo.criar("pingo", p)
		g.nasce = 0.0
		g.v = Vector2.from_angle(ini + volta * k / n) * g.veloz

func ao_tocar() -> void:
	pass

func sofrer(dano: float) -> float:
	return dano * campo.contra_no
