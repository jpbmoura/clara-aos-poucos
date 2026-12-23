class_name Ajustes
extends RefCounted
## As linhas da página de opções, iguais no menu e na pausa.

static func itens(quem: Object) -> Array:
	var sim_nao := [quem.tr("OPCAO_NAO"), quem.tr("OPCAO_SIM")]
	var r := [
		linha_idioma(quem),
		{ "id": "musica", "texto": quem.tr("OPCAO_MUSICA"), "tipo": "barra", "valor": Opcoes.musica },
		{ "id": "efeitos", "texto": quem.tr("OPCAO_EFEITOS"), "tipo": "barra", "valor": Opcoes.efeitos },
		{ "id": "cheia", "texto": quem.tr("OPCAO_TELA_CHEIA"), "tipo": "chave", "valor": int(Opcoes.tela_cheia), "nomes": sim_nao },
		{ "id": "suave", "texto": quem.tr("OPCAO_SUAVE"), "tipo": "chave", "valor": int(Opcoes.suave), "nomes": sim_nao },
		{ "id": "golpes", "texto": quem.tr("OPCAO_GOLPES"), "tipo": "chave", "valor": Opcoes.golpes - 1, "nomes": ["1", "2"] },
		{ "id": "texto", "texto": quem.tr("OPCAO_TEXTO"), "tipo": "chave", "valor": int(Opcoes.texto_na_hora), "nomes": [quem.tr("OPCAO_TEXTO_ANIMADO"), quem.tr("OPCAO_TEXTO_NA_HORA")] },
		{ "id": "voltar", "texto": quem.tr("MENU_VOLTAR"), "tipo": "acao" },
	]
	if Direcional.no_controle or not Input.get_connected_joypads().is_empty():
		r.insert(7, { "id": "velocidade", "texto": quem.tr("OPCAO_VELOCIDADE"), "tipo": "barra", "valor": Opcoes.velocidade })
		r.insert(8, { "id": "vibracao", "texto": quem.tr("OPCAO_VIBRACAO"), "tipo": "chave", "valor": int(Opcoes.vibracao), "nomes": sim_nao })
	return r

static func linha_idioma(quem: Object) -> Dictionary:
	return { "id": "idioma", "texto": quem.tr("OPCAO_IDIOMA"), "tipo": "chave", "valor": Idioma.TODOS.find(Idioma.atual), "nomes": Idioma.NOMES }

static func mudar(id: String, v: int) -> void:
	match id:
		"idioma": Opcoes.idioma = Idioma.TODOS[v]
		"musica": Opcoes.musica = v
		"efeitos": Opcoes.efeitos = v
		"cheia": Opcoes.tela_cheia = v == 1
		"suave": Opcoes.suave = v == 1
		"golpes": Opcoes.golpes = v + 1
		"velocidade": Opcoes.velocidade = v
		"vibracao": Opcoes.vibracao = v == 1
		"texto": Opcoes.texto_na_hora = v == 1
	Opcoes.salvar()
