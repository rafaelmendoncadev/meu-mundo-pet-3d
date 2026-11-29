class_name PetTown
extends Node3D

const INDOOR := Vector3(66, 0, 0)
const START := Vector3(0, .10, 7.6)
const HOME_DOOR := Vector3(-6.0, .10, .60)
const INDOOR_ENTRY := Vector3(66, .10, 4.7)
const LOCATIONS := {
	"adoption": {"at": Vector3(6.2, 0, .65), "radius": 2.55, "name": "Centro de adoção", "action": "Conhecer os pets", "icon": "paw"},
	"home": {"at": HOME_DOOR, "radius": 2.25, "name": "Minha casa", "action": "Entrar em casa", "icon": "home"},
	"plaza": {"at": Vector3(0, 0, 1.6), "radius": 1.8, "name": "Praça das Patinhas", "action": "Ler a placa", "icon": "info"},
	"exit": {"at": INDOOR_ENTRY, "radius": 1.5, "name": "Portal da vila", "action": "Voltar à vila", "icon": "map"},
	"kitchen": {"at": INDOOR + Vector3(-3.1, 0, -.55), "radius": 2.6, "name": "Cantinho do lanche", "action": "Alimentar", "icon": "food"},
	"bath": {"at": INDOOR + Vector3(3.3, 0, -.50), "radius": 2.55, "name": "Cantinho do banho", "action": "Dar banho", "icon": "bath"},
	"bed": {"at": INDOOR + Vector3(0, 0, -1.9), "radius": 2.2, "name": "Cantinho da amizade", "action": "Fazer carinho", "icon": "heart"},
}
const GRASS := Color("#9cd88d")
const INK := Color("#453d5a")
const IVORY := Color("#fff0d3")
const MINT := Color("#76c4ad")
const GOLD := Color("#ffcf73")
const ROSE := Color("#df858c")
const PERIWINKLE := Color("#9a97d9")
const TIMBER := Color("#c98a66")
const LILAC := Color("#a695d3")

var outside: Node3D
var inside: Node3D
var _residents: Dictionary = {}
var _sun: DirectionalLight3D
var _clock := 0.0
var _sign_font := FontVariation.new()

func _ready() -> void:
	_sign_font.base_font = PetSkin.FONT
	_sign_font.variation_opentype = {2003265652: 900}
	outside = PetArt.hinge(self, Vector3.ZERO)
	inside = PetArt.hinge(self, INDOOR)
	_build_sky()
	_build_village()
	_build_home()
	_batch(outside)
	_batch(inside)
	_build_residents()
	inside.hide()

func set_region(indoors: bool) -> void:
	outside.visible = not indoors
	inside.visible = indoors

func set_quality(detail: bool) -> void:
	_sun.shadow_enabled = detail

func _process(delta: float) -> void:
	if not outside.visible:
		return
	_clock += delta
	var index := 0
	for record in _residents.values():
		var phase := _clock + index * 3.0
		record.node.rotation.y = sin(phase * .34) * .60
		record.node.position.y = .055 + absf(sin(phase * 1.8)) * (.08 if record.id == "rabbit" else .032)
		PetArt.animate_pet(record.rig, record.id, phase, .15)
		index += 1

func update_residents(pets: Dictionary) -> void:
	for id in _residents:
		_residents[id].node.visible = not pets.has(id)

func _build_sky() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("#b4e1f6")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("#fff8fd")
	world.environment.ambient_light_sky_contribution = 0.0
	world.environment.ambient_light_energy = .35
	add_child(world)
	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-55, -35, 0)
	_sun.light_color = Color("#fff0d2")
	_sun.light_energy = .38
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 32
	add_child(_sun)

