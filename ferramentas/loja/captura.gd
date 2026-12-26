extends SceneTree
## Filma e fotografa o jogo de verdade para a página da Steam. O jogador automático joga; aqui só se escolhe
## o quadro, a árvore e quanto já está limpo. Ver ferramentas/loja/LEIAME.md.
## Uso: godot --path . --write-movie saida/x.avi --fixed-fps 60 -s res://ferramentas/loja/captura.gd -- --demo --cena=praia [--dura=9] [--fotos=pasta] [--idioma=en]
## A música sai muda: o trailer põe uma só por cima, e cada linha MARCA diz em que quadro do vídeo cai um compasso.

const CENAS := {
	# tela: posição em dados/quadros.json; arvore: atalho de onde partem os níveis; azul e cor: raio do que já foi limpo, em blocos
	"casamento": { "onda": 2, "tela": 0, "niveis": { "forca": 3, "largura": 1, "frasco": 3 }, "centro": Vector2(60, 24), "cor": 9.0, "azul": 20.0 },
	"berco": { "onda": 4, "tela": 1, "niveis": { "forca": 6, "largura": 2, "frasco": 4, "luz": 1, "respingo": 2, "enxame": 1 }, "centro": Vector2(28, 30), "cor": 14.0, "azul": 28.0 },
	"praia1": { "onda": 4, "tela": 2, "arvore": "praia", "centro": Vector2(40, 20), "cor": 17.0, "azul": 31.0 },
	"praia2": { "onda": 5, "tela": 3, "arvore": "praia", "centro": Vector2(20, 26), "cor": 18.0, "azul": 32.0 },
	"batizado": { "onda": 4, "tela": 4, "arvore": "4", "centro": Vector2(48, 24), "cor": 17.0, "azul": 32.0 },
	"batizado2": { "onda": 5, "tela": 5, "arvore": "5", "centro": Vector2(60, 26), "cor": 20.0, "azul": 34.0 },
	"quintal": { "onda": 5, "tela": 6, "arvore": "6", "centro": Vector2(30, 24), "cor": 21.0, "azul": 36.0 },
	"quintal2": { "onda": 5, "tela": 7, "arvore": "6", "centro": Vector2(56, 30), "cor": 22.0, "azul": 36.0 },
	"escola": { "onda": 5, "tela": 10, "arvore": "7", "centro": Vector2(44, 26), "cor": 22.0, "azul": 38.0 },
	"baile": { "onda": 6, "tela": 13, "arvore": "8", "centro": Vector2(46, 28), "cor": 22.0, "azul": 40.0 },
	"no_casamento": { "tela": 0, "arvore": "praia", "limpo": true, "vida": 0.5 },
	"no_praia": { "tela": 3, "arvore": "praia", "limpo": true, "vida": 0.35 },
	"fecho_praia": { "tela": 3, "arvore": "praia", "limpo": true, "fecho": 1.5 },
	"fecho_berco": { "tela": 1, "arvore": "praia", "limpo": true, "fecho": 1.5 },
	"bancada": { "tela": 2, "arvore": "praia", "bancada": true, "pixels": 9000.0, "anil": 8, "centro": Vector2(40, 20), "cor": 17.0, "azul": 31.0 },
	"menu": { "tela": 4, "arvore": "4", "menu": true, "centro": Vector2(48, 24), "cor": 17.0, "azul": 32.0 },
}

var j: Node2D
var _op := {}
var _n := 0
var _compasso := -1

func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var p := a.trim_prefix("--").split("=")
		_op[p[0]] = p[1] if p.size() > 1 else ""
	if _op.has("idioma"):
		TranslationServer.set_locale(_op.idioma)
	var c: Dictionary = CENAS[_op.cena]
	j = (load("res://principal.tscn") as PackedScene).instantiate()
	root.add_child(j)
	await process_frame
	seed(int(_op.get("semente", "5")))
	j.musica.simula = true                       # relógio pelos quadros do vídeo, não pelo som
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Musica"), true)
	if not OS.has_feature("movie"):
		push_warning("sem --write-movie o ritmo não bate com os quadros")
	_preparar(c)
	var quadros := roundi(float(_op.get("dura", "12")) * 60.0)
	while _n < quadros:
		await process_frame
		_n += 1
		_marcar()
		_roteiro(c)
		if _op.has("fotos") and _n % int(_op.get("cada", "45")) == 20:
			root.get_texture().get_image().save_png("%s/%s-%05d.png" % [_op.fotos, _op.cena, _n])
	quit()

