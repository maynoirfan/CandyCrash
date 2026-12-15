extends SceneTree

const Store = preload("res://ui/save.gd")
const PATH = "user://recovery-test.json"
var failed := false

func check(value: bool, description: String):
	if not value:
		failed = true
		push_error(description)

func corrupt(text: String):
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func _initialize():
	if not OS.get_user_data_dir().begins_with("/tmp/"):
		printerr("Use an isolated HOME under /tmp")
		quit(1)
		return
	var store := Store.new(PATH)
	store.data.stars["1"] = 3
	store.save()
	store.data.stars["2"] = 2
	store.save()
	var invalid := store.data.duplicate(true)
	invalid.stock[1] = "oops"
	for broken in ['{"stars":', JSON.stringify(invalid), "null"]:
		corrupt(broken)
		var restored := Store.new(PATH)
		restored.load_progress()
		check(restored.data.stars.get("1") == 3 and not restored.data.stars.has("2"), "Recover prior stars")
		restored.save()
		var fresh := Store.new(PATH)
		fresh.load_progress()
		check(fresh.data.stars.get("1") == 3, "Recovered data survives a new save")
	# Confirm both missing and damaged files leave the safe defaults intact.
	DirAccess.remove_absolute(PATH + ".bak")
	corrupt("[")
	var defaults := Store.new(PATH)
	defaults.load_progress()
	check(defaults.data.stars.is_empty() and defaults.data.stock[0] == 3, "Safe defaults")
	DirAccess.remove_absolute(PATH)
	print("Save recovery: ", "FAIL" if failed else "PASS")
	quit(int(failed))
