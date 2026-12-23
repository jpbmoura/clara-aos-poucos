class_name Direcional
extends RefCounted
## Alavanca esquerda e direcional do controle nos menus. A alavanca manda um evento a cada tremida; aqui cada empurrão
## vira um passo só, e segurar repete, como numa tecla.

const EMPURROU := 0.6
const SOLTOU := 0.35
const ESPERA := 0.42           ## segundos segurando até começar a repetir
const REPETE := 0.11
const TECLAS := { Vector2i.LEFT: KEY_LEFT, Vector2i.RIGHT: KEY_RIGHT, Vector2i.UP: KEY_UP, Vector2i.DOWN: KEY_DOWN }
const BOTOES := { JOY_BUTTON_DPAD_LEFT: Vector2i.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2i.RIGHT, JOY_BUTTON_DPAD_UP: Vector2i.UP, JOY_BUTTON_DPAD_DOWN: Vector2i.DOWN }

static var no_controle := false        ## o último movimento foi do controle, e não do mouse
static var _qual := 0                  ## controle usado por último
static var _levado_ate := 0            ## até este instante, o movimento do mouse veio da alavanca

var cursor_livre := false              ## na bancada a alavanca leva o cursor, e só o direcional anda em passos
var _eixo := Vector2.ZERO
var _dir := Vector2i.ZERO
var _falta := 0.0

## O Godot não liga os botões do controle às ações de menu por conta própria.
static func ligar_botoes() -> void:
	var pares := { "ui_accept": JOY_BUTTON_A, "ui_cancel": JOY_BUTTON_B, "ui_left": JOY_BUTTON_DPAD_LEFT, "ui_right": JOY_BUTTON_DPAD_RIGHT, "ui_up": JOY_BUTTON_DPAD_UP, "ui_down": JOY_BUTTON_DPAD_DOWN }
	for acao: String in pares:
		var ev := InputEventJoypadButton.new()
		ev.device = -1                         # qualquer controle
		ev.button_index = pares[acao]
		if not InputMap.action_has_event(acao, ev):
			InputMap.action_add_event(acao, ev)

static func anotar(ev: InputEvent) -> void:
	if ev is InputEventJoypadButton or (ev is InputEventJoypadMotion and absf(ev.axis_value) > SOLTOU):
		no_controle = true
		_qual = ev.device
	elif ev is InputEventMouseButton or (ev is InputEventMouseMotion and Time.get_ticks_msec() > _levado_ate and not ev.relative.is_zero_approx()):
		no_controle = false

## Leva o cursor do mouse até p, sem contar como mouse.
static func levar(janela: Viewport, p: Vector2) -> void:
	_levado_ate = Time.get_ticks_msec() + 80
	janela.warp_mouse(p)

## Os controles da Sony têm outros nomes nos botões.
static func da_sony() -> bool:
	var nome := Input.get_joy_name(_qual).to_lower()
	return nome.contains("ps4") or nome.contains("ps5") or nome.contains("dualsense") or nome.contains("dualshock") or nome.contains("sony")

static func vibrar(forca: float, segundos: float) -> void:
	if no_controle and Opcoes.vibracao:
		Input.start_joy_vibration(_qual, forca * 0.6, forca, segundos)

## Devolve o evento que a tela deve receber, ou null se este não muda nada.
func ler(ev: InputEvent) -> InputEvent:
	if ev is InputEventJoypadButton and BOTOES.has(ev.button_index):
		_segurar(BOTOES[ev.button_index] if ev.pressed else Vector2i.ZERO)
		return ev
	if not ev is InputEventJoypadMotion:
		return ev
	if cursor_livre or ev.axis > JOY_AXIS_LEFT_Y:
		return null
	_eixo[ev.axis] = ev.axis_value
	var limite := EMPURROU if _dir == Vector2i.ZERO else SOLTOU
	var forte := _eixo.abs().max_axis_index()
	var nova := Vector2i.ZERO
	if absf(_eixo[forte]) > limite:
		nova[forte] = int(signf(_eixo[forte]))
	if nova == _dir:
		return null
	_segurar(nova)
	return _tecla(false) if nova != Vector2i.ZERO else null

## Chamar a cada quadro. Devolve o passo repetido, quando é hora.
func repetir(dt: float) -> InputEvent:
	if _dir == Vector2i.ZERO:
		return null
	_falta -= dt
	if _falta > 0.0:
		return null
	_falta = REPETE
	return _tecla(true)

func parar() -> void:
	_eixo = Vector2.ZERO
	_segurar(Vector2i.ZERO)

func _segurar(d: Vector2i) -> void:
	_dir = d
	_falta = ESPERA

func _tecla(eco: bool) -> InputEventKey:
	var t := InputEventKey.new()
	t.keycode = TECLAS[_dir]
	t.pressed = true
	t.echo = eco
	return t