func _build_village() -> void:
	_box(outside, Vector3(0, -.48, -2), Vector3(37, .96, 31), GRASS, true)
	_box(outside, Vector3(0, -1.19, -2), Vector3(37, .48, 31), Color("#71b891"))
	_box(outside, Vector3(0, -1.49, -4), Vector3(170, .12, 170), Color("#88ccd9"))
	for position in [Vector3(-18.6, .80, -2), Vector3(18.6, .80, -2)]:
		_collider(outside, position, Vector3(.55, 2.0, 32))
	for position in [Vector3(0, .80, -17.6), Vector3(0, .80, 13.6)]:
		_collider(outside, position, Vector3(37, 2.0, .55))
	_box(outside, Vector3(0, .02, -.9), Vector3(3.2, .04, 27), Color("#d9ba91"))
	_box(outside, Vector3(0, .024, .14), Vector3(24.0, .048, 2.42), Color("#e4c8a1"))
	_box(outside, Vector3(0, .043, -.9), Vector3(2.70, .04, 26.95), Color("#f6dbad"))
	_box(outside, Vector3(0, .046, .14), Vector3(23.95, .04, 1.99), Color("#f6dbad"))
	for row in range(-7, 9):
		_box(outside, Vector3(-1.14, .068, row * 1.48), Vector3(.23, .016, .62), Color("#e9c798"))
		_box(outside, Vector3(1.14, .068, row * 1.48 + .28), Vector3(.23, .016, .62), Color("#e9c798"))
	_rod(outside, Vector3(0, .033, 2.62), Vector3(8.25, .081, 6.4), Color("#dec3a1"))
	_rod(outside, Vector3(0, .072, 2.62), Vector3(7.89, .031, 6.02), Color("#ffe6b8"))
	_paw(outside, Vector3(0, .103, 4.30), .67, Color("#e6c08f"), true)
	_build_fountain()
	_build_house_front()
	_build_adoption()
	_plaque(outside, Vector3(-2.25, 0, 5.0), "PRAÇA DAS\nPATINHAS", Color("#89beaa"))
	for x in [-12.0, -9.6, 9.6, 12.0]:
		_fence(Vector3(x, 0, 1.6))
	for x in [-15.6, -10.5, -5.25, 5.25, 10.5, 15.6]:
		_fence(Vector3(x, 0, -15.6), 4.5)
	for p in [Vector3(-3.8, 0, 2.5), Vector3(3.8, 0, 2.5), Vector3(-8.7, 0, 2.0), Vector3(9.05, 0, 2.0), Vector3(-2.0, 0, -7.0), Vector3(2.0, 0, -7.0)]:
		_lamp(p)
	_bench(Vector3(-3.0, 0, .64), 24)
	_bench(Vector3(3.0, 0, .64), -24)
	_scenery()
	_label(outside, "VILA DAS PATINHAS", Vector3(0, 3.95, -10.35), .0086, INK)
	_box(outside, Vector3(0, 3.90, -10.54), Vector3(5.0, .66, .25), MINT)
	for s in [-1, 1]:
		_rod(outside, Vector3(2.62 * s, 1.97, -10.60), Vector3(.36, 3.95, .36), MINT)
		_ball(outside, Vector3(2.62 * s, 4.15, -10.60), Vector3(.55, .49, .55), GOLD)

func _build_fountain() -> void:
	var center := Vector3(0, 0, 1.84)
	_rod(outside, center + Vector3(0, .18, 0), Vector3(2.48, .37, 2.48), Color("#aaa6d1"))
	_rod(outside, center + Vector3(0, .415, 0), Vector3(2.32, .17, 2.32), Color("#c9c1ef"))
	_rod(outside, center + Vector3(0, .509, 0), Vector3(2.06, .058, 2.06), Color("#6bcddf"))
	_rod(outside, center + Vector3(0, .55, 0), Vector3(.57, .82, .57), Color("#a8a6d8"))
	_ball(outside, center + Vector3(0, .96, 0), Vector3(.69, .18, .69), Color("#ddd5f4"))
	_paw(outside, center + Vector3(0, 1.14, .035), .76, Color("#ffe3a2"))
	for i in 9:
		var angle := i * TAU / 9.0
		var p := center + Vector3(cos(angle) * .50, .63, sin(angle) * .50)
		_ball(outside, p, Vector3(.095, .16, .095), Color("#e2fbfa"))
	_collider(outside, center + Vector3(0, .20, 0), Vector3(1.75, .45, 1.75))

