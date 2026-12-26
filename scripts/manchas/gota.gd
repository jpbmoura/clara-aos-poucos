extends Mancha
## Não ataca: foge devagar e devolve solvente. Basta encostar ou um golpe; sem isso, pisca e seca.

func _init() -> void:
	cor = Manchas.AGUA
	inimiga = false
	fere = false
	fragil = true
	validade = 9.0
	validade_agua = 12.0

func mover(dt: float, dir: Vector2, dist: float) -> void:
	var fuga := -dir if dist < 360.0 else Vector2.from_angle(idade * 0.9 + vgiro * 4.0)
	v = v.lerp(fuga * veloz, minf(1.0, dt * 3.0))
