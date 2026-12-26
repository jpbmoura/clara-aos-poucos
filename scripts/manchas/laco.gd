extends "res://scripts/manchas/pingo.gd"
## Tiro do nó de O Colo: vai, para e volta para quem o atirou. tipos.laco.ida: segundos até dar a volta.

func _init() -> void:
	super()
	cor = Manchas.SALMAO
	intocavel = true               # como a folha: o pincel desvia, não apaga

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	var ida := float(campo.regras.tipos.laco.ida)
	if idade < ida:
		v = v.normalized() * veloz * maxf(0.05, 1.0 - idade / ida)
		return
	var dono := campo.chefe
	if dono == null or p.distance_to(dono.p) < dono.meia * 0.6:
		morta = true
		return
	v = (dono.p - p).normalized() * minf(veloz, v.length() + veloz * dt)
