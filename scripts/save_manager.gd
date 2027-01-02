extends RefCounted

var last_error: String = ""


func _absolute(path: String) -> String:
	return ProjectSettings.globalize_path(path)


func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(_absolute(path))


func read_json(path: String) -> Dictionary:
	last_error = ""
	var exists := FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path)
	var result := {
		"ok": false,
		"exists": exists,
		"data": {},
		"text": "",
		"error": ""
	}
	if not exists:
		last_error = "Fichier de sauvegarde absent : %s" % path
		result["error"] = last_error
		return result
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		last_error = "Lecture impossible de %s (erreur %d)." % [path, FileAccess.get_open_error()]
		result["error"] = last_error
		return result
	var text := file.get_as_text()
	var read_error := file.get_error()
	file.close()
	result["text"] = text
	if read_error != OK:
		last_error = "Lecture incomplète de %s (erreur %d)." % [path, read_error]
		result["error"] = last_error
		return result
	var parser := JSON.new()
	var parse_error := parser.parse(text)
	if parse_error != OK:
		last_error = "JSON invalide dans %s (ligne %d) : %s" % [path, parser.get_error_line(), parser.get_error_message()]
		result["error"] = last_error
		return result
	var data = parser.get_data()
	if not data is Dictionary:
		last_error = "Sauvegarde invalide dans %s : un objet JSON est attendu." % path
		result["error"] = last_error
		return result
	result["ok"] = true
	result["data"] = data
	return result


func write_json(path: String, data: Dictionary) -> bool:
	last_error = ""
	var text := JSON.stringify(data)
	if text.is_empty():
		last_error = "Sérialisation JSON impossible pour %s." % path
		return false
	var temp_path := path + ".tmp"
	if not _write_temp(temp_path, text):
		return false
	if not _validate_temp(temp_path, text):
		_remove_file(temp_path)
		return false
	return _replace_temp(temp_path, path)


func _write_temp(path: String, text: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		last_error = "Écriture impossible de %s (erreur %d)." % [path, FileAccess.get_open_error()]
		return false
	file.store_string(text)
	file.flush()
	var write_error := file.get_error()
	var written_length := file.get_length()
	file.close()
	if write_error != OK or written_length != text.to_utf8_buffer().size():
		last_error = "Écriture incomplète de %s (erreur %d)." % [path, write_error]
		_remove_file(path)
		return false
	return true


func _validate_temp(path: String, expected_text: String) -> bool:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		last_error = "Validation impossible de %s (erreur %d)." % [path, FileAccess.get_open_error()]
		return false
	var written_text := file.get_as_text()
	var read_error := file.get_error()
	var written_length := file.get_length()
	file.close()
	if read_error != OK or written_text != expected_text or written_length != expected_text.to_utf8_buffer().size():
		last_error = "Validation incomplète de %s (erreur %d)." % [path, read_error]
		return false
	var parser := JSON.new()
	var parse_error := parser.parse(written_text)
	if parse_error != OK:
		last_error = "JSON temporaire invalide dans %s (ligne %d) : %s" % [path, parser.get_error_line(), parser.get_error_message()]
		return false
	var data = parser.get_data()
	if not data is Dictionary:
		last_error = "Sauvegarde temporaire invalide dans %s : un objet JSON est attendu." % path
		return false
	return true


func _replace_temp(temp_path: String, path: String) -> bool:
	var target_exists := FileAccess.file_exists(path)
	var backup_path := path + ".bak"
	if target_exists:
		var copy_error := DirAccess.copy_absolute(_absolute(path), _absolute(backup_path))
		if copy_error != OK:
			last_error = "Copie de l'ancienne sauvegarde impossible depuis %s (erreur %d)." % [path, copy_error]
			_remove_file(temp_path)
			return false
	var rename_error := DirAccess.rename_absolute(_absolute(temp_path), _absolute(path))
	if rename_error == OK:
		_remove_file(backup_path)
		return true
	var restored := true
	if target_exists:
		restored = _restore_backup(path, backup_path)
	_remove_file(temp_path)
	if target_exists and not restored:
		last_error = "Remplacement impossible de %s (erreur %d) ; ancienne copie conservée : %s." % [path, rename_error, backup_path]
	else:
		last_error = "Remplacement impossible de %s (erreur %d)." % [path, rename_error]
	return false


func _restore_backup(path: String, backup_path: String) -> bool:
	if not FileAccess.file_exists(backup_path):
		return false
	if FileAccess.file_exists(path):
		var restore_error := DirAccess.rename_absolute(_absolute(backup_path), _absolute(path))
		if restore_error == OK:
			return true
		if DirAccess.remove_absolute(_absolute(path)) != OK:
			return false
	return DirAccess.rename_absolute(_absolute(backup_path), _absolute(path)) == OK
