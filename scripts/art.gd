class_name PetArt
extends RefCounted

static var materials: Dictionary = {}
static var meshes: Dictionary = {}

static func material(color: Color, glow := false) -> StandardMaterial3D:
	var key := [color, glow]
	if not materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.9
		if glow:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[key] = mat
	return materials[key]

static func part(parent: Node3D, kind: String, pos: Vector3, size: Vector3, color: Color, angle := Vector3.ZERO, shadow := true, glow := false) -> MeshInstance3D:
	if not meshes.has(kind):
		match kind:
			"ball":
				var sphere := SphereMesh.new()
				sphere.radius = 0.5
				sphere.height = 1.0
				sphere.radial_segments = 14
				sphere.rings = 7
				meshes[kind] = sphere
			"rod", "cone", "hex":
				var cylinder := CylinderMesh.new()
				cylinder.top_radius = 0.03 if kind == "cone" else 0.5
				cylinder.bottom_radius = 0.5
				cylinder.height = 1.0
				cylinder.radial_segments = 6 if kind == "hex" else 14
				cylinder.rings = 0
				meshes[kind] = cylinder
			_:
				var cube := BoxMesh.new()
				cube.size = Vector3.ONE
				meshes[kind] = cube
	var instance := MeshInstance3D.new()
	instance.mesh = meshes[kind]
	instance.material_override = material(color, glow)
	instance.position = pos
	instance.rotation_degrees = angle
	instance.scale = size
	if not shadow:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance

static func hinge(parent: Node3D, at: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = at
	parent.add_child(pivot)
	return pivot

static func person(root: Node3D, outfit: int) -> Dictionary:
	var palettes := [["#f8ad57", "#6878b6", "#b47745"], ["#9c7fd1", "#5a719a", "#7e5033"], ["#67c4ac", "#534879", "#934b39"], ["#e47e95", "#66559b", "#593b31"]]
	var shirt := Color.html(palettes[outfit][0])
	var pants := Color.html(palettes[outfit][1])
	var hair := Color.html(palettes[outfit][2])
	var skin := Color("#ffcf9d")
	var cream := Color("#fff0d4")
	var ink := Color("#433951")
	part(root, "ball", Vector3(0, .88, 0), Vector3(.61, .66, .40), shirt)
	part(root, "ball", Vector3(0, .83, -.21), Vector3(.43, .49, .22), Color("#db7d84"))
	part(root, "ball", Vector3(0, .76, -.32), Vector3(.29, .21, .10), Color("#f6b189"))
	var limbs: Array[Node3D] = []
	for side in [-1, 1]:
		var leg := hinge(root, Vector3(side * .155, .55, 0))
		part(leg, "ball", Vector3(0, -.20, 0), Vector3(.24, .45, .23), pants)
		part(leg, "ball", Vector3(0, -.43, .055), Vector3(.29, .21, .41), cream)
		part(leg, "ball", Vector3(0, -.40, .09), Vector3(.28, .16, .34), Color("#c16d65"))
		var arm := hinge(root, Vector3(side * .28, 1.02, 0))
		part(arm, "ball", Vector3(side * .075, -.09, 0), Vector3(.235, .31, .25), shirt)
		part(arm, "ball", Vector3(side * .103, -.26, 0), Vector3(.18, .25, .18), skin)
		limbs.append(leg)
		limbs.append(arm)
	var head := hinge(root, Vector3(0, 1.27, 0))
	part(head, "ball", Vector3(0, .26, 0), Vector3(.73, .68, .68), skin)
	part(head, "ball", Vector3(0, .41, -.105), Vector3(.77, .59, .67), hair)
	part(head, "ball", Vector3(-.16, .51, .21), Vector3(.50, .22, .36), hair, Vector3(0, 0, 20))
	part(head, "ball", Vector3(.17, .55, .21), Vector3(.33, .19, .29), hair, Vector3(0, 0, -25))
	for side in [-1, 1]:
		part(head, "ball", Vector3(side * .35, .23, 0), Vector3(.14, .18, .14), skin)
		part(head, "ball", Vector3(side * .135, .28, .311), Vector3(.089, .126, .05), ink)
		part(head, "ball", Vector3(side * .135 - .012, .30, .336), Vector3(.026, .032, .017), Color.WHITE, Vector3.ZERO, false)
		part(head, "ball", Vector3(side * .223, .188, .274), Vector3(.10, .06, .025), Color("#ef9b8d"))
	part(head, "ball", Vector3(0, .166, .331), Vector3(.108, .047, .025), Color("#944d53"))
	return {"head": head, "limbs": limbs}

static func animal(root: Node3D, id: String) -> Dictionary:
	var spec: Dictionary = PetCatalog.SPECIES[id]
	var base := Color.html(spec.color)
	var accent := Color.html(spec.accent)
	var cream := Color("#fff2e0")
	var dark := Color("#49384d")
	part(root, "ball", Vector3(0, .36, -.13), Vector3(.61, .58, .81), base)
	part(root, "ball", Vector3(0, .32, .16), Vector3(.39, .46, .32), cream)
	var legs: Array[Node3D] = []
	for x in [-.18, .18]:
		for z in [-.36, .10]:
			var leg := hinge(root, Vector3(x, .26, z))
			part(leg, "ball", Vector3(0, -.131, .035), Vector3(.23, .266, .33), base.lightened(.18))
			legs.append(leg)
	var head := hinge(root, Vector3(0, .56, .28))
	part(head, "ball", Vector3(0, .155, 0), Vector3(.74, .62, .64), base)
	for side in [-1, 1]:
		var ear := Vector3(side * .258, .37, -.012)
		if id == "dog":
			part(head, "ball", ear + Vector3(side * .063, -.11, .012), Vector3(.30, .57, .23), base.darkened(.17), Vector3(0, 0, side * 24))
		elif id == "cat":
			part(head, "cone", ear + Vector3(0, .133, 0), Vector3(.30, .34, .29), base, Vector3(0, 0, -side * 19))
			part(head, "cone", ear + Vector3(0, .127, .109), Vector3(.17, .22, .087), accent, Vector3(0, 0, -side * 19))
		else:
			part(head, "ball", ear + Vector3(side * -.052, .19, -.019), Vector3(.238, .70, .20), base, Vector3(-7, 0, -side * 13))
			part(head, "ball", ear + Vector3(side * -.052, .22, .064), Vector3(.119, .52, .067), accent, Vector3(-7, 0, -side * 13))
		part(head, "ball", Vector3(side * .157, .205, .27), Vector3(.112, .148, .064), dark)
		part(head, "ball", Vector3(side * .157 - .016, .235, .298), Vector3(.033, .039, .024), Color.WHITE, Vector3.ZERO, false)
		part(head, "ball", Vector3(side * .218, .119, .254), Vector3(.122, .062, .042), accent)
		part(head, "ball", Vector3(side * .074, .098, .286), Vector3(.229, .167, .142), cream)
	part(head, "ball", Vector3(0, .135, .36), Vector3(.129, .081, .078), dark if id == "dog" else Color("#b86e83"))
	part(root, "rod", Vector3(0, .479, .135), Vector3(.40, .075, .39), Color("#79bfaf"))
	part(root, "ball", Vector3(0, .44, .33), Vector3(.16, .16, .067), Color("#f6c64d"))
	var tail := hinge(root, Vector3(0, .33, -.44))
	match id:
		"dog":
			part(tail, "ball", Vector3(0, .14, -.16), Vector3(.175, .45, .17), base, Vector3(-40, 0, 0))
		"cat":
			part(tail, "ball", Vector3(0, .20, -.19), Vector3(.15, .61, .16), base, Vector3(-38, 0, 0))
			part(tail, "ball", Vector3(0, .45, -.28), Vector3(.16, .22, .16), accent)
		"rabbit":
			part(tail, "ball", Vector3(0, .065, -.075), Vector3(.29, .30, .28), cream)
	return {"head": head, "legs": legs, "tail": tail}

static func animate_pet(rig: Dictionary, id: String, clock: float, motion: float) -> void:
	var beat := sin(clock * (10.0 if id == "rabbit" else 12.0))
	rig.head.rotation.z = sin(clock * 2.0) * .07
	rig.head.rotation.x = beat * .085 * motion
	rig.tail.rotation.y = sin(clock * (11.0 if id == "dog" else 4.0)) * (.24 + motion * .24)
	for index in rig.legs.size():
		rig.legs[index].rotation.x = beat * motion * (.84 if index in [0, 3] else -.84)
