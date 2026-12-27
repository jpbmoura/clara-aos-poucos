extends Mancha
## Cópia do caminho do pincel, feita pelo nó de A Escola: nasce onde ele esteve há pouco, fere e some.
## tipos.borra.dura: segundos que ela fica.

func _init() -> void:
	cor = Manchas.GIZ
	inimiga = false
	ocupa = false
	empilha = true
	intocavel = true

func mover(_dt: float, _dir: Vector2, _dist: float) -> void:
	v = Vector2.ZERO
	var resta := float(campo.regras.tipos.borra.dura) - idade
	escala = clampf(resta * 2.0, 0.0, 1.0)
	morta = resta <= 0.0

func ao_tocar() -> void:
	morta = true
