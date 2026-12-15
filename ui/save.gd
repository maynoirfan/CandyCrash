extends RefCounted

const FILE = "user://progress.json"
var data = {"version":1,"stars":{},"scores":{},"stock":[3,3,3,2,2],"sound":true,"music":true,"vibration":true,"motion":true,"day":-1,"tutorial":true}

func load_progress():
	for path in [FILE, FILE+".bak"]:
		if not FileAccess.file_exists(path):
			continue
		var obj = JSON.new()
		if obj.parse(FileAccess.get_file_as_string(path)) != OK:
			continue
		var d = obj.data
		if d is Dictionary and d.get("version")==1 and d.get("stock") is Array and d.stock.size()==5 and d.get("stars") is Dictionary and d.get("scores") is Dictionary:
			data.merge(d,true)
			return

func save():
	var tmp = FileAccess.open(FILE+".tmp",FileAccess.WRITE)
	if not tmp:
		push_error("Save unavailable")
		return
	tmp.store_string(JSON.stringify(data))
	tmp.close()
	var dir = DirAccess.open("user://")
	if dir.file_exists(FILE):
		dir.rename(FILE,FILE+".bak")
	if dir.rename(FILE+".tmp",FILE)!=OK:
		push_error("Could not replace progress")
