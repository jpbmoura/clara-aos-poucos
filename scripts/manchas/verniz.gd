extends Mancha
## Ao estourar, a descarga atinge todas em volta.

const ALCANCE := 230.0

func _init() -> void:
	cor = Manchas.ACIDO

func ao_estourar(elo: int) -> void:
	for o in campo.lista.duplicate():
		if not o.morta and o.nasce <= 0.0 and not o.molhada and o.p.distance_to(p) < ALCANCE:
			campo.raio(p, o.p)
			campo.ferir(o, campo.descarga(o, cheio * 0.9), elo)
