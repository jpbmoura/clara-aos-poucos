shader_type canvas_item;
// Desenha os 5.184 blocos de uma vez. O estado de cada bloco vem de uma textura 96x54.
// estado: r = demãos de cal por cima do azul, g = camada (0 sujeira, 1 falsa, 2 verdadeira), b = hora do golpe, a = hora da revelação
uniform sampler2D estado : filter_nearest, repeat_disable;
uniform sampler2D falsa : source_color, filter_nearest, repeat_disable;
uniform sampler2D verdadeira : source_color, filter_nearest, repeat_disable;
uniform float demaos = 1.0;                     // demãos de azul neste quadro
uniform vec3 cor_cal : source_color = vec3(0.525, 0.682, 0.816);   // Parede.COR_CAL
uniform vec3 sujeira = vec3(0.09, 0.09, 0.10);
uniform float recuo = 0.0;                      // 0..1: a pintura escurece durante a run para as manchas aparecerem
uniform float seco = 0.0;                       // 0..1: o solvente acabando escurece a borda
uniform float agora = 0.0;
uniform vec2 luz = vec2(48.0, 27.0);
uniform float pulso = 0.0;
uniform vec3 choque = vec3(0.0, 0.0, -10.0);   // x, y, hora
uniform float choque_forca = 1.0;
uniform vec3 onda = vec3(0.0, 0.0, -100.0);     // x, y, raio
uniform float aberto = 0.0;                     // 1 = mural pronto, sem frestas
uniform float efeito = 1.0;                     // a opção "Clarões": 0 a 1
const vec2 GRADE = vec2(96.0, 54.0);

float acaso(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

// alfa do azul no meio do bloco: 0 = sem tinta, 0,8 = nó. A pintura pode ter mais pixels que blocos.
float alfa(ivec2 c) { return textureLod(falsa, (vec2(c) + 0.5) / GRADE, 0.0).a; }

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(acaso(i), acaso(i + vec2(1.0, 0.0)), f.x), mix(acaso(i + vec2(0.0, 1.0)), acaso(i + vec2(1.0, 1.0)), f.x), f.y);
}

// cal lisa com marcas de broxa, na grade de 3x3 pixels por bloco: faixas compridas, ora deitadas, ora em pé
vec3 cal(vec2 uv) {
	vec2 p = floor(uv * GRADE * 3.0);
	bool deitada = ruido(p / 44.0) > 0.45;
	vec2 q = deitada ? p : p.yx;
	float risco = ruido(vec2(q.x / 26.0, q.y / 1.6)) * 0.6 + ruido(vec2(q.x / 60.0, q.y / 7.0)) * 0.4;
	float tom = floor(risco * 5.0) / 4.0 - 0.5;      // poucos tons, como no resto da pintura
	return cor_cal * (1.0 + 0.24 * tom);
}

vec3 cor_da_camada(int camada, ivec2 c, vec2 uv) {
	if (camada <= 0) return sujeira + 0.035 * acaso(vec2(c));
	if (camada == 1 && alfa(c) > 0.5) return textureLod(falsa, uv, 0.0).rgb;
	return textureLod(verdadeira, uv, 0.0).rgb;
}

void fragment() {
	vec2 g = UV * GRADE;
	vec2 centro = floor(g) + 0.5;
	ivec2 c = ivec2(clamp(floor(g), vec2(0.0), GRADE - 1.0));
	vec4 e = texelFetch(estado, c, 0);
	int camada = int(e.g + 0.5);
	float vida = 1.0;
	float grossa = e.r;
	float dt_golpe = max(agora - e.b, 0.0);
	float dt_rev = agora - e.a;
	if (dt_rev < 0.0) {
		vida = 0.35;
		if (camada == 1 && grossa + 1.5 < demaos && alfa(c) > 0.9) {
			grossa += 1.0;                      // saiu só uma demão
		} else {
			camada -= 1;
			grossa = 0.0;
			if (camada == 1 && alfa(c) < 0.5) camada = 0;
		}
	}   // a quebra corre do centro para fora

	vec2 p = g - centro;
	vec2 dir = centro - choque.xy;
	float dist = length(dir);
	float dt = agora - choque.z;
	float anel = exp(-pow((dist - 5.0 - dt * 42.0) / 2.2, 2.0)) * exp(-dt * 6.5) * choque_forca * efeito;
	p -= normalize(dir + 0.001) * anel * 0.16;

	float b_golpe = exp(-dt_golpe * 9.0);
	float b_rev = dt_rev >= 0.0 ? exp(-dt_rev * 5.0) : 0.0;
	float cheio = camada == 0 ? 0.80 : 0.93;
	float tam = mix(0.34, cheio, vida) * (1.0 - 0.20 * b_golpe);
	if (dt_rev >= 0.0 && dt_rev < 1.0 && camada > 0) tam *= 1.0 - exp(-dt_rev * 9.0) * cos(dt_rev * 20.0);
	if (camada == 2) tam = mix(tam, 1.08, smoothstep(0.9, 2.0, dt_rev) * smoothstep(0.9, 1.0, vida));   // limpo há um tempo: a fresta fecha e o quadro aparece inteiro
	tam = mix(tam, 1.08, aberto);
	vec2 q = abs(p) - tam * 0.5;
	float w = fwidth(g.x);
	float bloco = 1.0 - smoothstep(-w * 0.5, w * 0.5, max(q.x, q.y));

	float dl = distance(centro, luz);
	float L = exp(-dl * dl / 95.0) * (0.55 + 0.45 * pulso);
	vec3 cor = cor_da_camada(camada, c, UV);
	if (camada == 1 && grossa > 0.5) cor = mix(cor, cal(UV), 0.92 * grossa / max(demaos - 1.0, 1.0));
	if (camada == 0) {
		cor += vec3(0.16, 0.145, 0.12) * L + vec3(0.05) * anel;
	} else {
		cor *= 0.88 + 0.34 * L + 0.05 * pulso + 0.10 * aberto;
		cor += cor * anel * 0.55;
	}
	float clarao = camada == 0 ? b_golpe * 0.10 : b_golpe * 0.22 + b_rev * 0.42;
	if (camada == 1 && alfa(c) < 0.9) {      // nó: tinta grossa
		float trama = mod(float(c.x + c.y), 2.0);
		cor = cor * (0.62 + 0.14 * trama) + vec3(0.0, 0.012, 0.03) + vec3(0.05, 0.09, 0.14) * b_golpe;
	}
	if (camada > 0) cor = mix(cor, vec3(dot(cor, vec3(0.3, 0.59, 0.11))), 0.25 * recuo) * (1.0 - recuo * (0.62 - 0.30 * L));
	cor = mix(cor, vec3(1.0), clarao * mix(0.1, 1.0, efeito));

	// o que está por baixo aparece, fraco, quando o bloco encolhe
	vec3 fundo = vec3(0.030, 0.030, 0.037);
	if (camada < 2 && !(camada == 1 && alfa(c) < 0.9)) fundo += cor_da_camada(camada + 1, c, UV) * (1.0 - vida) * 0.30;

	vec3 f = mix(fundo, cor, bloco);
	float ro = distance(centro, onda.xy) - onda.z;
	f += (cor * 0.9 + 0.12) * exp(-ro * ro / 14.0) * bloco * efeito;
	float borda = max(abs(centro.x / GRADE.x - 0.5), abs(centro.y / GRADE.y - 0.5)) * 2.0;
	f *= 1.0 - seco * 0.85 * smoothstep(1.05 - seco * 0.75, 1.15, borda + 0.12 * acaso(centro));
	COLOR = vec4(f, 1.0);
}
