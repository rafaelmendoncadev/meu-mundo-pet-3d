class_name PetHUD
extends CanvasLayer

signal interacted
signal jumped
signal called
signal care_requested(action: String)
signal adoption_requested(id: String)
signal selection_requested(id: String)
signal camera_dragged(delta: Vector2)
signal modal_changed(is_open: bool)

const UI = preload("res://scripts/skin.gd")

var root: Control
var overlay: Control
var sheet: Panel
var modal_id := ""
var stick: PetStick
var _cam_fingers: Dictionary = {}
var _avatar_name: Label
var _region: Label
var _objective: Label
var _goal: Label
var _task_panel: Panel
var _task_icons: Array[TextureRect] = []
var _context: Panel
var _context_title: Label
var _context_action: Label
var _context_icon: TextureRect
var _dock_buttons: Array[Button] = []
var _travel_controls: Array[Control] = []
var _badge: Panel
var _badge_name: Label
var _badge_face: TextureRect
var _bars: Dictionary = {}
var _toast: Panel
var _toast_label: Label
var _toast_icon: TextureRect
var _toast_timer := 0.0
var _modal_body: Control
var _pet_details: Label
var _pet_friendship: Label
var _modal_bars: Dictionary = {}
var _name_box: LineEdit
var _map_you: Panel
var _map_inside: Label
var world_pos := Vector3.ZERO
var indoors := false

func _ready() -> void:
	root = Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UI.theme()
	_top()
	_bottom()
	_toast = UI.panel(root, Rect2(-251, -217, 502, 54), UI.CREAM, 20, Vector2(.5, 1), true)
	_toast_icon = UI.image(_toast, Rect2(12, 11, 32, 32), "spark", Color("#9b6cb6"))
	_toast_label = UI.label(_toast, Rect2(53, 0, 438, 54), "", 19)
	_toast.hide()

func _top() -> void:
	var brand := UI.panel(root, Rect2(22, 20, 285, 72), UI.NAVY, 22, Vector2.ZERO, true, Color("#555875"))
	UI.panel(brand, Rect2(10, 10, 52, 52), Color("#ffe1a4"), 16)
	UI.image(brand, Rect2(9, 8, 54, 54), "avatar")
	UI.label(brand, Rect2(73, 10, 184, 31), "Meu Mundo Pet 3D", 23, UI.CREAM)
	_avatar_name = UI.label(brand, Rect2(74, 42, 192, 21), "", 15, Color("#ddddf0"))
	_task_panel = UI.panel(root, Rect2(-218, 20, 436, 75), UI.CREAM, 21, Vector2(.5, 0), true, Color("#fffdf4"))
	UI.panel(_task_panel, Rect2(10, 11, 53, 53), UI.LAVENDER, 16)
	UI.image(_task_panel, Rect2(21, 22, 32, 32), "spark", Color("#7655a0"))
	_goal = UI.label(_task_panel, Rect2(75, 10, 340, 21), "PRIMEIRA AVENTURA", 13, Color("#735ba0"))
	_objective = UI.label(_task_panel, Rect2(74, 33, 354, 29), "", 20)
	for i in 3:
		var mark := UI.image(_task_panel, Rect2(334 + i * 27, 13, 24, 24), ["food", "bath", "heart"][i], Color("#b1a8bb"))
		_task_icons.append(mark)
		_task_icons[i].hide()
	var dock := UI.panel(root, Rect2(-271, 20, 249, 72), Color("#363d5a"), 22, Vector2(1, 0), true)
	_dock_buttons.append(UI.button(dock, Rect2(8, 9, 105, 54), "Pets", "paw", func(): show_menu("pets"), UI.LAVENDER, UI.INK, 15))
	_dock_buttons.append(UI.button(dock, Rect2(119, 9, 57, 54), "", "map", func(): show_menu("map"), Color("#535d7c"), UI.CREAM, 15))
	_dock_buttons[-1].accessibility_name = "Mapa da vila"
	_dock_buttons.append(UI.button(dock, Rect2(184, 9, 57, 54), "", "gear", func(): show_menu("settings"), Color("#535d7c"), UI.CREAM, 15))
	var place := UI.panel(root, Rect2(23, 103, 285, 38), Color(.19, .22, .34, .87), 13)
	UI.image(place, Rect2(9, 7, 25, 25), "map", Color("#ffe2a5"))
	_region = UI.label(place, Rect2(41, 0, 234, 38), "", 17, UI.CREAM)
	_badge = UI.panel(root, Rect2(-271, 103, 249, 117), UI.CREAM, 20, Vector2(1, 0), true)
	UI.panel(_badge, Rect2(10, 9, 70, 70), UI.LAVENDER, 16)
	_badge_face = UI.image(_badge, Rect2(7, 7, 76, 76), "dog")
	_badge_name = UI.label(_badge, Rect2(91, 8, 148, 29), "", 19)
	_bars = _needs(_badge, Vector2(91, 43), 144, 18, false)
	var badge_button := Button.new()
	badge_button.flat = true
	badge_button.accessibility_name = "Cuidados do pet"
	UI.at(badge_button, _badge, Rect2(0, 0, 249, 117))
	badge_button.pressed.connect(func(): show_menu("care"))
	_dock_buttons.append(badge_button)

