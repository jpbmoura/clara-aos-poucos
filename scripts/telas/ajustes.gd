class_name Ajustes
extends RefCounted
## As linhas da página de opções e da de conforto, iguais no menu e na pausa.

const REFAZ := ["idioma", "suave"]     ## mudar uma destas muda o que as outras linhas mostram
const MS := 10                         ## milissegundos em cada passo do ajuste da pincelada

static func pagina(quem: Object, qual: String) -> Array:
	return conforto(quem) if qual == "conforto" else itens(quem)

static func itens(quem: Object) -> Array:
	var sim_nao := [quem.tr("OPCAO_NAO"), quem.tr("OPCAO_SIM")]
	var r := [
		linha_idioma(quem),
		{ "id": "musica", "texto": quem.tr("OPCAO_MUSICA"), "tipo": "barra", "valor": Opcoes.musica },
		{ "id": "efeitos", "texto": quem.tr("OPCAO_EFEITOS"), "tipo": "barra", "valor": Opcoes.efeitos },
		{ "id": "ajuste", "texto": quem.tr("OPCAO_AJUSTE"), "tipo": "passo", "valor": roundi(Opcoes.ajuste * 1000.0 / MS), "min": -250 / MS, "max": 250 / MS, "nome": func(v: int) -> String: return "%d ms" % (v * MS), "dica": quem.tr("DICA_AJUSTE") },
		{ "id": "cheia", "texto": quem.tr("OPCAO_TELA_CHEIA"), "tipo": "chave", "valor": int(Opcoes.tela_cheia), "nomes": sim_nao },
		{ "id": "fps", "texto": quem.tr("OPCAO_FPS"), "tipo": "chave", "valor": int(Opcoes.fps), "nomes": sim_nao },
		{ "id": "golpes", "texto": quem.tr("OPCAO_GOLPES"), "tipo": "chave", "valor": Opcoes.golpes - 1, "nomes": ["1", "2"] },
		{ "id": "conforto", "texto": quem.tr("OPCAO_CONFORTO"), "tipo": "acao" },
		{ "id": "voltar", "texto": quem.tr("MENU_VOLTAR"), "tipo": "acao" },
	]
	if Direcional.no_controle or not Input.get_connected_joypads().is_empty():
		r.insert(7, { "id": "velocidade", "texto": quem.tr("OPCAO_VELOCIDADE"), "tipo": "barra", "valor": Opcoes.velocidade })
		r.insert(8, { "id": "vibracao", "texto": quem.tr("OPCAO_VIBRACAO"), "tipo": "chave", "valor": int(Opcoes.vibracao), "nomes": sim_nao })
	return r

static func conforto(quem: Object) -> Array:
	var extras: Array = quem.prog.ondas.solvente_estendido
	return [
		{ "id": "suave", "texto": quem.tr("OPCAO_SUAVE"), "tipo": "chave", "valor": int(Opcoes.suave), "nomes": [quem.tr("OPCAO_NAO"), quem.tr("OPCAO_SIM")], "dica": quem.tr("DICA_SUAVE") },
		{ "id": "tremor", "texto": quem.tr("OPCAO_TREMOR"), "tipo": "barra", "valor": Opcoes.tremor },
		{ "id": "claroes", "texto": quem.tr("OPCAO_CLAROES"), "tipo": "barra", "valor": Opcoes.claroes },
		{ "id": "particulas", "texto": quem.tr("OPCAO_PARTICULAS"), "tipo": "barra", "valor": Opcoes.particulas },
		{ "id": "contraste", "texto": quem.tr("OPCAO_CONTRASTE"), "tipo": "chave", "valor": int(Opcoes.contraste), "nomes": [quem.tr("OPCAO_NORMAL"), quem.tr("OPCAO_ALTO")], "dica": quem.tr("DICA_CONTRASTE") },
		{ "id": "letra", "texto": quem.tr("OPCAO_LETRA"), "tipo": "chave", "valor": int(Opcoes.texto_grande), "nomes": [quem.tr("OPCAO_NORMAL"), quem.tr("OPCAO_GRANDE")] },
		{ "id": "texto", "texto": quem.tr("OPCAO_TEXTO"), "tipo": "chave", "valor": int(Opcoes.texto_na_hora), "nomes": [quem.tr("OPCAO_TEXTO_ANIMADO"), quem.tr("OPCAO_TEXTO_NA_HORA")] },
		{ "id": "solvente", "texto": quem.tr("OPCAO_SOLVENTE"), "tipo": "chave", "valor": mini(Opcoes.solvente, extras.size() - 1), "nomes": extras.map(func(k: float) -> String: return quem.tr("OPCAO_NORMAL") if k == 1.0 else "+%d%%" % roundi((k - 1.0) * 100.0)), "dica": quem.tr("DICA_SOLVENTE") },
		{ "id": "opcoes", "texto": quem.tr("MENU_VOLTAR"), "tipo": "acao" },
	]

static func linha_idioma(quem: Object) -> Dictionary:
	return { "id": "idioma", "texto": quem.tr("OPCAO_IDIOMA"), "tipo": "chave", "valor": Idioma.TODOS.find(Idioma.atual), "nomes": Idioma.NOMES }

static func mudar(id: String, v: int) -> void:
	if id in ["musica", "efeitos"]:        # quem mexe no volume quer ouvir, mesmo depois de desligar o som com M
		AudioServer.set_bus_mute(0, false)
	match id:
		"idioma": Opcoes.idioma = Idioma.TODOS[v]
		"musica": Opcoes.musica = v
		"efeitos": Opcoes.efeitos = v
		"cheia": Opcoes.mudar_tela(v == 1)
		"fps": Opcoes.fps = v == 1
		"ajuste": Opcoes.ajuste = v * MS / 1000.0
		"suave": Opcoes.mudar_suave(v == 1)
		"tremor": Opcoes.tremor = v
		"claroes": Opcoes.claroes = v
		"particulas": Opcoes.particulas = v
		"contraste": Opcoes.contraste = v == 1
		"letra": Opcoes.texto_grande = v == 1
		"solvente": Opcoes.solvente = v
		"golpes": Opcoes.golpes = v + 1
		"velocidade": Opcoes.velocidade = v
		"vibracao": Opcoes.vibracao = v == 1
		"texto": Opcoes.texto_na_hora = v == 1
	Opcoes.salvar()
