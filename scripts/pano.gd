class_name Pano
extends ColorRect
## O pano de O Ateliê: pende sobre parte da tela, esconde as manchas que estão embaixo e muda de lugar no compasso.
## Em volta do pincel ele se levanta e mostra o que há ali. Não altera dano nem movimento: só o que se vê.
## Quando o nó acorda, o pano passa a cobri-lo, e na segunda metade da vida dele cobre metade da tela.
## PROPOSTA, sem aprovação de Jota. Números em dados/ondas.json, em pano:
##   largura   parte da tela coberta: [antes do nó, com o nó, na segunda metade da vida dele]
##   fica      compassos parado em cada lugar: [antes do nó e na primeira metade, na segunda]
##   veloz     quanto ele anda, em unidades por segundo
##   mostra    raio que o pincel levanta, em unidades do mundo

const T_CAI := 0.9             ## segundos até o pano terminar de cair

var campo: Manchas
var ativo := false
var centro := 960.0
var largura := 0.0             ## em unidades do mundo
var _d: Dictionary
var _vai := 960.0
var _compassos := 0
var _paradas := 0
var _caindo := 0.0
var _inchaco := 0.0            ## o volume do nó sob o pano, que cresce quando ele atira

func _init() -> void:
	size = Vector2(Parede.LARG, Parede.ALT) * Parede.LADO
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	material = ShaderMaterial.new()
	material.shader = load("res://scripts/pano.gdshader")
	visible = false

func preparar(tem: bool) -> void:
	ativo = tem
	visible = tem
	_caindo = 0.0
	_compassos = 0
	_paradas = 0
	if tem:
		_d = campo.regras.pano
		largura = size.x * float(_d.largura[0])
		_escolher()
		centro = _vai

## 0 sem nó, 1 com ele, 2 na segunda metade da vida dele.
func fase() -> int:
	if campo.chefe == null:
		return 0
	return 1 if campo.chefe.hp > campo.chefe.cheio * 0.5 else 2

## O próximo lugar fica longe do atual e não se repete em ciclo curto: a sequência anda pela razão áurea.
func _escolher() -> void:
	_paradas += 1
	_vai = lerpf(largura * 0.5, size.x - largura * 0.5, fmod(_paradas * 0.618, 1.0))

func compasso(tempo: int) -> void:
	if not ativo or tempo != 0:
		return
	_inchaco = 1.0
	_compassos += 1
	if _compassos >= int(_d.fica[1 if fase() == 2 else 0]):
		_compassos = 0
		_escolher()

func passo(dt: float) -> void:
	if not ativo:
		return
	largura = move_toward(largura, size.x * float(_d.largura[fase()]), dt * float(_d.veloz))
	centro = move_toward(centro, clampf(_vai, largura * 0.5, size.x - largura * 0.5), dt * float(_d.veloz))
	_inchaco *= exp(-1.6 * dt)

func cobre(p: Vector2) -> bool:
	return ativo and absf(p.x - centro) < largura * 0.5

## A mancha não está à vista: sob o pano e longe do pincel.
func esconde(p: Vector2) -> bool:
	return cobre(p) and p.distance_to(campo.alvo) > float(_d.mostra)

## O último nó caiu: o pano escorrega e descobre a pintura.
func cair() -> void:
	if ativo:
		ativo = false
		_caindo = T_CAI

func recolher() -> void:
	ativo = false
	visible = false

func _process(dt: float) -> void:
	if not visible:
		return
	if not ativo:
		_caindo -= dt
		if _caindo <= 0.0:
			visible = false
			return
	var m: ShaderMaterial = material
	m.set_shader_parameter("meio", centro)
	m.set_shader_parameter("largura", largura)
	m.set_shader_parameter("pincel", campo.alvo)
	m.set_shader_parameter("mostra", float(_d.mostra))
	m.set_shader_parameter("caiu", 0.0 if ativo else 1.0 - _caindo / T_CAI)
	m.set_shader_parameter("volume", campo.chefe.p if campo.chefe else Vector2(-999, -999))
	m.set_shader_parameter("inchaco", _inchaco)
