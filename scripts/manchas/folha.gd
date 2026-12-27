extends "res://scripts/manchas/pingo.gd"
## Folha que o nó de O Quintal derruba do galho: aparece no alto, espera, e cai balançando.

func _init() -> void:
	super()
	cor = Manchas.VERDE
	intocavel = true               # senão as ferramentas dos quadros altos limpam o ar e não há do que desviar

func mover(dt: float, dir: Vector2, dist: float) -> void:
	super(dt, dir, dist)
	v = Vector2(sin(idade * 3.0 + vgiro) * 90.0, veloz)
