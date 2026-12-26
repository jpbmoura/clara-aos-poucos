extends "res://scripts/manchas/no.gd"
## O nó de O Batizado: duas metades ligadas por um fio, com uma vida só. Atiram uma de cada vez.
## Na segunda metade da vida o fio encurta (GDD, "O nó"). Uma vela passa de uma metade para a outra: a acesa sofre mais,
## a apagada quase nada. Números em dados/ondas.json, em tipos.no_par:
##   fio      comprimento: [primeira metade da vida, segunda]
##   troca    compassos com a vela em cada metade
##   acesa    quanto do dano a metade acesa sofre
##   apagada  e a outra

var metade := false            ## a segunda metade: o dano nela vai para a primeira, que é o chefe
var acesa := true              ## a vela está nela; o desenho também usa
var _repasse := false          ## o dano que chega veio da outra metade, já contado
var _compassos := 0

func ao_nascer() -> void:
	if metade:
		return
	par = campo.criar(tipo, p)
	par.par = self
	par.metade = true
	par.acesa = false
	par.resguardo = float(campo.regras.tipos.no_par.apagada)
	resguardo = float(campo.regras.tipos.no_par.acesa)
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
	if metade or tempo != 0:
		return
	_compassos += 1
	if _compassos >= int(campo.regras.tipos.no_par.troca):
		_compassos = 0
		for m: Mancha in [self, par]:
			m.acesa = not m.acesa
			m.resguardo = float(campo.regras.tipos.no_par["acesa" if m.acesa else "apagada"])

func sofrer(dano: float) -> float:
	if not metade:
		return dano * campo.contra_no * (1.0 if _repasse else resguardo)
	if not par.morta:
		par._repasse = true
		campo.ferir(par, dano * resguardo, 9)
		par._repasse = false
	return 0.0

func onde_bater() -> Vector2:
	return p if acesa else par.p
