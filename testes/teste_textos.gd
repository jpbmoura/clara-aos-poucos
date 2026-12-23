extends SceneTree
## Confere os textos: toda chave usada no código existe em dados/textos.csv, nenhuma sobra e os espaços (%s, %d) batem entre os idiomas.
func _init() -> void:
	var falhas := 0
	var linhas := FileAccess.open("res://dados/textos.csv", FileAccess.READ)
	var idiomas := linhas.get_csv_line()
	var chaves := {}
	var marca := RegEx.create_from_string("%[-+0-9.]*[sdf]")
	while not linhas.eof_reached():
		var l := linhas.get_csv_line()
		if l.size() < 2 or l[0] == "":
			continue
		if chaves.has(l[0]):
			print("FALHOU chave repetida: " + l[0])
			falhas += 1
		chaves[l[0]] = false
		var espera := marca.search_all(l[1]).map(func(m: RegExMatch) -> String: return m.get_string())
		for i in range(1, idiomas.size()):
			if i >= l.size() or l[i] == "" or marca.search_all(l[i]).map(func(m: RegExMatch) -> String: return m.get_string()) != espera:
				print("FALHOU %s em %s: vazio ou com espaços diferentes" % [l[0], idiomas[i]])
				falhas += 1
	var uso := RegEx.create_from_string("tr\\(\"([A-Z0-9_]+)\"\\)")
	for pasta: String in ["res://scripts/", "res://scripts/manchas/", "res://scripts/telas/"]:
		for arq in DirAccess.get_files_at(pasta):
			if not arq.ends_with(".gd"):
				continue
			for m in uso.search_all(FileAccess.get_file_as_string(pasta + arq)):
				if chaves.has(m.get_string(1)):
					chaves[m.get_string(1)] = true
				else:
					print("FALHOU %s usa %s, que não existe" % [arq, m.get_string(1)])
					falhas += 1
	for c in chaves:
		if not chaves[c]:
			print("FALHOU chave sem uso: " + c)
			falhas += 1
	print("%d textos conferidos" % chaves.size())
	quit(1 if falhas > 0 else 0)
