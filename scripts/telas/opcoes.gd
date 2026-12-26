class_name Opcoes
extends RefCounted
## O que o jogador escolhe no menu. Fica fora do progresso, em user://opcoes.cfg, e vale para qualquer save.

const ARQUIVO := "user://opcoes.cfg"
const SUAVE := { "tremor": 0, "claroes": 5, "particulas": 5 }      ## o que o modo suave escolhe

static var idioma := ""                ## um de Idioma.TODOS; vazio até o jogo escolher ou o jogador mudar
static var musica := 8                 ## 0 a 10
static var efeitos := 8                ## 0 a 10
static var tela_cheia := not OS.has_feature("web")      ## o navegador só deixa entrar em tela cheia depois de um clique
static var fps := false                ## quadros por segundo no canto da tela
static var suave := false              ## o atalho que baixa os três de baixo e apaga os enfeites que piscam
static var tremor := 10                ## 0 a 10, como os dois seguintes; 10 é o efeito inteiro
static var claroes := 10
static var particulas := 10
static var contraste := false          ## manchas com contorno grosso e pintura mais escura na run
static var texto_grande := false
static var solvente := 0               ## posição em solvente_estendido, de dados/ondas.json
static var texto_na_hora := false
static var golpes := 1                 ## por batida
static var ajuste := 0.0               ## segundos de correção entre a batida e o golpe
static var velocidade := 5             ## do pincel no controle: 0 a 10, com 5 no ritmo normal
static var vibracao := true
static var apresentadas := false       ## o jogador já passou pela tela de boas-vindas
static var _antes := DisplayServer.WINDOW_MODE_WINDOWED      ## como a janela estava antes da tela cheia
static var grava := true               ## desligado nos testes e no modo automático

static func carregar() -> void:
	var c := ConfigFile.new()
	if not grava or c.load(ARQUIVO) != OK:
		return
	idioma = str(c.get_value("tela", "idioma", idioma))
	musica = clampi(int(c.get_value("som", "musica", musica)), 0, 10)
	efeitos = clampi(int(c.get_value("som", "efeitos", efeitos)), 0, 10)
	ajuste = clampf(float(c.get_value("som", "ajuste", ajuste)), -0.25, 0.25)
	tela_cheia = bool(c.get_value("tela", "cheia", tela_cheia))
	fps = bool(c.get_value("tela", "fps", fps))
	suave = bool(c.get_value("tela", "suave", suave))
	if suave:                          # opções gravadas antes de haver os três ajustes
		mudar_suave(true)
	tremor = clampi(int(c.get_value("conforto", "tremor", tremor)), 0, 10)
	claroes = clampi(int(c.get_value("conforto", "claroes", claroes)), 0, 10)
	particulas = clampi(int(c.get_value("conforto", "particulas", particulas)), 0, 10)
	contraste = bool(c.get_value("conforto", "contraste", contraste))
	texto_grande = bool(c.get_value("conforto", "texto_grande", texto_grande))
	solvente = maxi(0, int(c.get_value("conforto", "solvente", solvente)))
	texto_na_hora = bool(c.get_value("tela", "texto_na_hora", texto_na_hora))
	golpes = clampi(int(c.get_value("jogo", "golpes", golpes)), 1, 2)
	velocidade = clampi(int(c.get_value("controle", "velocidade", velocidade)), 0, 10)
	vibracao = bool(c.get_value("controle", "vibracao", vibracao))
	apresentadas = bool(c.get_value("jogo", "apresentadas", apresentadas))

## Liga ou desliga o modo suave. Os três ajustes vão junto e continuam livres: quem quiser muda cada um depois.
static func mudar_suave(sim: bool) -> void:
	suave = sim
	tremor = SUAVE.tremor if sim else 10
	claroes = SUAVE.claroes if sim else 10
	particulas = SUAVE.particulas if sim else 10

## Quem ainda não escolheu fica com a língua do sistema. Quem já jogava antes de haver outras, e os testes, com o português.
static func escolher_idioma() -> void:
	if idioma not in Idioma.TODOS:
		idioma = "pt_BR" if apresentadas or not grava else Idioma.do_sistema()

static func salvar() -> void:
	if not grava:
		return
	var c := ConfigFile.new()
	c.set_value("som", "musica", musica)
	c.set_value("som", "efeitos", efeitos)
	c.set_value("som", "ajuste", ajuste)
	c.set_value("tela", "idioma", idioma)
	c.set_value("tela", "cheia", tela_cheia)
	c.set_value("tela", "fps", fps)
	c.set_value("tela", "suave", suave)
	c.set_value("tela", "texto_na_hora", texto_na_hora)
	c.set_value("conforto", "tremor", tremor)
	c.set_value("conforto", "claroes", claroes)
	c.set_value("conforto", "particulas", particulas)
	c.set_value("conforto", "contraste", contraste)
	c.set_value("conforto", "texto_grande", texto_grande)
	c.set_value("conforto", "solvente", solvente)
	c.set_value("jogo", "golpes", golpes)
	c.set_value("jogo", "apresentadas", apresentadas)
	c.set_value("controle", "velocidade", velocidade)
	c.set_value("controle", "vibracao", vibracao)
	c.save(ARQUIVO)

## Volume. O que muda a run (conforto, golpes) é aplicado por jogo.gd.
static func aplicar() -> void:
	for par: Array in [["Musica", musica], ["Efeitos", efeitos]]:
		var i := AudioServer.get_bus_index(par[0])
		if i >= 0:
			AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, pow(par[1] / 8.0, 1.6))))
			AudioServer.set_bus_mute(i, par[1] == 0)

static func em_tela_cheia() -> bool:
	return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]

## Ao sair da tela cheia, a janela volta como estava: solta ou maximizada.
static func mudar_tela(cheia: bool) -> void:
	tela_cheia = cheia
	if DisplayServer.get_name() == "headless" or not grava or em_tela_cheia() == cheia:
		return
	if cheia:
		_antes = DisplayServer.window_get_mode()
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if cheia else _antes)
