class_name ArtSettings
extends RefCounted
## Theme and numbers choice in user://settings.json (kit design 16.5); never in the progress file.

const PATH := "user://settings.json"


static func defaults() -> Dictionary:
	return {"theme": Art.ids()[0], "numbers": false}


## Defaults when the file is missing or damaged; unknown keys kept.
static func read(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return defaults()
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return defaults()
	return sanitize(json.data)


static func write(data: Dictionary, path: String = PATH) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(sanitize(data)))
	f.close()
	return true


## Wrong type or unknown theme falls back to the default of that key.
static func sanitize(data: Variant) -> Dictionary:
	var out := defaults()
	if not data is Dictionary:
		return out
	for k in data:
		if k is String and not out.has(k):
			out[k] = data[k]
	var t: Variant = data.get("theme")
	if t is String and Art.THEMES.has(t):
		out.theme = t
	var n: Variant = data.get("numbers")
	if n is bool:
		out.numbers = n
	return out
