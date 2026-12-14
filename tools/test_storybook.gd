extends Node
## Provera oba izgleda bez upisa u napredak i podešavanja igrača.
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
		var map := preload("res://scenes/world_map.tscn").instantiate()
		add_child(map)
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
			if level is LevelBase:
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
