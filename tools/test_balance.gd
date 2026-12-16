extends Node
const RescuePuzzle := preload("res://scripts/levels/rescue_puzzle.gd")


## Jedan prst: pusti smer na ivici, sačekaj, pa kratko dodirni skok.
func _ready() -> void:
	Game.outfit = "flower"
	Game.completed = {}
	Game.home = {}
	Audio._muted = true
	var routes := 0
	var puzzles := 0
	var failures := []
	for i in Game.level_count():
		Game.current_level = i
		var level = load(Game.level_data(i).scene).instantiate()
		if level is RescuePuzzle:
			add_child(level)
			if not await _solve(level):
				failures.append(level.rescue)
			puzzles += 1
			level.queue_free()
			await get_tree().process_frame
			continue
		if not level is LevelBase:
			level.free()
			continue
		Game.rescued_friend = ""
		add_child(level)
		var eva = level._eva
		var waiting := 0
		for tick in 2600:
			if Game.rescued_friend != "":
				break
			eva.touch.direction = 0 if eva.jump_help.edge or eva.jump_help.guiding else 1
			waiting = waiting + 1 if eva.jump_help.edge else 0
			if waiting == 10:
				eva.touch._jump_pending = true
			await get_tree().physics_frame
		if Game.rescued_friend == "":
			failures.append([i, eva.position])
		routes += 1
		level.queue_free()
		await get_tree().process_frame

	Game.current_level = 6
	var data := Game.level_data(Game.current_level)
	for count in [12, 16]:
		var memory = load(data.scene).instantiate()
		add_child(memory)
		var motifs := []
		for card in memory._cards:
			motifs.append(card.motif)
		if motifs.size() != count or not motifs.all(func(m): return motifs.count(m) == 2):
			failures.append(motifs)
		memory.queue_free()
		await get_tree().process_frame
		Game.completed[data.id] = true
	if routes != 23 or puzzles != 5 or not failures.is_empty():
		push_error("Balance: %d routes, failures %s" % [routes, failures])
		get_tree().quit(1)
		return
	print("Balance OK, 23 routes, 5 rescue puzzles, 12/16 cards")
	get_tree().quit()


## Pošalji dodir preko kamere i zaustavi test pre upisa pobede na disk.
func _solve(level: RescuePuzzle) -> bool:
	await get_tree().process_frame
	for step in level._steps_total:
		for frame in 300:
			if not level.busy: break
			await get_tree().process_frame
		if level.busy or level._targets.is_empty(): return false
		var pick := level.wanted
		var at := level._targets[pick].get_global_transform_with_canvas().origin
		if not get_viewport().get_visible_rect().has_point(at): return false
		for miss in 2:
			level._on_pick((pick+1)%level._targets.size())
			if level._steps_done != step: return false
		for down in [true,false]:
			var touch := InputEventScreenTouch.new()
			touch.index = 1
			touch.pressed = down
			touch.position = at
			get_viewport().push_input(touch,true)
		if level._steps_done != step+1: return false
	return true
