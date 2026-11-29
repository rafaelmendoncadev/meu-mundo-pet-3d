extends Node3D

const PET_SCENE := preload("res://scenes/pet.tscn")
const CARE_SPOTS := {"kitchen": "feed", "bath": "bathe", "bed": "pet"}

@onready var town: PetTown = $Town
@onready var player: PlayerAvatar = $Avatar
@onready var hud: PetHUD = $HUD

var pet: CompanionPet
var indoors := false
var here := ""
var _ambient_timer := 0.0
var _resumed := true

func _ready() -> void:
	player.global_position = PetTown.START
	Profile.changed.connect(_sync_profile)
	Profile.saved.connect(_notify_save)
	hud.interacted.connect(interact)
	hud.jumped.connect(player.jump)
	hud.stick.moved.connect(_move_player)
	hud.called.connect(call_pet)
	hud.care_requested.connect(care)
	hud.adoption_requested.connect(adopt)
	hud.selection_requested.connect(select_pet)
	hud.camera_dragged.connect(player.orbit)
	hud.modal_changed.connect(_modal_changed)
	_sync_profile()
	Profile.playing = true
	_update_presence()

func _move_player(axis: Vector2) -> void:
	player.touch_move = axis

func _process(delta: float) -> void:
	hud.world_pos = player.global_position
	if hud.modal_id.is_empty():
		_update_presence()
	if is_instance_valid(pet) and hud.modal_id.is_empty() and _resumed:
		_ambient_timer += delta
		if _ambient_timer >= 47.0:
			_ambient_timer = 0
			if player.global_position.distance_to(pet.global_position) < 3.0:
				Sound.play(pet.species)

func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_resumed = false
		hud.clear_input()
		player.movement_enabled = false
		Profile.playing = false
	elif what in [NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		_resumed = true
		_modal_changed(not hud.modal_id.is_empty())
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if not hud.modal_id.is_empty():
			hud.close_menu()
		else:
			hud.show_menu("settings")

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var key := event as InputEventKey
	if key.keycode == KEY_ESCAPE or key.keycode == KEY_BACK:
		if hud.modal_id.is_empty():
			hud.show_menu("settings")
		else:
			hud.close_menu()
		get_viewport().set_input_as_handled()
	elif hud.modal_id.is_empty():
		match key.physical_keycode:
			KEY_SPACE: player.jump()
			KEY_E: interact()
			KEY_C: call_pet()
			KEY_M: hud.show_menu("map")
			KEY_P: hud.show_menu("pets")

func _sync_profile() -> void:
	var options: Dictionary = Profile.data.options
	Engine.max_fps = options.fps
	town.set_quality(options.quality == 1)
	player.set_outfit(Profile.data.outfit)
	town.update_residents(Profile.data.pets)
	var selected := Profile.active_id()
	if is_instance_valid(pet) and pet.species != selected:
		pet.queue_free()
		pet = null
	if not selected.is_empty():
		if not is_instance_valid(pet):
			pet = PET_SCENE.instantiate()
			pet.species = selected
			pet.player = player
			add_child(pet)
			pet.relocate(_pet_spawn())
		pet.update_profile(Profile.active_pet())
	hud.refresh()

func _modal_changed(open: bool) -> void:
	Sound.play("tap")
	player.movement_enabled = not open and _resumed
	Profile.playing = not open and _resumed
	if not open:
		_update_presence()

func _notify_save(success: bool) -> void:
	if not success:
		hud.toast("O perfil ainda está tentando salvar.", "info")

func _update_presence() -> void:
	here = ""
	var distance := INF
	for id in PetTown.LOCATIONS:
		if indoors != (id in ["exit", "kitchen", "bath", "bed"]):
			continue
		var spot: Dictionary = PetTown.LOCATIONS[id]
		var gap: Vector3 = player.global_position - spot.at
		var meters := Vector2(gap.x, gap.z).length()
		if meters <= spot.radius and meters < distance:
			here = id
			distance = meters
	hud.set_context(PetTown.LOCATIONS.get(here, {}))

func interact() -> void:
	if not hud.modal_id.is_empty():
		return
	_update_presence()
	match here:
		"adoption":
			hud.show_menu("adoption")
		"home":
			_change_region(true)
		"exit":
			_change_region(false)
		"plaza":
			hud.show_menu("guide")
		"kitchen", "bath", "bed":
			if not is_instance_valid(pet):
				hud.toast("Adote um pet no Centro de Adoção.", "paw")
				return
			care(CARE_SPOTS[here])

func _change_region(next: bool) -> void:
	indoors = next
	town.set_region(next)
	player.global_position = PetTown.INDOOR_ENTRY if next else PetTown.HOME_DOOR
	player.velocity = Vector3.ZERO
	player.reset_camera(next)
	if is_instance_valid(pet):
		pet.relocate(_pet_spawn())
	hud.indoors = next
	hud.clear_input()
	hud.refresh()
	_update_presence()
	Sound.play("tap")
	hud.toast("Lar doce lar!" if next else "De volta à Vila das Patinhas", "home" if next else "map")

func adopt(id: String) -> void:
	if hud.modal_id != "adoption" or not Profile.adopt(id):
		return
	hud.close_menu()
	player.wave()
	pet.celebrate("pet")
	Sound.play("adopt")
	hud.toast("%s agora faz parte da família!" % Profile.active_pet().name, "paw")
	Profile.save_data()

func select_pet(id: String) -> void:
	if Profile.select_pet(id):
		hud.show_menu("care")

func care(action: String) -> void:
	if not Profile.care(action):
		return
	if hud.modal_id == "care":
		hud.close_menu()
	player.wave()
	pet.celebrate(action)
	Sound.play(action)
	hud.toast("%s %s" % [Profile.active_pet().name, PetCatalog.ACTIONS[action][3]], PetCatalog.ACTIONS[action][1])

func call_pet() -> void:
	if is_instance_valid(pet):
		pet.relocate(_pet_spawn())
		Sound.play(pet.species)
		player.wave()
		hud.toast("%s veio até você!" % Profile.active_pet().name, "paw")
	else:
		hud.show_menu("pets")

func _pet_spawn() -> Vector3:
	# Reusa a posição segura do jogador se houver uma parede ao lado.
	var left := player.global_position + Vector3(-.94, .12, .35)
	var query := PhysicsRayQueryParameters3D.create(player.global_position + Vector3.UP * .3, left + Vector3.UP * .18, 5)
	return left if player.get_world_3d().direct_space_state.intersect_ray(query).is_empty() else player.global_position + Vector3.UP * .12