func _build_house_front() -> void:
	var house := PetArt.hinge(outside, Vector3(-6.1, 0, -3.4))
	_box(house, Vector3(0, .18, .20), Vector3(5.65, .36, 4.92), Color("#dfb49a"))
	_box(house, Vector3(0, 1.47, 0), Vector3(4.90, 2.65, 4.05), Color("#ffd9bf"), true)
	_roof(house, 5.4, 4.48, 2.78, ROSE)
	_box(house, Vector3(-1.20, 3.82, -.73), Vector3(.71, 1.05, .68), Color("#b96673"))
	_box(house, Vector3(-1.20, 4.41, -.73), Vector3(.87, .23, .82), Color("#a45c71"))
	_door(house, Vector3(0, .29, 2.05), Color("#ce7885"))
	for side in [-1, 1]:
		_window(house, Vector3(1.49 * side, 1.51, 2.064), Color("#e78e95"))
		_box(house, Vector3(1.49 * side, .83, 2.24), Vector3(1.25, .25, .39), Color("#c68373"))
		for index in 3:
			_ball(house, Vector3(1.49 * side + .35 * (index - 1), 1.025, 2.30), Vector3(.24, .23, .24), GOLD if index == 1 else ROSE)
	_step(house, Vector3(0, .093, 2.96), 2.0)
	_sign(house, Vector3(0, 3.06, 2.40), "MINHA CASA", ROSE, 2.91, .5, .0041)

func _build_adoption() -> void:
	var center := PetArt.hinge(outside, Vector3(6.1, 0, -3.45))
	_box(center, Vector3(0, .15, .4), Vector3(6.7, .30, 5.68), Color("#e4b792"))
	_box(center, Vector3(0, 1.48, -.23), Vector3(5.95, 2.82, 4.10), Color("#ffe7ae"), true)
	_roof(center, 6.58, 4.56, 2.90, Color("#73bda7"))
	_box(center, Vector3(0, 2.04, 2.35), Vector3(6.15, .22, .92), Color("#e19675"))
	for band in 13:
		_box(center, Vector3((band - 6) * .467, 2.11, 2.37), Vector3(.464, .22, .98), GOLD if band % 2 == 0 else IVORY, false, Vector3(-11, 0, 0))
	_door(center, Vector3(0, .24, 1.86), Color("#6cb69e"))
	for s in [-1, 1]:
		_window(center, Vector3(s * 1.88, 1.38, 1.87), MINT)
		_rod(center, Vector3(s * 2.75, 1.02, 2.62), Vector3(.25, 1.80, .25), Color("#f2bb74"))
	_step(center, Vector3(0, .074, 3.51), 3.0)
	_sign(center, Vector3(0, 3.11, 2.32), "CENTRO DE ADOÇÃO", Color("#78b9a1"), 4.59, .67, .0058)
	_paw(center, Vector3(0, 3.80, 2.40), .63, Color("#ffe197"))
	for p in [Vector3(-2.49, 0, 3.63), Vector3(2.58, 0, 3.66)]:
		_rod(center, p + Vector3(0, .21, 0), Vector3(.55, .41, .55), ROSE)
		_ball(center, p + Vector3(0, .57, 0), Vector3(.78, .49, .64), MINT)
		_ball(center, p + Vector3(0, .80, .10), Vector3(.32, .29, .28), GOLD)

func _build_residents() -> void:
	var index := 0
	for id in PetCatalog.SPECIES:
		var pet := PetArt.hinge(outside, Vector3(4.42 + index * 1.73, .04, 1.67))
		pet.scale = Vector3.ONE * .83
		_residents[id] = {"id": id, "node": pet, "rig": PetArt.animal(pet, id)}
		index += 1

