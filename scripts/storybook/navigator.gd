extends Node2D
## Kamera prati samo prelaz između susednih ostrva. Pregled sveta služi
## za direktan skok, bez putovanja preko svih ostrva između njih.
const WAVE := preload("res://scenes/wave.svg")
const Menu := preload("res://scripts/storybook/map_menu.gd")
const Confetti := preload("res://scripts/confetti.gd")
const DISTANCE := 1640.0
const FOOT := Vector2(0, -78)

@onready var map: Node = get_parent()
@onready var camera: Camera2D = map.camera
@onready var marker: Node2D = map.eva_marker
var menu: Menu
var island := 0
var busy := false
var groups: Array[Array] = []
var _land: Node2D
var _finger := -1
var _start: Vector2
var _time := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	camera.position_smoothing_enabled = false
	camera.position = Vector2.ZERO
	map.get_node("Ocean").hide()
	map.get_node("Sky/Bg").color = Color("88dce9")
	for cloud in ["Cloud1", "Cloud2", "Cloud3"]:
		map.get_node(cloud).hide()
	map._boat.hide()
	map._boat.scale = Vector2(1.85, 1.4)
	map._boat.position = Vector2(6, 9)
	for i in Game.island_count():
		groups.append([])
	for level in Game.level_count():
		var group := Game.ISLANDS.find(Game.island_of(level))
		groups[group].append(level)
		map._add_dot(level)
		map._dots[level].hide()
	island = Game.ISLANDS.find(Game.island_of(map._selected))
	menu = Menu.new()
	add_child(menu)
	_land = _build_land(island)
	_fit()
	get_viewport().size_changed.connect(_fit)
	_arrive(map._selected)
	if not Game.map_greeted and Game.new_unlock == -1:
		Game.map_greeted = true
		Audio.greeting("welcome")
	var next := Game.new_unlock
	Game.new_unlock = -1
	if next == map._selected + 1 and Game.level_unlocked(next) and Game.level_exists(next):
		_celebrate(next)


func _fit() -> void:
	var size := get_viewport_rect().size
	var z := maxf(0.1, minf((size.y - 104.0) / 550.0, size.x * 0.78 / 800.0))
	camera.zoom = Vector2.ONE * z
	queue_redraw()


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 147
	for i in 310:
		var p := Vector2(rng.randf_range(-2100, 2100), rng.randf_range(-450, 450))
		var r := rng.randf_range(7, 17)
		var extent := Vector2(3.42, 0.82) * r
		draw_texture_rect(WAVE, Rect2(p + Vector2(-0.93, 0.48)*r, extent), false, Color("ffffff65"))


func _build_land(index: int) -> Node2D:
	var root := Node2D.new()
	add_child(root)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2030 + index
	var art: Node2D = map.story_island(index, rng)
	art.position.y = 21
	root.add_child(art)
	var levels := groups[index]
	var last := Vector2.ZERO
	for k in levels.size():
		var level: int = levels[k]
		var dot: Node2D = map._dots[level]
		dot.reparent(root, false)
		var x := lerpf(-206, 206, float(k) / (levels.size() - 1)) if levels.size() > 1 else 0.0
		dot.position = Vector2(x, 18)
		if levels.size() == 3 and k == 1:
			dot.position.y = 115
		dot.scale = Vector2.ONE * 1.18
		dot.show()
		if k > 0:
			var line := Line2D.new()
			line.width = 12
			line.default_color = Color("ffcf62") if Game.level_unlocked(level) else Color("fff8e6ba")
			line.points = PackedVector2Array([last, dot.position])
			root.add_child(line)
		last = dot.position
	return root


func destination(index: int) -> int:
	var last: int = groups[index][0]
	for level in groups[index]:
		if Game.level_unlocked(level):
			last = level
			if not Game.level_completed(level):
				break
	return last


func _arrive(level: int) -> void:
	map._selected = level
	marker.position = map._dots[level].global_position + FOOT
	map._boat.hide()
	map._update_selection()
	menu.refresh()
	busy = false


