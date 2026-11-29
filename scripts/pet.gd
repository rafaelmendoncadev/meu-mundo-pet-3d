class_name CompanionPet
extends CharacterBody3D

var species := "dog"
var player: PlayerAvatar
var _rig: Dictionary
var _clock := 0.0
var _reaction := 0.0
var _blocked := 0.0
var _points: Array[Vector3] = []
var _last_player := Vector3.ZERO
var _nameplate: Label3D

@onready var model: Node3D = $Visual

func _ready() -> void:
	_rig = PetArt.animal(model, species)
	_nameplate = Label3D.new()
	_nameplate.position = Vector3(0, 1.58, 0)
	_nameplate.font = preload("res://assets/fonts/Nunito.ttf")
	_nameplate.font_size = 55
	_nameplate.pixel_size = .0033
	_nameplate.outline_size = 9
	_nameplate.outline_modulate = Color("#452e57")
	_nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(_nameplate)

func update_profile(record: Dictionary) -> void:
	_nameplate.text = record.name
	var size := 1.0 + PetCatalog.stage(record.friendship) * .066
	model.scale = Vector3.ONE * size
	_nameplate.position.y = 1.48 * size

func relocate(at: Vector3) -> void:
	global_position = at
	velocity = Vector3.ZERO
	_points.clear()
	_last_player = player.global_position
	_blocked = 0.0

func celebrate(action: String) -> void:
	_reaction = .75
	var colors := {"feed": Color("#ffd575"), "bathe": Color("#92e6f9"), "pet": Color("#fa8fba"), "play": Color("#c2a3ff")}
	var glyphs := {"feed": "✦", "bathe": "○", "pet": "♥", "play": "★"}
	for index in 7:
		var sparkle := Label3D.new()
		sparkle.text = glyphs[action]
		sparkle.modulate = colors[action]
		sparkle.font_size = 84
		sparkle.outline_size = 5
		sparkle.outline_modulate = Color("#fff3dd")
		sparkle.pixel_size = .004
		sparkle.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sparkle.position = Vector3(0, .82, 0)
		add_child(sparkle)
		var angle := index * TAU / 7.0
		var tween := create_tween().set_parallel(true)
		tween.tween_property(sparkle, "position", Vector3(cos(angle) * .85, 1.5 + .32 * sin(angle * 2.0), sin(angle) * .85), .65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(sparkle, "modulate:a", 0.0, .62).set_delay(.25)
		tween.chain().tween_callback(sparkle.queue_free)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	if _last_player.distance_to(player.global_position) >= .7 and player.is_on_floor():
		_last_player = player.global_position
		_points.append(_last_player)
		if _points.size() > 27:
			_points.pop_front()
	while not _points.is_empty() and global_position.distance_to(_points.front()) < .83:
		_points.pop_front()
	var gap := player.global_position - global_position
	var direction: Vector3 = gap if _points.is_empty() else _points.front() - global_position
	direction.y = 0.0
	var moving := Vector2(gap.x, gap.z).length() > 1.65
	var target := direction.normalized() * minf(7.1, 3.2 + gap.length() * .52) if moving else Vector3.ZERO
	velocity.x = move_toward(velocity.x, target.x, delta * 26.0)
	velocity.z = move_toward(velocity.z, target.z, delta * 26.0)
	if not is_on_floor():
		velocity.y -= delta * 18.0
	var before := global_position
	move_and_slide()
	if moving and global_position.distance_to(before) < delta * .35:
		_blocked += delta
	else:
		_blocked = 0.0
	if gap.length() > 15.0 or _blocked > 1.5 or global_position.y < -3.0:
		relocate(player.global_position + Vector3(0, .14, 0))
	if moving and direction.length_squared() > .1:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(direction.x, direction.z), minf(1.0, delta * 11.0))
	if not moving:
		_points.clear()
	_clock += delta
	_reaction = maxf(0, _reaction - delta)
	var hop := absf(sin(_clock * 8.1)) * (.25 if species == "rabbit" else .13) if moving else 0.0
	model.position.y = hop + sin(_reaction * PI / .75) * .48
	PetArt.animate_pet(_rig, species, _clock, 1.0 if moving else 0.0)