func _build_home() -> void:
	_box(inside, Vector3(0, -.32, 0), Vector3(17, .64, 16), Color("#f1d4ac"), true)
	for index in range(-8, 9):
		_box(inside, Vector3(index * .96, .008, 0), Vector3(.024, .016, 15.9), Color("#e3bd96"), false)
	_box(inside, Vector3(0, 1.4, -5.3), Vector3(12, 2.80, .22), Color("#f4c9d6"), true)
	for x in [-5.91, 5.91]:
		_box(inside, Vector3(x, 1.39, -.37), Vector3(.20, 2.78, 10.1), Color("#f4c9d6"), true)
		_box(inside, Vector3(x, .18, -.37), Vector3(.24, .29, 10.13), IVORY)
	_box(inside, Vector3(0, .18, -5.15), Vector3(11.82, .29, .12), IVORY)
	_collider(inside, Vector3(0, .8, 5.67), Vector3(12.15, 1.6, .25), 4)
	_collider(inside, Vector3(-5.91, .8, 5.05), Vector3(.23, 1.6, .93), 4)
	_collider(inside, Vector3(5.91, .8, 5.05), Vector3(.23, 1.6, .93), 4)
	for x in [-3.6, 3.6]:
		_window(inside, Vector3(x, 1.88, -5.12), ROSE)
	_sign(inside, Vector3(0, 2.05, -5.13), "LAR DOCE LAR", ROSE, 2.85, .52, .0043)
	_rod(inside, Vector3(0, .023, 1.1), Vector3(5.0, .043, 4.15), Color("#d6a8cf"))
	_rod(inside, Vector3(0, .049, 1.1), Vector3(4.57, .014, 3.77), Color("#ead2e7"))
	_paw(inside, Vector3(0, .065, 1.11), 1.82, Color("#c792c7"), true)
	_box(inside, Vector3(-3.55, .45, -2.32), Vector3(2.48, .88, .97), Color("#f3a68b"), true)
	_box(inside, Vector3(-3.55, .94, -2.32), Vector3(2.63, .16, 1.10), IVORY)
	for i in 3:
		_ball(inside, Vector3(-4.2 + i * .44, 1.12, -2.12), Vector3(.26, .25, .27), ROSE)
	_rod(inside, Vector3(-3.22, .093, -.55), Vector3(.68, .19, .68), ROSE)
	_rod(inside, Vector3(-3.22, .195, -.55), Vector3(.53, .044, .53), Color("#e5a664"))
	_plaque(inside, Vector3(-4.5, 0, -1.15), "LANCHES", ROSE)
	_rod(inside, Vector3(3.55, .34, -1.82), Vector3(2.66, .67, 1.61), Color("#9ccccf"), true)
	_rod(inside, Vector3(3.55, .68, -1.82), Vector3(2.73, .20, 1.70), IVORY)
	_rod(inside, Vector3(3.55, .795, -1.82), Vector3(2.26, .052, 1.33), Color("#7fcde1"))
	for i in 5:
		_ball(inside, Vector3(3.10 + i * .22, .86 + .07 * (i % 2), -1.84), Vector3(.32, .25, .27), Color("#dcf6f7"))
	_plaque(inside, Vector3(4.52, 0, -.72), "BANHO", MINT)
	_rod(inside, Vector3(0, .18, -2.58), Vector3(2.35, .36, 1.71), PERIWINKLE)
	_rod(inside, Vector3(0, .37, -2.54), Vector3(1.91, .18, 1.29), Color("#ffc9cb"))
	_ball(inside, Vector3(.42, .47, -2.75), Vector3(.87, .25, .69), IVORY)
	_rod(inside, Vector3(.0, .067, 4.66), Vector3(2.62, .13, 1.14), MINT)
	_paw(inside, Vector3(0, .147, 4.66), .64, IVORY, true)

