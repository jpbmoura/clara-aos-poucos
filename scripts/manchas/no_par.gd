extends "res://scripts/manchas/no.gd"
## O nó de O Batizado: duas metades ligadas por um fio, com uma vida só. Atiram uma de cada vez.
## Na segunda metade da vida o fio encurta (GDD, "O nó"). Comprimentos em dados/ondas.json, em tipos.no_par.fio.

var metade := false            ## a segunda metade: o dano nela vai para a primeira, que é o chefe

func ao_nascer() -> void:
	if metade:
		return
	par = campo.criar(tipo, p)
	par.par = self
	par.metade = true
	par.inimiga = false
	par.nasce = nasce
	par.vgiro = -vgiro
	par.v = -v
	var fio: float = campo.regras.tipos.no_par.fio[0]
	p.x -= fio * 0.25
	par.p.x += fio * 0.25

func mover(dt: float, dir: Vector2, dist: float) -> void:
	super(dt, dir, dist)
	if metade:
		hp = par.hp                    # as duas mostram a mesma vida
		cheio = par.cheio
	var fio: Array = campo.regras.tipos.no_par.fio
	esticar(fio[0] if hp > cheio * 0.5 else fio[1], dt, 3.0)

func compasso(tempo: int) -> void:
	if tempo == (2 if metade else 0):
		disparar(4 if hp > cheio * 0.5 else 6)

func sofrer(dano: float) -> float:
	if not metade:
		return super(dano)
	if not par.morta:
		campo.ferir(par, dano, 9)
	return 0.0
