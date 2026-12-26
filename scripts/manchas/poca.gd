extends Mancha
## Poça que o nó de A Praia deixa: não fere, mas gasta o solvente de quem está em cima (Manchas.em_poca). Seca sozinha.
## tipos.poca.dura: segundos até secar.

func _init() -> void:
	cor = Manchas.AGUA
	inimiga = false
	ocupa = false
	fere = false
	empilha = true
	intocavel = true

func mover(_dt: float, _dir: Vector2, _dist: float) -> void:
	v = Vector2.ZERO
	var resta := float(campo.regras.tipos.poca.dura) - idade
	escala = clampf(resta, 0.0, 1.0)
	morta = resta <= 0.0
