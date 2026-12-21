extends RefCounted

var unlocked := 1
var coins := 0
var cleared := 0
var path := "user://progress.json"

func read() -> void:
	for file in [path,path+".bak"]:
		if not FileAccess.file_exists(file):
			continue
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(file)) != OK:
			continue
		var data: Variant = parser.data
		if data is Dictionary and data.get("version") in [1.0,2.0,1,2] and typeof(data.get("coins")) in [TYPE_FLOAT,TYPE_INT] and typeof(data.get("cleared")) in [TYPE_FLOAT,TYPE_INT]:
			coins = clampi(int(data.coins),0,999999)
			cleared = clampi(int(data.cleared),0,3)
			unlocked = mini(3,cleared+1)
			return

func finish(level: int) -> bool:
	if level<=cleared:
		return true
	if level!=cleared+1 or level>3:
		return false
	var reward := 200*level
	var body := JSON.stringify({"version":2,"cleared":level,"coins":coins+reward})
	for target in [path,path+".bak"]:
		var tmp := FileAccess.open(target+".tmp",FileAccess.WRITE)
		if tmp == null:
			return false
		tmp.store_string(body)
		tmp.flush()
		if tmp.get_error()!=OK:
			return false
		tmp.close()
		if DirAccess.rename_absolute(target+".tmp",target)!=OK:
			return false
	cleared = level
	unlocked = mini(3,level+1)
	coins += reward
	return true