func _scenery() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1221
	var trees := [
		Vector3(-14.0, 0, 7.6), Vector3(-12.4, 0, 0), Vector3(-11.7, 0, -8.0), Vector3(-15.1, 0, -5.4),
		Vector3(-8.3, 0, -10.1), Vector3(-5.1, 0, -10.0), Vector3(5.0, 0, -10.2), Vector3(9.1, 0, -9.3),
		Vector3(12.7, 0, -7.1), Vector3(15.3, 0, -4.6), Vector3(13.55, 0, 1.1), Vector3(11.6, 0, 8.2),
		Vector3(-16.0, 0, -13.7), Vector3(-9.8, 0, -14.6), Vector3(10.8, 0, -14.4), Vector3(16.2, 0, -13.4),
	]
	for i in trees.size():
		var palette := [Color("#83c3a5"), Color("#a3c981"), Color("#eca7b2"), Color("#a8a5d9")]
		_tree(trees[i], palette[i % palette.size()], rng.randf_range(.79, 1.19))
	for i in 60:
		var x := rng.randf_range(-17.0, 17.0)
		var z := rng.randf_range(-14.4, 11.4)
		if absf(x) < 4.15 or (absf(x) < 10.0 and z > -6.9 and z < 2.1):
			continue
		_flower(Vector3(x, 0, z), GOLD if i % 3 == 0 else (IVORY if i % 3 == 1 else ROSE))
	for side in [-1, 1]:
		for i in 8:
			var x: float = (4.6 + float(i) * .6) * side
			_flower(Vector3(x, 0, 2.94 + sin(i * .75) * .22), IVORY if i % 2 == 0 else ROSE)
		for i in 5:
			var x: float = (10.5 + i * 3.8) * side
			_ball(outside, Vector3(x, -1.0, -21.6 - i * 2.0), Vector3(15.3, 8.2 + i % 3 * 2.0, 10.9), Color("#87c4b1") if i % 2 == 0 else Color("#a4ceb0"))
	for side in [-1, 1]:
		for i in 6:
			var x: float = side * (3.2 + sin(i * .9) * .52)
			var z: float = 6.1 + i * .86
			_flower(Vector3(x, 0, z), [GOLD, ROSE, IVORY][i % 3])
		_rod(outside, Vector3(side * 5.96, .012, 7.91), Vector3(2.9, .012, 1.81), Color("#b7dc99"))
		for i in 7:
			_flower(Vector3(side * (5.13 + i * .28), 0, 7.59 + cos(i) * .42), [ROSE, IVORY, GOLD][i % 3])
	for p in [Vector3(-10, 10, -24), Vector3(5, 11.1, -33), Vector3(20, 9.4, -25), Vector3(-25, 11.5, -28)]:
		for index in 4:
			PetArt.part(outside, "ball", p + Vector3(index * 1.07, sin(index * 1.34) * .4, 0), Vector3(2.25, 1.22, 1.04), Color("#edfaff"), Vector3.ZERO, false, true)

func _tree(at: Vector3, color: Color, size: float) -> void:
	var tree := PetArt.hinge(outside, at)
	tree.scale = Vector3.ONE * size
	_rod(tree, Vector3(0, 1.04, 0), Vector3(.48, 2.1, .49), TIMBER)
	_collider(tree, Vector3(0, 1.0, 0), Vector3(.45, 2, .45))
	_ball(tree, Vector3(0, 2.68, .02), Vector3(2.72, 2.64, 2.60), color)
	_ball(tree, Vector3(-.83, 2.29, .17), Vector3(1.63, 1.68, 1.66), color.darkened(.055))
	_ball(tree, Vector3(.81, 2.52, -.16), Vector3(1.73, 1.75, 1.78), color.lightened(.10))
	_ball(tree, Vector3(.12, 3.32, -.06), Vector3(1.48, 1.46, 1.47), color.lightened(.08))