func _bottom() -> void:
	stick = PetStick.new()
	UI.at(stick, root, Rect2(35, -177, 143, 143), Vector2(0, 1))
	var move_label := UI.panel(root, Rect2(53, -35, 108, 27), Color(.18, .22, .32, .82), 12, Vector2(0, 1))
	UI.label(move_label, Rect2(0, 0, 108, 27), "MOVER", 13, UI.CREAM, Vector2.ZERO, HORIZONTAL_ALIGNMENT_CENTER)
	_context = UI.panel(root, Rect2(-190, -109, 380, 84), UI.CREAM, 22, Vector2(.5, 1), true)
	UI.panel(_context, Rect2(10, 11, 62, 62), UI.MINT, 17)
	_context_icon = UI.image(_context, Rect2(22, 22, 39, 39), "paw", UI.INK)
	_context_title = UI.label(_context, Rect2(86, 10, 259, 25), "", 16, Color("#68718a"))
	_context_action = UI.label(_context, Rect2(86, 34, 257, 37), "", 24)
	UI.image(_context, Rect2(331, 27, 33, 32), "right", UI.INK)
	var context_click := Button.new()
	context_click.flat = true
	context_click.accessibility_name = "Interagir com este local"
	UI.at(context_click, _context, Rect2(0, 0, 380, 84))
	context_click.pressed.connect(func(): interacted.emit())
	_dock_buttons.append(context_click)
	_context.hide()
	var actions := Control.new()
	actions.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.at(actions, root, Rect2(-268, -144, 246, 111), Vector2.ONE)
	_travel_controls.assign([stick, move_label, actions, _context])
	var call_button := UI.button(actions, Rect2(0, 40, 131, 60), "Chamar", "call", func(): called.emit(), UI.NAVY, UI.CREAM, 20)
	_dock_buttons.append(call_button)
	var jump_button := UI.button(actions, Rect2(146, 9, 100, 91), "", "arrow", func(): jumped.emit(), UI.GOLD, UI.INK, 29)
	jump_button.accessibility_name = "Pular"
	var arrow: TextureRect = jump_button.get_child(0)
	arrow.position.y = 9
	arrow.size = Vector2(36, 36)
	UI.label(jump_button, Rect2(0, 45, 100, 32), "Pular", 19, UI.INK, Vector2.ZERO, HORIZONTAL_ALIGNMENT_CENTER)
	_dock_buttons.append(jump_button)

func _needs(parent: Control, at: Vector2, width: float, spacing: int, titles: bool) -> Dictionary:
	var bars := {}
	var index := 0
	for key in PetCatalog.NEEDS:
		var need: Array = PetCatalog.NEEDS[key]
		var icon_size := 31 if titles else 17
		var rail_x := 120 if titles else 23
		var rail_height := 13 if titles else 9
		var row := at + Vector2(0, index * spacing)
		var color := Color.html(need[2])
		UI.image(parent, Rect2(row, Vector2.ONE * icon_size), need[1], color.darkened(.14))
		if titles:
			UI.label(parent, Rect2(row + Vector2(35, 0), Vector2(84, 30)), need[0], 15)
		var rail := UI.panel(parent, Rect2(row + Vector2(rail_x, (icon_size - rail_height) * .5), Vector2(width - rail_x, rail_height)), Color("#e9e3e7"), 6)
		var fill := UI.panel(rail, Rect2(0, 0, width - rail_x, rail_height), color, 6)
		bars[key] = [fill, width - rail_x]
		index += 1
	return bars

func _update_bars(bars: Dictionary, pet: Dictionary) -> void:
	for key in bars:
		var bar: Array = bars[key]
		bar[0].size.x = bar[1] * float(pet.needs[key]) / 100.0

