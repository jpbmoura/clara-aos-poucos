extends Mancha
## Grande e lento. Ao estourar, solta três comuns.

func ao_estourar(_elo: int) -> void:
	for k in 3:
		var f := campo.criar("comum", p + Vector2.from_angle(TAU * k / 3.0 + giro) * 30.0)
		f.nasce = 0.15
		f.v = (f.p - p).normalized() * 380.0
