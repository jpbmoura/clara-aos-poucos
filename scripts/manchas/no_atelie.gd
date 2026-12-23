extends "res://scripts/manchas/no.gd"
## O nó de O Ateliê, o último: anda escondido sob o pano (scripts/pano.gd) e vai com ele. O pano incha onde ele está
## quando ele atira. Na segunda metade da vida o pano cobre metade da tela e muda mais de lugar (GDD, "O nó").
## Números em dados/ondas.json, em tipos.no_atelie:
##   tiros    pingos por compasso: [primeira metade da vida, segunda]

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	var pano := campo.pano
	var folga := maxf(0.0, pano.largura * 0.5 - meia * 1.4)
	var quer := Vector2(pano.centro + sin(idade * 0.43) * folga, 560.0 + sin(idade * 0.71 + 1.0) * 300.0)
	var corre := veloz * (1.0 if pano.cobre(p) else 3.0)      # descoberto quando o pano muda de lugar, corre para baixo dele
	v = v.lerp(((quer - p) * 1.6).limit_length(corre), minf(1.0, dt * 4.0))

func compasso(tempo: int) -> void:
	if tempo == 0:
		disparar(int(campo.regras.tipos.no_atelie.tiros[0 if hp > cheio * 0.5 else 1]))
