# version 0.1.0
extends TestCase
## La version publiée emporte tous les contenus écrits en texte (D-081). Godot n'exporte de lui-même
## que ses ressources : un « .txt » qui n'est pas dans le filtre du préréglage manque en silence
## (plantes, quêtes et composants ont ainsi manqué à la version web de M3-6 à M4-5).

const PRESETS := "res://export_presets.cfg"


func _texts(dir: String, out: PackedStringArray) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".txt") or f.ends_with(".json"):
			out.append(dir.path_join(f).trim_prefix("res://"))
	for d in DirAccess.get_directories_at(dir):
		if not d.begins_with(".") and not (dir == "res://" and d == "tests"):
			_texts(dir.path_join(d), out)


func _match(path: String, filter: String) -> bool:
	for p in filter.split(",", false):
		# comme Godot : le motif vaut pour le chemin entier ou pour le nom du fichier
		if path.matchn(p.strip_edges()) or path.get_file().matchn(p.strip_edges()):
			return true
	return false


func test_tous_les_textes_sont_exportes() -> void:
	var cfg := ConfigFile.new()
	check_eq(cfg.load(PRESETS), OK, "le préréglage d'export se lit")
	var texts := PackedStringArray()
	_texts("res://", texts)
	for folder in ["plantes/", "quetes/", "alchimie/", "objets/", "dialogues/", "maps/", "pnj/"]:
		check(Array(texts).any(func(t: String) -> bool: return t.begins_with(folder)), "des textes dans %s" % folder)
	var inc := str(cfg.get_value("preset.0", "include_filter", ""))
	var exc := str(cfg.get_value("preset.0", "exclude_filter", ""))
	for t in texts:
		check(_match(t, inc), "%s part avec le jeu publié" % t)
		check(not _match(t, exc), "%s n'est pas exclu" % t)
