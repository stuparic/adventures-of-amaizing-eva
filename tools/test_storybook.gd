extends Node
## Provera oba izgleda bez upisa u napredak i podešavanja igrača.
const Pet := preload("res://scripts/storybook/pet.gd")
const Critter := preload("res://scripts/storybook/critter.gd")
const Animal := preload("res://scripts/animal.gd")
const Confetti := preload("res://scripts/confetti.gd")
var failed := false


func check(ok: bool, detail: String) -> void:
	if not ok:
		failed = true
		push_error(detail)


func _ready() -> void:
	Audio._muted = true
	var progress := Game.completed.duplicate(true)
	var best := Game.best.duplicate(true)
	var count := 0
	for outfit in ["classic", "flower", "bunny"]:
		Game.outfit = outfit
		var confetti := Confetti.new()
		add_child(confetti)
		confetti.start()
		for piece in confetti.get_children():
			check((piece.polygon.size() > 4) == Game.storybook, "Konfete " + outfit)
		confetti.queue_free()
		var map := preload("res://scenes/world_map.tscn").instantiate()
		add_child(map)
		if Game.storybook:
			check(map.navigator != null and map._overview == null, "Jedno ostrvo")
			for i in Game.island_count():
				map.navigator.visit(i, false)
				check(map.navigator.island == i and Game.island_of(map._selected) == Game.island_data(i), "Izbor ostrva")
		else:
			map._zoom = map.ZOOM_MIN
			map._update_overview()
			check(not map.scenery.visible and map._overview.visible, "Udaljena mapa")
			check(map._dots[0].is_visible_in_tree(), "Izbor nivoa na udaljenoj mapi")
			check(not map._sea_tweens[0].is_running(), "Zaustavljanje talasa")
			map._zoom = 1.0
			map._update_overview()
			check(map.scenery.visible and map._sea_tweens[0].is_running(), "Povratak na detaljnu mapu")
		map.get_node("UI/Izgled").pressed.emit()
		check(map._wardrobe.visible, "Izbor izgleda")
		map.queue_free()
		await get_tree().process_frame
		for i in Game.level_count():
			var data := Game.level_data(i)
			var original := Game.LEVELS[i]
			check(data.id == original.id, "Promena identiteta nivoa")
			if Game.Style.MAPS.has(data.id):
				check((data.scene == original.scene) == (outfit == "classic"), data.id)
			elif outfit == "bunny":
				continue
			if not Game.level_exists(i):
				continue
			Game.current_level = i
			var level: Node = load(data.scene).instantiate()
			add_child(level)
			await get_tree().physics_frame
			var body := level.get_node("Friend/Visual/Body")
			check((body.get_child(0) is Pet) == Game.storybook, data.id + " izgled prijatelja")
			if Game.storybook:
				check(data.friend in ["maca", "veverica", "zeka"] or Pet.COATS.has(data.friend) or data.friend in Pet.KINDS, data.id)
			for child in level.get_children():
				if child is Animal:
					var visual := child.get_node("Visual")
					check((visual.get_child(-1) is Critter) == Game.storybook, data.id + " šetač")
					check(child.collision_layer != 0 and child.get_child(0) is CollisionShape2D, data.id + " dodir")
			if level is MinigameBase:
				check(level.friend_kind == data.friend, data.id + " prijatelj")
			if level is LevelBase:
				check(level._friend_kind == data.friend, data.id + " prijatelj")
				var doll := level.get_node("Eva/Visual").get_child(-1)
				check((doll is Game.Style.Doll) == Game.storybook, data.id)
				if data.id in ["livada_1", "livada_3"]:
					check(Game.total_stars == (29 if i == 0 else 21), "Broj zvezdica " + data.id)
			count += 1
			level.queue_free()
			await get_tree().process_frame
	check(Game.completed == progress and Game.best == best, "Napredak se promenio")
	print("Storybook FAILED" if failed else "Storybook OK: %d" % count)
	get_tree().quit(1 if failed else 0)
