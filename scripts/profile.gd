extends Node

signal changed
signal saved(success: bool)

const PATH := "user://perfil.json"
const PENDING := "user://perfil.tmp"
const BACKUP := "user://perfil.bak"
const BACKUP_PENDING := "user://perfil.bak.tmp"
const VERSION := 1
const INITIAL_NEEDS := {"food": 54, "clean": 62, "happy": 70}
const DEFAULT_OPTIONS := {"music": 75, "effects": 85, "quality": 1, "fps": 30, "pin_salt": "", "pin_hash": ""}
var data: Dictionary
var dirty := false
var _save_timer := 0.0
var _need_timer := 0.0
var playing := false

func _ready() -> void:
	load_data()

func _process(delta: float) -> void:
	if dirty:
		_save_timer += delta
		if _save_timer >= 2.0:
			save_data()
	if playing and not active_id().is_empty():
		_need_timer += delta
		if _need_timer >= 38.0:
			_need_timer = 0.0
			_tick_needs()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		playing = false
	if (what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST) and dirty:
		save_data()

func defaults() -> Dictionary:
	return {
		"version": VERSION, "name": "Explorador", "outfit": 0, "pets": {}, "active": "",
		"tutorial": {"feed": false, "bathe": false, "pet": false},
		"options": DEFAULT_OPTIONS.duplicate(),
	}

func load_data() -> void:
	data = defaults()
	for source in [PATH, BACKUP]:
		var parsed := _read_profile(source)
		if not parsed.is_empty():
			_load_validated(parsed)
			break
	dirty = false
	_save_timer = 0.0
	_need_timer = 0.0

func _read_profile(source: String) -> Dictionary:
	if not FileAccess.file_exists(source):
		return {}
	var file := FileAccess.open(source, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return {}
	var parsed: Variant = parser.data
	if parsed is Dictionary and parsed.get("version") == VERSION and parsed.get("pets") is Dictionary:
		return parsed
	return {}

func _load_validated(raw: Dictionary) -> void:
	data.name = _name(str(raw.get("name", "")), "Explorador")
	data.outfit = _number(raw.get("outfit"), 0, 0, 3)
	for id in PetCatalog.SPECIES:
		var pet: Variant = raw.pets.get(id)
		if not pet is Dictionary:
			continue
		var entry: Dictionary = _new_pet(id)
		entry.name = _name(str(pet.get("name", "")), entry.name)
		entry.friendship = _number(pet.get("friendship"), 0, 0, 999)
		var needs: Variant = pet.get("needs")
		if needs is Dictionary:
			for need in INITIAL_NEEDS:
				entry.needs[need] = _number(needs.get(need), INITIAL_NEEDS[need], 0, 100)
		data.pets[id] = entry
	var current := str(raw.get("active", ""))
	if data.pets.has(current):
		data.active = current
	elif not data.pets.is_empty():
		data.active = data.pets.keys()[0]
	var tutorial: Variant = raw.get("tutorial")
	if tutorial is Dictionary:
		for action in data.tutorial:
			data.tutorial[action] = tutorial.get(action) == true
	var options: Variant = raw.get("options")
	if options is Dictionary:
		for key in ["music", "effects"]:
			data.options[key] = _number(options.get(key), DEFAULT_OPTIONS[key], 0, 100)
		data.options.quality = _number(options.get("quality"), 1, 0, 1)
		data.options.fps = 60 if options.get("fps") == 60 else 30
		data.options.pin_salt = str(options.get("pin_salt", ""))
		data.options.pin_hash = str(options.get("pin_hash", ""))

func _number(value: Variant, fallback: int, minimum: int, maximum: int) -> int:
	if value is int or value is float:
		return clampi(int(value), minimum, maximum)
	return fallback

func _name(value: String, fallback: String) -> String:
	var cleaned := value.replace("\n", " ").replace("\r", " ").strip_edges().left(18)
	return fallback if cleaned.is_empty() else cleaned

func _new_pet(id: String) -> Dictionary:
	return {"name": PetCatalog.SPECIES[id].name, "needs": INITIAL_NEEDS.duplicate(), "friendship": 0}

func active_id() -> String:
	return data.active

func active_pet() -> Dictionary:
	return data.pets.get(active_id(), {})

func adopt(id: String) -> bool:
	if not PetCatalog.SPECIES.has(id) or data.pets.has(id):
		return false
	data.pets[id] = _new_pet(id)
	data.active = id
	_commit()
	return true

func select_pet(id: String) -> bool:
	if not data.pets.has(id):
		return false
	data.active = id
	_commit()
	return true

func rename_pet(value: String) -> void:
	if active_pet().is_empty():
		return
	active_pet().name = _name(value, PetCatalog.SPECIES[active_id()].name)
	_commit()

func customize(value: String, outfit: int) -> void:
	data.name = _name(value, "Explorador")
	data.outfit = clampi(outfit, 0, 3)
	_commit()

func care(action: String) -> bool:
	var pet := active_pet()
	if pet.is_empty() or not PetCatalog.ACTIONS.has(action):
		return false
	var gains: Dictionary = PetCatalog.ACTIONS[action][2]
	var improved := false
	for need in gains:
		var previous: int = pet.needs[need]
		pet.needs[need] = mini(previous + gains[need], 100)
		improved = improved or pet.needs[need] > previous
	if improved:
		pet.friendship = mini(999, pet.friendship + 2)
	if data.tutorial.has(action):
		data.tutorial[action] = true
	_commit()
	return true

func _tick_needs() -> void:
	var needs: Dictionary = active_pet().needs
	for need in needs:
		needs[need] = maxi(24, needs[need] - (2 if need == "food" else 1))
	_commit()

func set_option(key: String, value: int) -> void:
	if key in ["music", "effects"]:
		data.options[key] = clampi(value, 0, 100)
	elif key == "quality":
		data.options.quality = clampi(value, 0, 1)
	elif key == "fps":
		data.options.fps = 60 if value == 60 else 30
	else:
		return
	_commit()

func set_pin(pin: String) -> bool:
	if pin.length() != 4 or not _digits(pin):
		return false
	data.options.pin_salt = Crypto.new().generate_random_bytes(16).hex_encode()
	data.options.pin_hash = (data.options.pin_salt + pin).sha256_text()
	_commit()
	return true

func _digits(value: String) -> bool:
	for character in value:
		if character < "0" or character > "9":
			return false
	return true

func check_pin(pin: String) -> bool:
	return not data.options.pin_hash.is_empty() and (
		data.options.pin_salt + pin
	).sha256_text() == data.options.pin_hash

func _commit() -> void:
	dirty = true
	_save_timer = 0.0
	changed.emit()

func save_data() -> bool:
	var file := FileAccess.open(PENDING, FileAccess.WRITE)
	if file == null:
		saved.emit(false)
		_save_timer = 0.0
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var error := file.get_error()
	file.close()
	if error == OK:
		var target := ProjectSettings.globalize_path(PATH)
		var backup := ProjectSettings.globalize_path(BACKUP)
		var pending := ProjectSettings.globalize_path(PENDING)
		if not _read_profile(PATH).is_empty():
			var backup_pending := ProjectSettings.globalize_path(BACKUP_PENDING)
			error = DirAccess.copy_absolute(target, backup_pending)
			if error == OK:
				error = DirAccess.rename_absolute(backup_pending, backup)
		if error == OK:
			error = DirAccess.rename_absolute(pending, target)
	if error == OK:
		dirty = false
	_save_timer = 0.0
	saved.emit(error == OK)
	return error == OK