func visit(index: int, sail := true) -> void:
	if busy or index < 0 or index >= groups.size() or index == island:
		return
	busy = true
	var target := destination(index)
	var other := _build_land(index)
	if sail:
		var direction := signf(index - island)
		other.position.x = direction * DISTANCE
		var start := marker.position
		var finish: Vector2 = map._dots[target].global_position + FOOT
		var trip := create_tween()
		trip.tween_method(func(t: float):
			var progress := smoothstep(0, 1, t)
			camera.position.x = progress * other.position.x
			marker.position = start.lerp(finish, progress)
			marker.position.y += 156 * sin(PI * t) + 6 * sin(TAU * 3 * t)
			marker.rotation = sin(TAU * 3 * t) * 0.055
			map._boat.visible = t > 0.06 and t < 0.96
		, 0.0, 1.0, 1.5)
		await trip.finished
		marker.rotation = 0
	# Sačuvaj dugmad za ponovni dolazak na ostrvo.
	for level in groups[island]:
		map._dots[level].hide()
		map._dots[level].reparent(map, false)
	_land.hide()
	_land.queue_free()
	_land = other
	_land.position = Vector2.ZERO
	camera.position = Vector2.ZERO
	island = index
	_arrive(target)


func _celebrate(next: int) -> void:
	busy = true
	await get_tree().create_timer(0.32).timeout
	if not Game.same_island(map._selected, next):
		busy = false
		await visit(island + 1)
	busy = true
	var dot: Node2D = map._dots[next]
	var lock := Node2D.new()
	dot.add_child(lock)
	lock.add_child(map._dot_circle(32, Color("f5eaf8")))
	map._add_lock(lock)
	var unlock := lock.create_tween().set_parallel(true)
	unlock.tween_property(lock, "position:y", -48, 0.46)
	unlock.tween_property(lock, "modulate:a", 0.0, 0.46)
	unlock.chain().tween_callback(lock.queue_free)
	var pieces := Confetti.new()
	map.get_node("UI").add_child(pieces)
	pieces.start()
	var cleanup := pieces.create_tween()
	cleanup.tween_interval(2.1)
	cleanup.tween_property(pieces, "modulate:a", 0.0, 0.5)
	cleanup.tween_callback(pieces.queue_free)
	Audio.play("heart")
	var start := marker.position
	var end := dot.global_position + FOOT
	var walk := create_tween()
	walk.tween_property(dot, "scale", Vector2.ONE * 1.62, 0.2)
	walk.tween_property(dot, "scale", Vector2.ONE * 1.18, 0.18)
	if start.distance_to(end) > 2:
		walk.tween_method(func(t: float):
			marker.position = start.lerp(end, t) - Vector2(0, absf(sin(PI * 4 * t)) * 13)
		, 0.0, 1.0, 0.95)
	await walk.finished
	_arrive(next)


func play() -> void:
	if busy:
		return
	if not Game.level_unlocked(map._selected):
		map._selected = map._first_playable()
	map._enter_level()


func _process(delta: float) -> void:
	if busy or not visible:
		return
	_time += delta
	marker.position.y = map._dots[map._selected].global_position.y + FOOT.y + sin(_time * 3) * 4
	map._dots[map._selected].scale = Vector2.ONE * (1.22 + sin(_time * 4) * 0.055)


func _input(event: InputEvent) -> void:
	if busy or map._entering or menu.blocked():
		_finger = -1
		return
	if event is InputEventScreenTouch:
		if event.canceled:
			_finger = -1
		else:
			_pointer(event.index, event.position, event.pressed)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.device != InputEvent.DEVICE_ID_EMULATION:
			_pointer(-2, event.position, event.pressed)


func _pointer(id: int, pos: Vector2, down: bool) -> void:
	if down:
		if _finger != -1 or menu.on_button(pos):
			return
		_finger = id
		_start = pos
	elif _finger == id:
		_finger = -1
		var distance := pos - _start
		if absf(distance.x) > 74 and absf(distance.x) > absf(distance.y) * 1.4:
			visit(island + (1 if distance.x < 0 else -1))
		elif distance.length() < 35:
			var point := get_viewport().get_canvas_transform().affine_inverse() * pos
			for level in groups[island]:
				var dot: Node2D = map._dots[level]
				var diff := point - dot.global_position
				if absf(diff.x) < 85 and diff.y > -128 and diff.y < 86:
					if Game.level_unlocked(level):
						map._selected = level
						map._enter_level()
					else:
						map._shake(dot)
						Audio.play("land")
					break


func _unhandled_input(event: InputEvent) -> void:
	if busy or map._entering or menu.blocked():
		return
	if event.is_action_pressed("move_left"):
		visit(island - 1)
	elif event.is_action_pressed("move_right"):
		visit(island + 1)
	elif event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		play()