func refresh() -> void:
	_avatar_name.text = Profile.data.name
	_region.text = "Minha casa" if indoors else "Vila das Patinhas"
	var id := Profile.active_id()
	var pet := Profile.active_pet()
	_badge.visible = not id.is_empty()
	var done: int = Profile.data.tutorial.values().count(true)
	_goal.text = "PRIMEIRA AVENTURA" if done < 3 else "AVENTURA CONCLUÍDA"
	_objective.text = "Visite o Centro de Adoção" if id.is_empty() else ("Cuide do seu novo amigo" if done < 3 else "Explore a vila com seu pet")
	for index in 3:
		_task_icons[index].visible = not id.is_empty()
		var completed: bool = Profile.data.tutorial.values()[index]
		_task_icons[index].modulate = Color("#568f71") if completed else Color("#b6a8be")
	if id.is_empty():
		return
	_badge_name.text = pet.name
	_badge_face.texture = UI.TEXTURES[id]
	_update_bars(_bars, pet)
	if modal_id == "care" and is_instance_valid(_pet_details):
		var stage := PetCatalog.stage(pet.friendship)
		_pet_details.text = PetCatalog.STAGES[stage]
		_pet_friendship.text = "Amizade %d" % pet.friendship
		_update_bars(_modal_bars, pet)

func set_context(spot: Dictionary) -> void:
	_context.visible = spot.size() > 0 and modal_id.is_empty()
	if spot.is_empty():
		return
	_context_title.text = spot.name
	_context_action.text = spot.action
	_context_icon.texture = UI.TEXTURES[spot.icon]

func toast(words: String, icon := "spark") -> void:
	_toast_label.text = words
	_toast_icon.texture = UI.TEXTURES[icon]
	_toast_timer = 3.25
	_toast.show()
	_toast.move_to_front()

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		_toast.modulate.a = clampf(_toast_timer * 3.8, 0, 1)
		if _toast_timer <= 0.0:
			_toast.hide()
	if modal_id == "map" and is_instance_valid(_map_you):
		_map_you.visible = not indoors
		_map_inside.visible = indoors
		_map_you.position = Vector2(334 + world_pos.x * 15, clampf(144 + world_pos.z * 7.4, 12, 244))

func _input(event: InputEvent) -> void:
	if not is_instance_valid(root) or not modal_id.is_empty():
		return
	if event is InputEventScreenTouch:
		if event.pressed and stick.get_global_rect().grow(14).has_point(event.position) and stick.finger == -1:
			stick.finger = event.index
			stick.point_at(event.position)
			get_viewport().set_input_as_handled()
		elif event.index == stick.finger and not event.pressed:
			stick.clear()
			get_viewport().set_input_as_handled()
		elif event.pressed:
			_cam_fingers[event.index] = not _on_button(event.position)
		else:
			_cam_fingers.erase(event.index)
	elif event is InputEventScreenDrag:
		if event.index == stick.finger:
			stick.point_at(event.position)
			get_viewport().set_input_as_handled()
		elif _cam_fingers.get(event.index, false):
			camera_dragged.emit(event.relative)
	elif event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and stick.get_global_rect().has_point(event.position):
				stick.finger = -2
				stick.point_at(event.position)
				get_viewport().set_input_as_handled()
			elif not event.pressed and stick.finger == -2:
				stick.clear()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		if stick.finger == -2:
			stick.point_at(event.position)
		elif event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			camera_dragged.emit(event.relative)

func _on_button(at: Vector2) -> bool:
	for button in _dock_buttons:
		if button.is_visible_in_tree() and button.get_global_rect().has_point(at):
			return true
	return false

func clear_input() -> void:
	stick.clear()
	_cam_fingers.clear()

func close_menu() -> void:
	if is_instance_valid(overlay):
		overlay.hide()
		overlay.queue_free()
		overlay = null
	modal_id = ""
	for control in _travel_controls:
		control.show()
	_context.hide()
	clear_input()
	modal_changed.emit(false)

