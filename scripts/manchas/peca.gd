extends Mancha
## Peça do móbile de O Berço: gira em volta do nó, presa por um fio, e o protege enquanto existir (no_mobile.gd).

var dono: Mancha
var lugar := 0.0               ## ângulo dela na roda

func _init() -> void:
	cor = Manchas.OURO.lerp(Manchas.GIZ, 0.6)
	inimiga = false
	empilha = true
	livre = true

func onde() -> Vector2:
	var d: Dictionary = campo.regras.tipos.no_mobile
	return dono.p + Vector2.from_angle(lugar + campo.batida * float(d.volta)) * float(d.raio)

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	if dono.morta:
		morta = true
		return
	pino = dono.p
	v = ((onde() - p) / dt).limit_length(1400.0)

func ao_tocar() -> void:
	pass
