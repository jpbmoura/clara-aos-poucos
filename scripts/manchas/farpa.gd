extends Mancha
## Mira na terceira batida e investe na primeira do compasso seguinte.

func mover(dt: float, dir: Vector2, _dist: float) -> void:
	v *= exp(-2.4 * dt)
	if v.length() < 60.0 and mira == Vector2.ZERO:
		v = v.lerp(dir * veloz, minf(1.0, dt * 2.0))

func compasso(tempo: int) -> void:
	if molhada or encalhe > 0.0:
		return
	if tempo == 2:
		mira = (campo.alvo - p).normalized()
		v = Vector2.ZERO
	elif tempo == 0 and mira != Vector2.ZERO:
		v = mira * 1500.0
		mira = Vector2.ZERO

func angulo() -> float:
	return (mira if mira != Vector2.ZERO else campo.alvo - p).angle() + PI / 4.0