func show_menu(id: String) -> void:
	if id == "care" and Profile.active_id().is_empty():
		id = "pets"
	if is_instance_valid(overlay):
		overlay.hide()
		overlay.queue_free()
	modal_id = id
	clear_input()
	for control in _travel_controls:
		control.hide()
	modal_changed.emit(true)
	overlay = ColorRect.new()
	overlay.color = Color(.16, .17, .28, .58)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var width := 930 if id in ["adoption", "pets"] else 740
	var height := 483 if id in ["adoption", "pets"] else 444
	sheet = UI.panel(overlay, Rect2(-width * .5, -height * .5, width, height), UI.CREAM, 28, Vector2(.5, .5), true, Color("#fffdf7"))
	var headings := {
		"adoption": ["MORADA DOS PETS", "Centro de adoção", "Escolha um amigo para levar para sua casa.", "paw"],
		"pets": ["LAR DOCE LAR", "Meus pets", "Escolha quem vai acompanhar você pela vila.", "paw"],
		"care": ["CANTINHO DO CUIDADO", "Cuide do seu pet", "Pequenos gestos fazem uma grande amizade.", "heart"],
		"map": ["CONHEÇA OS ARREDORES", "Mapa da vila", "Siga as trilhas para visitar cada cantinho.", "map"],
		"settings": ["DO SEU JEITO", "Configurações", "Ajuste o som, a imagem e seu avatar.", "gear"],
		"avatar": ["SEU PERSONAGEM", "Meu avatar", "Escolha um apelido e uma combinação de cores.", "person"],
		"parental": ["ÁREA DOS RESPONSÁVEIS", "Proteção por PIN", "Proteja esta área com quatro algarismos.", "info"],
		"guide": ["PRAÇA DAS PATINHAS", "Bem-vindo à vila!", "Aqui cada patinha encontra um lugar para chamar de lar.", "home"],
	}
	var heading: Array = headings[id]
	UI.panel(sheet, Rect2(23, 25, 66, 66), UI.LAVENDER, 21)
	UI.image(sheet, Rect2(36, 38, 40, 40), heading[3], Color("#735a9d"))
	UI.label(sheet, Rect2(104, 18, width - 185, 27), heading[0], 13, Color("#735a9d"))
	UI.label(sheet, Rect2(102, 43, width - 185, 48), heading[1], 36)
	UI.label(sheet, Rect2(26, 98, width - 54, 30), heading[2], 18, UI.MUTED)
	UI.button(sheet, Rect2(width - 75, 24, 50, 48), "", "close", close_menu, UI.LAVENDER, UI.INK, 15)
	_modal_body = Control.new()
	_modal_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.at(_modal_body, sheet, Rect2(25, 145, width - 50, height - 170))
	match id:
		"adoption", "pets":
			_cards(id == "adoption")
		"care":
			_care()
		"map":
			_map()
		"settings":
			_settings()
		"avatar":
			_avatar()
		"parental":
			_parental()
		"guide":
			_guide()
	refresh()

func _cards(adoption: bool) -> void:
	var index := 0
	for id in PetCatalog.SPECIES:
		var spec: Dictionary = PetCatalog.SPECIES[id]
		var owned: bool = Profile.data.pets.has(id)
		var card := UI.panel(_modal_body, Rect2(index * 296, 0, 284, 312), Color("#fffdf7"), 22, Vector2.ZERO, false, Color("#e9e1e4"))
		var tint := Color.html(spec.back)
		var backdrop := UI.panel(card, Rect2(9, 9, 266, 125), tint, 17)
		UI.image(backdrop, Rect2(62, -18, 140, 149), id)
		UI.image(backdrop, Rect2(16, 16, 26, 26), "spark", Color("#ab82aa"))
		UI.image(backdrop, Rect2(221, 78, 26, 26), "spark", Color("#ab82aa"))
		var words: String = Profile.data.pets[id].name if owned else spec.name
		UI.label(card, Rect2(16, 141, 250, 33), words, 26)
		UI.label(card, Rect2(17, 174, 250, 23), spec.label + "  ·  " + spec.personality, 15, UI.MUTED)
		var description := UI.label(card, Rect2(17, 201, 246, 48), spec.description if adoption or owned else "Encontre este amigo no Centro de Adoção.", 15, UI.MUTED)
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if adoption and not owned:
			UI.button(card, Rect2(11, 255, 262, 47), "Adotar", "paw", func(): adoption_requested.emit(id), Color("#b2dfbe"), UI.INK, 15)
		elif owned:
			var selected: bool = Profile.active_id() == id
			UI.button(card, Rect2(11, 255, 262, 47), "Cuidar" if selected else "Me acompanhar", "heart", func(): selection_requested.emit(id), tint, UI.INK, 15)
		else:
			UI.button(card, Rect2(11, 255, 262, 47), "Ver no mapa", "map", func(): show_menu("map"), Color("#f1edf2"), UI.INK, 15)
		index += 1

