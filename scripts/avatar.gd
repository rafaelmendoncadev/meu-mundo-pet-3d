class_name PlayerAvatar
extends CharacterBody3D

var touch_move := Vector2.ZERO
var movement_enabled := true
var _jump_requested := false
var _clock := 0.0
var _reaction := 0.0
var _rig: Dictionary
var _outfit := -1

@onready var model: Node3D = $Visual
@onready var view: Node3D = $View
@onready var pitch: Node3D = $View/Pitch
@onready var arm: SpringArm3D = $View/Pitch/SpringArm3D

func _ready() -> void:
	arm.add_excluded_object(get_rid())
	model.rotation.y = -2.55
	set_outfit(0)

func set_outfit(outfit: int) -> void:
	if outfit == _outfit:
		return
	_outfit = outfit
	for child in model.get_children():
		model.remove_child(child)
		child.queue_free()
	_rig = PetArt.person(model, outfit)

func orbit(delta: Vector2) -> void:
	view.rotation.y -= delta.x * .005
	pitch.rotation.x = clampf(pitch.rotation.x - delta.y * .004, -.88, -.12)

func reset_camera(indoors: bool) -> void:
	view.rotation.y = 0
	pitch.rotation.x = -.39
	arm.spring_length = 5.4 if indoors else 8.4

func jump() -> void:
	if movement_enabled:
		_jump_requested = true

func wave() -> void:
	_reaction = .8

func _physics_process(delta: float) -> void:
	var axis := Vector2.ZERO
	if movement_enabled:
		axis = touch_move
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
			axis.x -= 1
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
			axis.x += 1
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
			axis.y -= 1
		if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
			axis.y += 1
	axis = axis.limit_length()
	var heading := view.basis * Vector3(axis.x, 0, axis.y)
	var speed := 7.2 if Input.is_physical_key_pressed(KEY_SHIFT) else 5.2
	velocity.x = move_toward(velocity.x, heading.x * speed, delta * 27.0)
	velocity.z = move_toward(velocity.z, heading.z * speed, delta * 27.0)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	elif _jump_requested:
		velocity.y = 6.3
	_jump_requested = false
	move_and_slide()
	var motion := clampf(Vector2(velocity.x, velocity.z).length() / 5.2, 0, 1)
	if heading.length_squared() > .025:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(heading.x, heading.z), minf(1.0, delta * 13.0))
	_clock += delta * (5.0 + motion * 7.0)
	_reaction = maxf(0, _reaction - delta)
	var beat := sin(_clock) * motion if is_on_floor() else .38
	model.position.y = absf(beat) * .045
	_rig.limbs[0].rotation.x = beat * .65
	_rig.limbs[2].rotation.x = -beat * .65
	_rig.limbs[1].rotation.x = -beat * .62
	_rig.limbs[3].rotation.x = beat * .62
	_rig.limbs[3].rotation.z = -1.18 + sin(_clock * 4.0) * .22 if _reaction > 0 else 0.0
	_rig.head.rotation.z = sin(_clock * .22) * .028
