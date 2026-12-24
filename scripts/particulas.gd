class_name Particulas
extends MultiMeshInstance2D
## Quadradinhos com brilho. Parte deles curva até o contador de pigmento.

signal chegou

const LIMITE := 1800
var teto := LIMITE
var alvo := Vector2(1800, 60)
var vivas := 0
var parte := 1.0               ## quantas das pedidas aparecem, de 0 a 1: a opção "Partículas"
var _acaso := RandomNumberGenerator.new()      ## à parte, para não mexer nos sorteios do jogo

var _p := PackedVector2Array()
var _v := PackedVector2Array()
var _cor := PackedColorArray()
var _idade := PackedFloat32Array()
var _dura := PackedFloat32Array()
var _tam := PackedFloat32Array()
var _ima := PackedByteArray()
var _buf := PackedFloat32Array()

func _init() -> void:
	_p.resize(LIMITE); _v.resize(LIMITE); _cor.resize(LIMITE); _idade.resize(LIMITE)
	_dura.resize(LIMITE); _tam.resize(LIMITE); _ima.resize(LIMITE)
	_buf.resize(LIMITE * 12)
	var malha := QuadMesh.new()
	malha.size = Vector2.ONE
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.use_colors = true
	multimesh.mesh = malha
	multimesh.instance_count = LIMITE
	multimesh.visible_instance_count = 0
	var s := Shader.new()
	s.code = """shader_type canvas_item;
render_mode blend_premul_alpha, unshaded;
// miolo opaco e, em volta, um halo que só soma luz. O quadro é 5x o miolo.
void fragment() {
	vec2 p = abs(UV - 0.5) * 5.0;
	float m = max(p.x, p.y);
	float w = fwidth(p.x);
	float miolo = 1.0 - smoothstep(0.5 - w, 0.5 + w, m);
	float d = length(p) / 2.5;
	float halo = pow(max(1.0 - d, 0.0), 2.2) * 0.26;
	vec4 c = COLOR;
	COLOR = vec4(c.rgb * (miolo + halo * (1.0 - miolo)) * c.a, miolo * c.a);
}"""
	material = ShaderMaterial.new()
	material.shader = s

func soltar(pos: Vector2, vel: Vector2, cor: Color, tam: float, dura: float, ima: bool) -> void:
	if vivas >= teto or (parte < 1.0 and _acaso.randf() >= parte):
		return
	var i := vivas
	vivas += 1
	_p[i] = pos; _v[i] = vel; _cor[i] = cor; _tam[i] = tam
	_idade[i] = 0.0; _dura[i] = dura; _ima[i] = 1 if ima else 0

func limpar() -> void:
	vivas = 0

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	var arrasto := exp(-2.6 * dt)
	var i := 0
	while i < vivas:
		var t := _idade[i] + dt
		var p := _p[i]
		var v := _v[i]
		var fim := t >= _dura[i]
		var esc := 1.0
		if _ima[i] == 1 and t > 0.28:
			var falta := alvo - p
			var d := falta.length()
			var k := t - 0.28
			v = v.lerp(falta / maxf(d, 1.0) * (500.0 + 3400.0 * k), minf(1.0, dt * (3.0 + 16.0 * k)))
			if d < 46.0:
				fim = true
				chegou.emit()
			else:
				fim = t > 3.0
		else:
			v *= arrasto
			v.y += 520.0 * dt
			if _ima[i] == 0:
				esc = minf(1.0, (_dura[i] - t) / _dura[i] * 1.8)
		if fim:
			vivas -= 1
			var u := vivas
			_p[i] = _p[u]; _v[i] = _v[u]; _cor[i] = _cor[u]; _idade[i] = _idade[u]
			_dura[i] = _dura[u]; _tam[i] = _tam[u]; _ima[i] = _ima[u]
			continue
		p += v * dt
		_p[i] = p; _v[i] = v; _idade[i] = t
		var s := _tam[i] * esc * 5.0
		var b := i * 12
		var c := _cor[i]
		_buf[b] = s
		_buf[b + 3] = p.x
		_buf[b + 5] = s
		_buf[b + 7] = p.y
		_buf[b + 8] = c.r
		_buf[b + 9] = c.g
		_buf[b + 10] = c.b
		_buf[b + 11] = 1.0
		i += 1
	if vivas > 0:
		multimesh.buffer = _buf
	multimesh.visible_instance_count = vivas