func _care() -> void:
	var pet := Profile.active_pet()
	var id := Profile.active_id()
	var spec: Dictionary = PetCatalog.SPECIES[id]
	var card := UI.panel(_modal_body, Rect2(0, 1, 299, 272), Color.html(spec.back), 20)
	UI.image(card, Rect2(6, 0, 95, 95), id)
	UI.label(card, Rect2(98, 9, 192, 34), pet.name, 25)
	_pet_details = UI.label(card, Rect2(98, 44, 192, 21), "", 15, UI.MUTED)
	_pet_friendship = UI.label(card, Rect2(98, 65, 192, 21), "", 15, UI.MUTED)
	_modal_bars = _needs(card, Vector2(15, 88), 268, 36, true)
	var field := _edit(card, Rect2(12, 213, 163, 46), pet.name, "Nome do pet")
	UI.button(card, Rect2(181, 213, 107, 46), "Salvar", "", func():
		Profile.rename_pet(field.text)
		toast("O novo nome foi salvo!", "check")
		show_menu("care")
	, UI.CREAM, UI.INK, 14)
	var index := 0
	for action in PetCatalog.ACTIONS:
		var entry: Array = PetCatalog.ACTIONS[action]
		var fill: Color = [UI.GOLD, Color("#bfe4ee"), Color("#f4c6db"), UI.LAVENDER][index]
		UI.button(_modal_body, Rect2(321, 4 + index * 64, 365, 52), entry[0], entry[1], func(): care_requested.emit(action), fill, UI.INK, 16)
		index += 1

func _map() -> void:
	var map_panel := UI.panel(_modal_body, Rect2(0, 0, 690, 270), Color("#d9ead1"), 24, Vector2.ZERO, false, Color("#c2d8bd"))
	UI.panel(map_panel, Rect2(330, 14, 29, 240), Color("#f8e6c3"), 12)
	UI.panel(map_panel, Rect2(96, 141, 502, 33), Color("#f8e6c3"), 13)
	UI.panel(map_panel, Rect2(294, 113, 100, 91), Color("#ffeece"), 31)
	_map_place(map_panel, Rect2(114, 87, 151, 49), "Minha casa", "home", Color("#f2bec2"))
	_map_place(map_panel, Rect2(415, 87, 251, 49), "Centro de Adoção", "paw", Color("#b4dfbb"))
	_map_place(map_panel, Rect2(252, 13, 186, 39), "Praça das Patinhas", "spark", Color("#f9daa2"))
	_map_you = UI.panel(map_panel, Rect2(0, 0, 20, 20), Color("#57538e"), 12, Vector2.ZERO, true, UI.CREAM)
	var legend := UI.panel(map_panel, Rect2(15, 218, 226, 38), Color("#f4f6e8"), 12)
	UI.panel(legend, Rect2(10, 11, 16, 16), Color("#57538e"), 10)
	UI.label(legend, Rect2(37, 0, 181, 38), "Você está aqui", 16)
	_map_inside = UI.label(legend, Rect2(33, 0, 193, 38), "Dentro de casa", 16)
	_map_inside.hide()

func _map_place(parent: Control, area: Rect2, words: String, icon: String, color: Color) -> void:
	var badge := UI.panel(parent, area, color, 14)
	UI.image(badge, Rect2(7, (area.size.y - 24) * .5, 24, 24), icon, UI.INK)
	UI.label(badge, Rect2(35, 0, area.size.x - 39, area.size.y), words, 15)

func _settings() -> void:
	_slider("Música", "music", 0)
	_slider("Efeitos sonoros", "effects", 60)
	UI.button(_modal_body, Rect2(0, 132, 209, 52), "Meu avatar", "person", func(): show_menu("avatar"), UI.LAVENDER, UI.INK)
	UI.button(_modal_body, Rect2(223, 132, 196, 52), "Área parental", "info", func(): show_menu("parental"), UI.GOLD, UI.INK)
	UI.button(_modal_body, Rect2(431, 132, 259, 52), "Como jogar", "map", func(): show_menu("guide"), UI.MINT, UI.INK)
	var quality: String = "Imagem: com sombras" if Profile.data.options.quality == 1 else "Imagem: leve"
	var rate: String = "Limite: %d FPS" % Profile.data.options.fps
	UI.button(_modal_body, Rect2(0, 199, 322, 54), quality, "", func():
		Profile.set_option("quality", 1 - Profile.data.options.quality)
		show_menu("settings")
	, Color("#f1ebf3"), UI.INK)
	UI.button(_modal_body, Rect2(344, 199, 346, 54), rate, "", func():
		Profile.set_option("fps", 60 if Profile.data.options.fps == 30 else 30)
		show_menu("settings")
	, Color("#f1ebf3"), UI.INK)