func _marcar() -> void:
	var k := floori(j.musica.tempo / j.musica.batida / 4.0)
	if k != _compasso:
		_compasso = k
		print("MARCA quadro=%d compasso=%d limpo=%.2f fase=%d onda=%d" % [_n, k, j.parede.progresso(), j.fase, j.manchas.onda])

func _preparar(cena: Dictionary) -> void:
	var prog: Progresso = j.prog
	prog.zerar()
	var c := cena.duplicate()
	c.merge(_op, true)
	if c.has("arvore"):
		prog.ir_para(prog.quadros[c.tela].quadro, prog.atalho if c.arvore == "praia" else prog.atalhos[c.arvore])
	prog.niveis.merge(c.get("niveis", {}), true)
	if _op.has("tem"):
		for par: String in _op.tem.split(","):
			prog.niveis[par.get_slice(":", 0)] = par.get_slice(":", 1).to_int()
	prog.quadro = c.tela
	prog.frases = ["golpe", "centro", "solvente", "pista"]     # sem as frases e os cartões da primeira vez
	j.licoes.sem_cartoes = true
	var f := prog.ficha()
	f.runs = int(_op.get("runs", "3"))
	f.camadas = _limpo(prog.atual()) if c.get("limpo", false) else _mancha(prog.atual(), c)
	if c.has("vida") or c.has("fecho"):
		f.no = true
		f.no_vida = c.get("vida", 1.0)
	for i in c.tela:
		prog.fichas[i].camadas.fill(2)
		prog.fichas[i].limpo = 1.0
	j._demo = not (c.has("menu") or c.has("bancada"))
	j._por_quadro()
	if c.has("menu"):
		j._menu()
	elif c.has("bancada"):
		prog.pixels = c.pixels
		prog.anil = c.anil
		f.limpo = 0.46
		j._abrir_loja("")
	else:
		j._nova_run()
		j.manchas.onda = int(c.get("onda", 0))      # a primeira onda do vídeo já vem cheia

## Quase tudo limpo, menos o lugar do nó.
func _limpo(q: Dictionary) -> PackedByteArray:
	var r := PackedByteArray()
	r.resize(Parede.TOTAL)
	var a: Array = q.get("no", [0, 0, 0, 0])
	var no := Rect2i(a[0], a[1], a[2], a[3])
	for i in Parede.TOTAL:
		r[i] = 1 if no.has_point(Vector2i(i % Parede.LARG, i / Parede.LARG)) else 2
	return r

## O que algumas runs deixam: cor no meio, azul em volta e sujeira nas beiras, com borda irregular.
func _mancha(q: Dictionary, c: Dictionary) -> PackedByteArray:
	var r := PackedByteArray()
	r.resize(Parede.TOTAL)
	var ruido := FastNoiseLite.new()
	ruido.seed = 12
	ruido.frequency = 0.045
	var a: Array = q.get("no", [0, 0, 0, 0])
	var no := Rect2i(a[0], a[1], a[2], a[3])
	for i in Parede.TOTAL:
		var b := Vector2(i % Parede.LARG, i / Parede.LARG)
		var d: float = ((b - Vector2(c.centro)) * Vector2(0.85, 1.1)).length() + ruido.get_noise_2d(b.x, b.y) * 22.0 + randf() * 1.6
		if d < c.cor:
			r[i] = 1 if no.has_point(b) else 2
		elif d < c.azul:
			r[i] = 1 if no.has_point(b) else mini(1 + int((d - c.cor) / (c.azul - c.cor) * int(q.get("demaos", 1))) * 2, 1 + int(q.get("demaos", 1))) if d > (c.cor + c.azul) * 0.5 and int(q.get("demaos", 1)) > 1 else 1
	return r

func _roteiro(c: Dictionary) -> void:
	if c.has("fecho") and _n == roundi(c.fecho * 60.0):
		var a: Array = j.prog.atual().no
		j._venceu_no(Vector2(a[0] + a[2] * 0.5, a[1] + a[3] * 0.5) * Parede.LADO)
	if c.has("bancada") and _n > 60 and _n % 24 == 0:
		_comprar()

## Compra um pote visível de cada vez, em lugares diferentes da árvore.
func _comprar() -> void:
	var b: Bancada = j.atelie.bancada
	var pode: Array = j.prog.upgrades.filter(func(u: Dictionary) -> bool: return j.prog.pode(u))
	if pode.is_empty():
		return
	b.pelo_mouse = false
	b.sel = pode[(_n / 24 * 7) % pode.size()].id
	j.atelie.tecla(_aceita())

func _aceita() -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = "ui_accept"
	ev.pressed = true
	return ev
