extends RefCounted

const FILE = "user://progress.json"
var data = {"version":1,"stars":{},"scores":{},"stock":[3,3,3,2,2],"sound":true,"music":true,"vibration":true,"motion":true,"day":-1,"tutorial":true}

var _path: String

func _init(path: String = FILE):
	_path = path

func _integer(value: Variant, minimum: int = 0) -> bool:
	return (value is int or value is float) and value >= minimum and value <= 2147483647 and floor(value) == value

func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return {}
	var d = json.data
	if not d is Dictionary or not _integer(d.get("version")) or d.version != 1:
		return {}
	if not d.get("stock") is Array or d.stock.size() != 5:
		return {}
	for amount in d.stock:
		if not _integer(amount):
			return {}
	for field in ["scores", "stars"]:
		if not d.get(field) is Dictionary:
			return {}
		for key in d[field]:
			var value = d[field][key]
			if not key.is_valid_int() or int(key) < 1 or not _integer(value):
				return {}
			if field == "stars" and value > 3:
				return {}
	for field in ["sound", "music", "vibration", "motion", "tutorial"]:
		if d.has(field) and not d[field] is bool:
			return {}
	if not _integer(d.get("day", -1), -1):
		return {}
	return d

func load_progress() -> void:
	for path in [_path, _path + ".bak"]:
		var loaded := _read(path)
		if not loaded.is_empty():
			data.merge(loaded, true)
			return

func save() -> void:
	var tmp := FileAccess.open(_path + ".tmp", FileAccess.WRITE)
	if not tmp:
		push_error("Save unavailable")
		return
	tmp.store_string(JSON.stringify(data))
	tmp.close()
	if _read(_path + ".tmp").is_empty():
		push_error("Could not verify progress")
		return
	var dir := DirAccess.open("user://")
	# Never overwrite the last good backup with the corrupt primary we recovered from.
	if not _read(_path).is_empty() and dir.rename(_path, _path + ".bak") != OK:
		push_error("Could not back up progress")
		return
	if dir.rename(_path + ".tmp", _path) != OK:
		push_error("Could not replace progress")
