extends Mancha
## O nó, chefe do quadro: a base de todos. Atira na batida forte; na maré, fica no lugar dele e só cospe para o lado seco.
## O golpe que é só de cada um fica no arquivo dele; os que o último nó também usa (chover, copiar, projetil) ficam aqui.

const LEMBRA := 5              ## batidas do caminho do cursor que ficam guardadas para a cópia

var _caminho: Array[Vector2] = []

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
	disparar(6 if hp > cheio * 0.5 else 10)

func disparar(n: int, projetil := "pingo") -> void:
	var ini := randf() * TAU
	var volta := TAU
	if molhada:
		n = 5
		ini = (-campo.mare.para()).angle() - PI * 0.33
		volta = PI * 0.82
	for k in n:
		var g := campo.criar(projetil, p)
		g.nasce = 0.0
		g.v = Vector2.from_angle(ini + volta * k / n) * g.veloz

## n folhas em colunas espaçadas, com o começo sorteado: entre duas sempre passa o pincel.
func chover(n: int) -> void:
	var t := Manchas.TELA
	var passo := t.size.x / n
	var ini := randf() * passo
	for k in n:
		campo.criar("folha", Vector2(t.position.x + ini + passo * k, t.position.y)).nasce = 1.2

## Guarda onde o cursor está. Chamar a cada batida.
func lembrar() -> void:
	_caminho.append(campo.alvo)
	if _caminho.size() > LEMBRA:
		_caminho.pop_front()

## Uma borra onde o cursor estava há algumas batidas.
func copiar() -> void:
	if _caminho.size() == LEMBRA:
		campo.criar("borra", _caminho[0]).nasce = 0.8

func ao_tocar() -> void:
	pass

func sofrer(dano: float) -> float:
	return dano * campo.contra_no * resguardo
