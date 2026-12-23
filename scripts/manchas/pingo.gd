extends Mancha
## Tiro do nó: segue reto e some ao sair da tela ou ao encostar no cursor.

func _init() -> void:
	cor = Manchas.ANIL
	inimiga = false
	ocupa = false
	empilha = true

func mover(_dt: float, _dir: Vector2, _dist: float) -> void:
	if not Manchas.TELA.grow(80).has_point(p):
		morta = true

func ao_tocar() -> void:
	morta = true
