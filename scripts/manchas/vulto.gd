extends Mancha
## Falso nó de O Baile: igual ao verdadeiro, dança na mesma roda e não atira. Estoura, e volta na próxima troca (no_roda.gd).

var lugar := 0                 ## posto na roda, contado como o do nó

func _init() -> void:
	cor = Manchas.ANIL
	inimiga = false
	empilha = true
	anel = true
	livre = true

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	if espelho.morta:
		morta = true
		return
	v = ((espelho.na_roda(lugar) - p) / dt).limit_length(1200.0)

func ao_tocar() -> void:
	pass
