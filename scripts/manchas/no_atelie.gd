extends "res://scripts/manchas/no.gd"
## O nó de O Ateliê, o último: anda escondido sob o pano (scripts/pano.gd) e vai com ele. O pano incha onde ele está
## quando ele atira. Na segunda metade da vida o pano cobre metade da tela e muda mais de lugar (GDD, "O nó").
## Guarda as tintas dos outros quadros: a cada quarto da vida usa o golpe de outro nó, e no fim os três, um por compasso.
## Números em dados/ondas.json, em tipos.no_atelie:
##   tiros    pingos por compasso: [primeira metade da vida, segunda]
##   folhas   quantas caem quando chove

enum { FOLHAS, COPIA, LACOS }

var _compassos := 0

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	var pano := campo.pano
	var folga := maxf(0.0, pano.largura * 0.5 - meia * 1.4)
	var quer := Vector2(pano.centro + sin(idade * 0.43) * folga, 560.0 + sin(idade * 0.71 + 1.0) * 300.0)
	var corre := veloz * (1.0 if pano.cobre(p) else 3.0)      # descoberto quando o pano muda de lugar, corre para baixo dele
	v = v.lerp(((quer - p) * 1.6).limit_length(corre), minf(1.0, dt * 4.0))

func compasso(tempo: int) -> void:
	lembrar()
	var d: Dictionary = campo.regras.tipos.no_atelie
	if tempo == 0:
		_compassos += 1
	var g := golpe()
	if g == COPIA and tempo % 2 == 1:
		copiar()
	if tempo == 2 and g == FOLHAS:
		chover(int(d.folhas))
	if tempo == 0:
		disparar(int(d.tiros[0 if hp > cheio * 0.5 else 1]), "laco" if g == LACOS else "pingo")

## O golpe emprestado da vez.
func golpe() -> int:
	var quarto := int((1.0 - hp / cheio) * 4.0)
	return quarto if quarto < 3 else _compassos % 3
