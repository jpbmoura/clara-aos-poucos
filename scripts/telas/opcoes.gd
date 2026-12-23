class_name Opcoes
extends RefCounted
## O que o jogador escolhe no menu. Fica fora do progresso, em user://opcoes.cfg, e vale para qualquer save.

const ARQUIVO := "user://opcoes.cfg"

static var idioma := ""                ## um de Idioma.TODOS; vazio até o jogo escolher ou o jogador mudar
static var musica := 8                 ## 0 a 10
static var efeitos := 8                ## 0 a 10
static var tela_cheia := false
static var suave := false
static var texto_na_hora := false
static var golpes := 1                 ## por batida
static var ajuste := 0.0               ## segundos de correção entre a batida e o golpe
static var velocidade := 5             ## do pincel no controle: 0 a 10, com 5 no ritmo normal
static var vibracao := true
static var apresentadas := false       ## o jogador já passou pela tela de boas-vindas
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
	suave = bool(c.get_value("tela", "suave", suave))
	texto_na_hora = bool(c.get_value("tela", "texto_na_hora", texto_na_hora))
	golpes = clampi(int(c.get_value("jogo", "golpes", golpes)), 1, 2)
	velocidade = clampi(int(c.get_value("controle", "velocidade", velocidade)), 0, 10)
	vibracao = bool(c.get_value("controle", "vibracao", vibracao))
	apresentadas = bool(c.get_value("jogo", "apresentadas", apresentadas))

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
	c.set_value("tela", "suave", suave)
	c.set_value("tela", "texto_na_hora", texto_na_hora)
	c.set_value("jogo", "golpes", golpes)
	c.set_value("jogo", "apresentadas", apresentadas)
	c.set_value("controle", "velocidade", velocidade)
	c.set_value("controle", "vibracao", vibracao)
	c.save(ARQUIVO)

## Volume e janela. O que muda a run (suave, golpes) é aplicado por jogo.gd.
static func aplicar() -> void:
	for par: Array in [["Musica", musica], ["Efeitos", efeitos]]:
		var i := AudioServer.get_bus_index(par[0])
		if i >= 0:
			AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, pow(par[1] / 8.0, 1.6))))
			AudioServer.set_bus_mute(i, par[1] == 0)
	if DisplayServer.get_name() != "headless":
		var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		if cheia != tela_cheia and grava:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if tela_cheia else DisplayServer.WINDOW_MODE_WINDOWED)
