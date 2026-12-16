extends Node
## godot --headless --path . tools/test_controls.tscn

var failed := false


func check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)


func finger(id: int, pos: Vector2, down: bool, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = pos
	event.pressed = down
	event.canceled = canceled
	get_viewport().push_input(event, true)


func drag(id: int, pos: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = pos
	get_viewport().push_input(event, true)


func _ready() -> void:
	# Bez upisa u korisnička podešavanja zvuka.
	Audio._muted = true
	var level := preload("res://scenes/levels/livada_1.tscn").instantiate()
	level.get_node("TouchControls").ready.connect(func(): level.get_node("TouchControls").show())
	add_child(level)
	const Pad := preload("res://scripts/touch_controls.gd")
	var pad := level.get_node("TouchControls") as Pad
	var eva := level.get_node("Eva") as CharacterBody2D
	check("↑" in level.get_node("HUD").banner.text, "Uputstvo za dodir")
	for i in 45:
		await get_tree().physics_frame
	check(eva.is_on_floor(), "Eva nije na tlu")
	var right: Vector2 = pad._pad + Vector2.RIGHT * pad._radius
	var left: Vector2 = pad._pad - Vector2.RIGHT * pad._radius
	var jump: Vector2 = pad._jump
	check(jump.y + pad._radius * 1.14 < pad.root.size.y, "Skok izlazi iz ekrana")
	finger(5, jump, true)
	finger(5, jump, false, true)
	check(not pad.consume_jump(), "Otkazan dodir pokreće skok")
	finger(3, right, true)
	finger(7, jump, true)
	for i in 6:
		await get_tree().physics_frame
	check(eva.velocity.x > 0 and eva.velocity.y < 0, "Trčanje i skok")
	drag(3, pad._pad)
	check(pad.direction == 1, "Nestabilan smer na sredini")
	drag(3, left)
	drag(7, jump - Vector2(80, 100))
	for i in 2:
		await get_tree().physics_frame
	check(eva.velocity.x < 0 and pad.jump_held, "Promena smera u skoku")
	finger(3, left, false, true)
	check(pad.direction == 0 and pad.jump_held, "Otkazan pogrešan dodir")
	get_tree().paused = true
	get_tree().paused = false
	check(not pad.jump_held, "Skok ostao posle pauze")
	for i in 90:
		await get_tree().physics_frame
	finger(0, jump, true)
	finger(0, jump, false)
	for i in 2:
		await get_tree().physics_frame
	check(eva.velocity.y < 0 and not pad.consume_jump(), "Kratak skok")
	eva.set("power", "double_jump")
	for i in 15:
		await get_tree().physics_frame
	finger(1, jump, true)
	for i in 2:
		await get_tree().physics_frame
	check(eva.velocity.y < -320, "Drugi skok")
	finger(1, jump, false)
	eva.call("enter_water", true)
	eva.velocity.y = 0
	finger(4, jump, true)
	for i in 4:
		await get_tree().physics_frame
	check(eva.velocity.y < 0, "Plivanje")
	finger(4, jump, false)
	eva.call("fall_out")
	check(not eva.call("is_in_water") and eva.position == Game.checkpoint_position, "Povratak iz vode")
	Input.action_press("move_right")
	finger(2, left, true)
	pad.hide()
	check(pad.direction == 0, "Smer ostao posle sakrivanja")
	for i in 2:
		await get_tree().physics_frame
	check(eva.velocity.x > 0, "Dodir je ugasio kretanje sa tastature")
	Input.action_release("move_right")
	level.queue_free()
	await get_tree().process_frame
	var touch_mode := PauseMgr._tap_to_resume
	PauseMgr._tap_to_resume = true
	PauseMgr.pause_game()
	PauseMgr.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(get_tree().paused and PauseMgr.is_paused_by_us(), "Nastavak pre dodira")
	PauseMgr.resume_game()
	check(not get_tree().paused, "Nastavak posle pauze")
	PauseMgr._tap_to_resume = touch_mode
	print("Controls FAILED" if failed else "Controls OK")
	get_tree().quit(1 if failed else 0)
