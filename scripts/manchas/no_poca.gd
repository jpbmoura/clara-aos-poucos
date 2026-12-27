extends "res://scripts/manchas/no.gd"
## O nó de A Praia: deixa poças por onde passa, e pisar nelas gasta solvente como a maré. Anda dentro da água e
## só escorre quando está fora dela. Números em dados/ondas.json, em tipos.no_poca:
##   cada   batidas entre uma poça e outra: [primeira metade da vida, segunda]

var _batidas := 0

func compasso(tempo: int) -> void:
	super(tempo)
	if molhada:
		return
	_batidas += 1
	if _batidas >= int(campo.regras.tipos.no_poca.cada[0 if hp > cheio * 0.5 else 1]):
		_batidas = 0
		campo.criar("poca", p).nasce = 0.5
