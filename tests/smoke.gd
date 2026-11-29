extends Node

const GAME := preload("res://scenes/game.tscn")
var failures := 0
var game: Node3D

func _ready() -> void:
	run.call_deferred()

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		printerr("FALHOU: ", description)
	else:
		print("OK: ", description)

func run() -> void:
	if OS.get_environment("PET_TEST_PROFILE").is_empty() or not OS.get_user_data_dir().begins_with(OS.get_environment("PET_TEST_PROFILE")):
		printerr("Execute tests/run.sh para usar um perfil descartável.")
		get_tree().quit(2)
		return
	Profile.set_option("fps", 60)
	game = GAME.instantiate()
	add_child(game)
	await frames(14)
	check(game.player.is_on_floor(), "avatar apoia no piso da praça")
	check(Profile.active_id() == "" and game.hud.modal_id == "", "perfil novo inicia na vila")
	await shot("vila")

	var start: Vector3 = game.player.global_position
	var stick_position: Vector2 = game.hud.stick.get_global_rect().get_center()
	touch(4, stick_position + Vector2(0, -60), true)
	await get_tree().create_timer(.5).timeout
	check(game.player.global_position.z < start.z - .5, "joystick touchscreen move o avatar")
	touch(4, stick_position, false)
	await frames(4)
	check(game.hud.stick.axis == Vector2.ZERO, "joystick é liberado ao soltar o toque")
	var camera_y: float = game.player.view.rotation.y
	touch(7, Vector2(769, 374), true)
	var drag := InputEventScreenDrag.new()
	drag.index = 7
	drag.position = Vector2(838, 375)
	drag.relative = Vector2(69, 1)
	get_viewport().push_input(drag, true)
	await get_tree().process_frame
	touch(7, drag.position, false)
	check(absf(camera_y - game.player.view.rotation.y) > .10, "gesto gira a câmera")
	game.player.reset_camera(false)
	await frames(14)
	await frames(4)
	game.hud.jumped.emit()
	await frames(10)
	check(game.player.global_position.y > .36, "botão de salto funciona")
	await frames(45)

	game.adopt("dog")
	check(Profile.active_id().is_empty(), "só é possível adotar no centro")
	game.player.global_position = PetTown.LOCATIONS.adoption.at + Vector3.UP * .08
	await frames(4)
	game.hud.interacted.emit()
	check(game.hud.modal_id == "adoption", "entrada do centro abre catálogo de adoção")
	await shot("adocao")
	game.hud.adoption_requested.emit("dog")
	check(game.pet.species == "dog" and Profile.active_id() == "dog", "adoção cria companheiro 3D")
	check(not Profile.adopt("dog"), "espécies não duplicam a mesma adoção")
	await frames(10)
	var pet_start: Vector3 = game.pet.global_position
	game.player.global_position += Vector3(3.0, 0, 3.5)
	await frames(76)
	check(game.pet.global_position.distance_to(pet_start) > 1.8, "pet acompanha o jogador")
	game.hud.called.emit()
	check(game.pet.global_position.distance_to(game.player.global_position) < 1.5, "chamar traz o pet")

	var initial: Dictionary = Profile.active_pet().needs.duplicate()
	game.hud.show_menu("care")
	await shot("cuidados")
	game.hud.care_requested.emit("feed")
	check(Profile.active_pet().needs.food > initial.food, "alimentação recarrega fome")
	check(game.hud.modal_id == "", "cuidado retorna à cena para mostrar reação")
	game.player.global_position = PetTown.HOME_DOOR
	await frames(3)
	game.hud.interacted.emit()
	await frames(15)
	check(game.indoors and game.town.inside.visible and not game.town.outside.visible, "porta troca a região e mantém o pet")
	await shot("casa")
	game.player.global_position = PetTown.LOCATIONS.bath.at + Vector3.UP * .1
	await frames(5)
	game.hud.interacted.emit()
	check(Profile.active_pet().needs.clean > initial.clean, "banheira ativa o cuidado")
	game.player.global_position = PetTown.LOCATIONS.bed.at + Vector3.UP * .1
	await frames(5)
	game.hud.interacted.emit()
	check(Profile.active_pet().friendship == 6 and PetCatalog.stage(6) == 1, "três cuidados liberam o estágio Bebê")
	check(Profile.data.tutorial.values().count(true) == 3, "primeira aventura é concluída")
	game.player.global_position = PetTown.INDOOR_ENTRY
	await frames(3)
	game.hud.interacted.emit()
	check(not game.indoors and game.player.global_position.distance_to(PetTown.HOME_DOOR) < 1.0, "portal retorna à vila")
	Profile.rename_pet("Bolinho")
	Profile.customize("Lia", 2)
	var snapshot: Dictionary = Profile.active_pet().needs.duplicate()
	check(Profile.save_data(), "perfil é salvo como JSON")
	Profile.playing = false
	Profile.load_data()
	check(Profile.data.name == "Lia" and Profile.active_pet().name == "Bolinho", "nome e adoção sobrevivem ao recarregamento")
	check(Profile.active_pet().needs == snapshot, "necessidades permanecem estáveis fora do jogo")
	check(not Profile.set_pin("1+23") and Profile.set_pin("0123") and Profile.check_pin("0123") and not Profile.check_pin("0122"), "PIN aceita apenas quatro algarismos")
	check(Profile.save_data(), "salvamento seguinte cria cópia de recuperação")
	var corrupt := FileAccess.open(Profile.PATH, FileAccess.WRITE)
	corrupt.store_string("{ arquivo incompleto")
	corrupt.close()
	Profile.load_data()
	check(Profile.active_pet().name == "Bolinho" and Profile.active_pet().needs == snapshot, "cópia recupera um perfil primário inválido")
	check(Profile.adopt("cat") and Profile.adopt("rabbit"), "gato e coelho também podem ser adotados")
	check(Profile.select_pet("cat") and game.pet.species == "cat", "troca de companheiro atualiza a cena")
	game.queue_free()
	Sound.stop()
	await get_tree().create_timer(.22).timeout
	get_tree().quit(0 if failures == 0 else 1)

func frames(count: int) -> void:
	for index in count:
		await get_tree().physics_frame

func touch(index: int, pos: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = pos
	event.pressed = pressed
	get_viewport().push_input(event, true)

func shot(id: String) -> void:
	var directory := OS.get_environment("PET_TEST_SCREENSHOTS")
	if directory.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(directory.path_join(id + ".png"))