func _flower(at: Vector3, color: Color) -> void:
	_rod(outside, at + Vector3(0, .14, 0), Vector3(.049, .28, .049), Color("#65aa79"), false)
	_ball(outside, at + Vector3(.055, .135, 0), Vector3(.18, .065, .10), Color("#79bf81"), false)
	_ball(outside, at + Vector3(0, .26, 0), Vector3(.21, .09, .22), color, false)
	_ball(outside, at + Vector3(0, .31, 0), Vector3(.088, .052, .087), Color("#f4bc68"), false)

func _lamp(at: Vector3) -> void:
	_rod(outside, at + Vector3(0, .105, 0), Vector3(.43, .21, .43), LILAC)
	_rod(outside, at + Vector3(0, 1.04, 0), Vector3(.13, 1.94, .13), LILAC)
	PetArt.part(outside, "ball", at + Vector3(0, 2.06, 0), Vector3(.47, .48, .47), Color("#ffecae"), Vector3.ZERO, false, true)
	_ball(outside, at + Vector3(0, 2.322, 0), Vector3(.15, .16, .15), LILAC)

func _fence(at: Vector3, length := 2.32) -> void:
	for y in [.29, .65]:
		_box(outside, at + Vector3(0, y, 0), Vector3(length, .145, .15), IVORY, false)
	for i in 5:
		_box(outside, at + Vector3((i - 2) * length * .22, .44, .03), Vector3(.13, .88, .16), IVORY, false)
		_ball(outside, at + Vector3((i - 2) * length * .22, .89, .03), Vector3(.17, .17, .17), IVORY, false)

func _bench(at: Vector3, angle: float) -> void:
	var bench := PetArt.hinge(outside, at)
	bench.rotation_degrees.y = angle
	_box(bench, Vector3(0, .43, 0), Vector3(1.52, .16, .42), Color("#d79d81"))
	_box(bench, Vector3(0, .68, -.21), Vector3(1.52, .22, .11), Color("#e3af8d"))
	for side in [-1, 1]:
		_box(bench, Vector3(side * .52, .19, 0), Vector3(.13, .40, .35), PERIWINKLE)

func _window(root: Node3D, at: Vector3, trim: Color) -> void:
	_box(root, at, Vector3(1.23, 1.04, .13), trim)
	_box(root, at + Vector3(0, 0, .085), Vector3(1.07, .86, .059), Color("#a3d9df"))
	_box(root, at + Vector3(0, 0, .132), Vector3(.07, .88, .04), IVORY)
	_box(root, at + Vector3(0, .035, .132), Vector3(1.07, .065, .04), IVORY)
	_box(root, at + Vector3(0, -.50, .16), Vector3(1.30, .13, .30), trim)

func _door(root: Node3D, at: Vector3, color: Color) -> void:
	_box(root, at + Vector3(0, .787, 0), Vector3(1.31, 1.57, .19), color.darkened(.22))
	_box(root, at + Vector3(0, .771, .10), Vector3(1.11, 1.51, .11), color)
	_ball(root, at + Vector3(0, 1.15, .17), Vector3(.44, .39, .09), Color("#bfe8e9"))
	_ball(root, at + Vector3(.38, .63, .196), Vector3(.125, .125, .095), GOLD)

func _roof(root: Node3D, width: float, depth: float, y: float, color: Color) -> void:
	var pitch := 26.0
	var half := width * .5
	var span := half / cos(deg_to_rad(pitch))
	var rise := half * tan(deg_to_rad(pitch))
	var points := PackedVector3Array([
		Vector3(-half, y, depth * .5), Vector3(half, y, depth * .5), Vector3(0, y + rise, depth * .5),
		Vector3(half, y, -depth * .5), Vector3(-half, y, -depth * .5), Vector3(0, y + rise, -depth * .5),
	])
	var wedge := SurfaceTool.new()
	wedge.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in [2, 1, 0, 5, 4, 3, 3, 1, 2, 5, 3, 2, 0, 4, 5, 0, 5, 2]:
		wedge.add_vertex(points[j])
	wedge.generate_normals()
	var gable := MeshInstance3D.new()
	gable.mesh = wedge.commit()
	gable.material_override = PetArt.material(color.lightened(.32))
	root.add_child(gable)
	for side in [-1, 1]:
		var slope := Vector3(0, 0, -side * pitch)
		_box(root, Vector3(side * half * .52, y + rise * .56, 0), Vector3(span + .36, .22, depth + .45), color, false, slope)
		for i in 7:
			_box(root, Vector3(side * half * .52, y + rise * .56 + .10, (i - 3) * depth / 7), Vector3(span + .37, .095, .087), color.lightened(.13), false, slope)
	_box(root, Vector3(0, y + rise + .16, 0), Vector3(.26, .22, depth + .47), color.darkened(.13), false)

