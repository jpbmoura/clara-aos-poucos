extends Mancha
## Vem da plataforma até a janela aberta do nó de A Estação. Se embarca com ele ali, devolve parte da vida dele
## (no_janela.gd). Não fere.

func _init() -> void:
	cor = Manchas.COBRE
	inimiga = false
	fere = false

func mover(dt: float, _dir: Vector2, _dist: float) -> void:
	var trem := campo.chefe
	if trem == null or trem.tipo != "no_janela":
		morta = true
		return
	var porta: Vector2 = trem.janela(trem.aberta).get_center()
	v = v.lerp((porta - p).normalized() * veloz, minf(1.0, dt * 4.0))
	if not trem.fechada and p.distance_to(trem.p) < trem.meia:
		trem.embarcar()
		morta = true
