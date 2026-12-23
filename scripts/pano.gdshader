shader_type canvas_item;
// Pano de linho em pixels do mesmo tamanho dos da pintura, com as cores do pano que cobre o cavalete em arte/atelie3_falsa.png.

uniform vec2 tamanho = vec2(1920.0, 1080.0);
uniform float meio = 960.0;
uniform float largura = 600.0;
uniform vec2 pincel = vec2(0.0);
uniform float mostra = 230.0;
uniform float caiu = 0.0;
uniform vec2 volume = vec2(-999.0);
uniform float inchaco = 0.0;

const float PIXEL = 20.0 / 3.0;

float bayer2(vec2 a) { a = floor(a); return fract(a.x / 2.0 + a.y * a.y * 0.75); }
float bayer(vec2 a) { return bayer2(0.25 * a) * 0.0625 + bayer2(0.5 * a) * 0.25 + bayer2(a); }

void fragment() {
	vec2 q = floor(UV * tamanho / PIXEL);
	vec2 p = (q + 0.5) * PIXEL;
	float grao = bayer(q);
	p.y -= caiu * caiu * 1200.0;
	float x = (p.x - meio) / largura + 0.5;
	float vento = sin(TIME * 0.7 + p.y * 0.004) * 0.6 * (p.y / tamanho.y);
	float dobra = sin(p.x * 0.031 + vento) * 0.55 + sin(p.x * 0.077 + 1.7 + vento * 1.6) * 0.3 + sin(p.x * 0.013 + 4.0) * 0.25;
	float barra = 1035.0 + sin(p.x * 0.031 + vento) * 16.0;
	float beira = sin(p.y * 0.012 + TIME * 0.6) * 5.0 / largura;
	if (x < beira || x > 1.0 - beira || p.y > barra || p.y < 0.0) {
		discard;
	}
	// o que o pincel levanta: some no centro e volta pontilhado na beirada
	if (caiu <= 0.0 && distance(p, pincel) < mostra - grao * 46.0) {
		discard;
	}
	float luz = 0.56 + dobra * 0.34 + (grao - 0.5) * 0.12;
	vec2 v = (p - volume) / 120.0;
	float bojo = exp(-dot(v, v)) * (0.25 + 0.75 * inchaco);
	luz += bojo * (0.55 - v.y * 0.5);
	luz -= smoothstep(barra - 30.0, barra, p.y) * 0.3;
	luz -= (1.0 - smoothstep(0.0, 0.02, min(x, 1.0 - x))) * 0.35;
	vec3 cor = vec3(0.122, 0.227, 0.337);
	if (luz > 0.22) cor = vec3(0.184, 0.322, 0.463);
	if (luz > 0.45) cor = vec3(0.278, 0.443, 0.600);
	if (luz > 0.72) cor = vec3(0.404, 0.573, 0.718);
	if (luz > 1.0) cor = vec3(0.604, 0.749, 0.859);
	COLOR = vec4(cor, 1.0);
}
