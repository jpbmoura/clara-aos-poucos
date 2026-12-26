extends SceneTree
## Trocar de tema não para a música nem mexe no relógio. Uso: godot --headless --path . -s res://testes/teste_musica.gd

func _init() -> void:
	_testar.call_deferred()

func _testar() -> void:
	var ruim := 0
	var m := Musica.new()
	m.simula = true
	root.add_child(m)
	m.abrir_tema("choro")
	m.comecar()
	m.modo = Musica.RUN
	await create_timer(1.5).timeout
	for nome in ["poeira-1", "tarde-1", "batizado", "recado-1", "poeira-2", "choro"]:
		var antes := m.tempo
		var laco := m.laco
		m.abrir_tema(nome)
		var iguais: bool = m.tempo == antes and is_equal_approx(m.laco, laco)
		await create_timer(Musica.T_TROCA * 0.5).timeout
		var soma: float = m._vol["melodia"] + float(m._saindo[0].vol)
		await create_timer(Musica.T_TROCA * 0.5 + 0.3).timeout
		var ok: bool = iguais and soma > 0.9 and m._saindo.is_empty() and m._vol["melodia"] == 1.0 and m.tempo > antes + 1.0 and m._camadas.melodia.playing
		print("%s  %s: relógio de %.2f a %.2f, soma no meio da troca %.2f" % ["OK" if ok else "FALHOU", nome, antes, m.tempo, soma])
		ruim += 0 if ok else 1
	# só o menu e o final tocam o tema principal; saindo do menu, vale o do quadro
	m.tema_do_quadro = "pulso"
	for par: Array in [[Musica.RUN, "pulso", "batida"], [Musica.LOJA, "pulso", "abafada"], [Musica.COMPLETO, "pulso", "melodia"], [Musica.MENU, "choro", "piano"], [Musica.LOJA, "pulso", "abafada"]]:
		var antes := m.tempo
		m.modo = par[0]
		await create_timer(Musica.T_TEMA + 0.3).timeout
		var ok: bool = m.tema == par[1] and m._vol[par[2]] > 0.9 and m.tempo > antes + 1.0 and m._saindo.is_empty()
		print("%s  %s toca %s" % ["OK" if ok else "FALHOU", Musica.SITUACAO[par[0]], m.tema])
		ruim += 0 if ok else 1
	# as músicas que se alternam têm o mesmo ritmo e todas as camadas da run e da bancada
	var temas: Dictionary = (load("res://dados/musica.json") as JSON).data
	for q: Dictionary in (load("res://dados/quadros.json") as JSON).data.quadros:
		for t: String in q.temas:
			if not temas.has(t) or temas[t].batidas != temas.choro.batidas or temas[t].batida != temas.choro.batida or not temas[t].camadas.has_all(["melodia", "harmonia", "batida", "brilho", "abafada"]):
				print("FALHOU  %s: tema %s" % [q.id, t])
				ruim += 1
	quit(ruim)
