extends Node
## Pokreni sa --headless --fixed-fps 60. Napredak postoji samo u memoriji.
const World := preload("res://scenes/world_map.tscn")
var failed := false


func check(ok: bool, detail: String) -> void:
	if not ok:
		failed = true
		push_error(detail)


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func click(button: Button) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = button.get_global_rect().get_center()
		event.pressed = down
		get_viewport().push_input(event, true)
		await frames(1)


func _ready() -> void:
	Game.outfit = "flower"
	Game.completed = {}
	Game.best = {}
	Audio._muted = true
	var world := World.instantiate()
	add_child(world)
	await frames(4)
	var nav: Node = world.navigator
	check(world._selected == 0, "Početak")
	await click(nav.menu.next)
	await frames(48)
	check(nav.busy and world._boat.visible, "Put brodićem")
	await frames(50)
	check(nav.island == 1 and not world._boat.visible, "Iskrcavanje")
	for down in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.index = 3
		touch.pressed = down
		touch.position = Vector2(420 if down else 765, 330)
		get_viewport().push_input(touch, true)
	await frames(96)
	check(nav.island == 0, "Prevlačenje")
	await click(world.get_node("UI/Svet"))
	await frames(4)
	var grid := nav.menu.popup.find_children("*", "GridContainer", true, false)[0] as GridContainer
	check(grid.get_child_count() == Game.island_count(), "Broj ostrva")
	await click(grid.get_child(-1))
	check(nav.island == Game.island_count()-1 and not nav.menu.blocked(), "Direktan izbor")
	await click(world.get_node("UI/Friends"))
	check(nav.menu.blocked(), "Kolekcija")
	check(not nav.is_visible_in_tree() and not nav.marker.visible, "Selo skriva mapu")
	nav.menu._close()
	await frames(2)
	check(nav.is_visible_in_tree() and nav.marker.visible, "Povratak iz sela")
	await click(world.get_node("UI/Settings"))
	check(nav.menu.blocked(), "Podešavanja")
	world.queue_free()
	await frames(2)
	for level in [0, 1, 2]:
		Game.current_level = level
		Game.mark_completed(level, 5, 18)
		Game.returning_from_level = true
		world = World.instantiate()
		add_child(world)
		await frames(180)
		check(world._selected == level + 1 and not world.navigator.busy, "Otključavanje %d" % level)
		world.queue_free()
		await frames(2)
	var win := preload("res://scenes/win_screen.tscn").instantiate()
	add_child(win)
	var calls := [0]
	win.map_requested.connect(func(): calls[0] += 1)
	win.show_result(3, 10, "0:14")
	await frames(370)
	check(calls[0] == 1, "Automatski povratak")
	win.queue_free()
	await frames(2)
	print("Navigation FAILED" if failed else "Navigation OK")
	get_tree().quit(1 if failed else 0)