func _step(root: Node3D, at: Vector3, width: float) -> void:
	_box(root, at, Vector3(width, .18, .7), Color("#efd3a9"))

func _plaque(root: Node3D, at: Vector3, words: String, color: Color) -> void:
	_box(root, at + Vector3(0, .55, 0), Vector3(.13, 1.11, .12), TIMBER, false)
	_sign(root, at + Vector3(0, .98, .04), words, color, 1.49, .59, .0031)

func _sign(root: Node3D, at: Vector3, words: String, color: Color, width: float, height: float, pixels: float) -> void:
	_box(root, at, Vector3(width, height, .17), color.darkened(.1), false)
	_box(root, at + Vector3(0, 0, .087), Vector3(width - .12, height - .10, .04), color, false)
	_label(root, words, at + Vector3(0, 0, .128), pixels, INK)

func _label(root: Node3D, words: String, at: Vector3, pixels: float, color: Color) -> void:
	var label := Label3D.new()
	label.text = words
	label.position = at
	label.font = _sign_font
	label.font_size = 55
	label.pixel_size = pixels
	label.modulate = color
	label.outline_size = 0
	root.add_child(label)

func _paw(root: Node3D, at: Vector3, size: float, color: Color, flat := false) -> void:
	var paw := PetArt.hinge(root, at)
	paw.scale = Vector3.ONE * size
	if flat:
		paw.rotation_degrees.x = -90
	_ball(paw, Vector3(0, -.12, 0), Vector3(.54, .43, .10), color, false)
	for i in 4:
		var x := (i - 1.5) * .21
		_ball(paw, Vector3(x, .18 + (.083 if i in [1, 2] else 0.0), .007), Vector3(.17, .22, .10), color, false)

func _box(root: Node3D, at: Vector3, size: Vector3, color: Color, solid := false, rotation := Vector3.ZERO) -> void:
	PetArt.part(root, "box", at, size, color, rotation, solid)
	if solid:
		_collider(root, at, size)

func _ball(root: Node3D, at: Vector3, size: Vector3, color: Color, shadow := true) -> void:
	PetArt.part(root, "ball", at, size, color, Vector3.ZERO, shadow)

func _rod(root: Node3D, at: Vector3, size: Vector3, color: Color, solid := false) -> void:
	PetArt.part(root, "rod", at, size, color, Vector3.ZERO, solid)
	if solid:
		_collider(root, at, size)

func _collider(root: Node3D, at: Vector3, size: Vector3, layer := 1) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = layer
	body.position = at
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	root.add_child(body)

func _batch(region: Node3D) -> void:
	var buckets := {}
	var origin := region.global_transform.affine_inverse()
	for node in region.find_children("*", "MeshInstance3D", true, false):
		var key := [node.mesh, node.material_override, node.cast_shadow]
		if not buckets.has(key):
			buckets[key] = []
		buckets[key].append(node)
	for key in buckets:
		var members: Array = buckets[key]
		if members.size() <= 2:
			continue
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = key[0]
		batch.instance_count = members.size()
		for i in members.size():
			batch.set_instance_transform(i, origin * members[i].global_transform)
			members[i].hide()
			members[i].queue_free()
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = batch
		instance.material_override = key[1]
		instance.cast_shadow = key[2]
		region.add_child(instance)