func _slider(words: String, key: String, row: int) -> void:
	UI.label(_modal_body, Rect2(0, row, 199, 48), words, 19)
	var bar := HSlider.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = Profile.data.options[key]
	bar.accessibility_name = words
	bar.add_theme_stylebox_override("slider", UI.style(Color("#e8dfea"), 8))
	bar.add_theme_stylebox_override("grabber_area", UI.style(Color("#aea3d5"), 8))
	UI.at(bar, _modal_body, Rect2(202, row + 6, 407, 33))
	var value := UI.label(_modal_body, Rect2(622, row, 68, 48), "%d%%" % bar.value, 18, UI.INK, Vector2.ZERO, HORIZONTAL_ALIGNMENT_CENTER)
	bar.value_changed.connect(func(level: float):
		value.text = "%d%%" % level
		Profile.set_option(key, int(level))
	)

func _edit(parent: Control, area: Rect2, text: String, place: String) -> LineEdit:
	var field := LineEdit.new()
	field.text = text
	field.placeholder_text = place
	field.accessibility_name = place
	field.max_length = 18
	UI.at(field, parent, area)
	field.text_submitted.connect(func(_text: String): field.release_focus())
	return field

func _avatar() -> void:
	_name_box = _edit(_modal_body, Rect2(0, 15, 382, 50), Profile.data.name, "Seu apelido")
	UI.button(_modal_body, Rect2(396, 15, 295, 50), "Salvar apelido", "check", func():
		Profile.customize(_name_box.text, Profile.data.outfit)
		toast("Apelido salvo!", "check")
	, UI.MINT, UI.INK)
	UI.label(_modal_body, Rect2(0, 83, 687, 33), "Cor da roupa", 20)
	var outfits := [["Pêssego", "#ffc98b"], ["Lavanda", "#d4baf2"], ["Hortelã", "#a7dfc6"], ["Framboesa", "#f4b6ce"]]
	for i in outfits.size():
		var choice: Array = outfits[i]
		UI.button(_modal_body, Rect2(i * 174, 130, 160, 65), choice[0], "person", func():
			Profile.customize(_name_box.text, i)
			toast("Visual atualizado!", "spark")
		, Color.html(choice[1]), UI.INK)

func _parental() -> void:
	var exists: bool = not Profile.data.options.pin_hash.is_empty()
	UI.label(_modal_body, Rect2(0, 0, 682, 34), "Digite o PIN para entrar." if exists else "Crie um PIN para a área parental.", 20)
	var pin := _edit(_modal_body, Rect2(0, 51, 282, 53), "", "PIN de quatro algarismos")
	pin.max_length = 4
	pin.secret = true
	pin.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	var message := UI.label(_modal_body, Rect2(0, 123, 683, 100), "", 19, UI.MUTED)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.button(_modal_body, Rect2(300, 51, 391, 53), "Entrar" if exists else "Criar PIN", "check", func():
		var accepted: bool = Profile.check_pin(pin.text) if exists else Profile.set_pin(pin.text)
		message.text = "Área liberada. O jogo é offline. O perfil é guardado apenas neste dispositivo." if accepted else ("PIN incorreto. Tente de novo." if exists else "Use quatro algarismos de 0 a 9.")
		if accepted:
			pin.clear()
			pin.release_focus()
	, UI.LAVENDER, UI.INK)

func _guide() -> void:
	var rows := [
		["arrow", "Ande pela vila com o joystick à esquerda. Arraste no cenário para girar a câmera."],
		["paw", "Aproxime-se do Centro de Adoção e toque em Conhecer os pets."],
		["heart", "Toque no retrato do seu pet para alimentar, dar banho, brincar ou fazer carinho."],
	]
	for i in rows.size():
		var row := UI.panel(_modal_body, Rect2(0, i * 75, 690, 64), Color("#f1e9f5"), 18)
		UI.image(row, Rect2(11, 13, 37, 37), rows[i][0], Color("#755e9a"))
		var line := UI.label(row, Rect2(61, 0, 607, 64), rows[i][1], 18)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
