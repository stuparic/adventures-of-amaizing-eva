extends Node

const Friend := preload("res://scenes/friend.tscn")
const Atlas := preload("res://scenes/overview_flower.webp")
const INK := Color("543663")
const PINK := Color("cb427b")
const PURPLE := Color("7853ab")
const TEAL := Color("187e92")

@onready var nav: Node = get_parent()
@onready var map: Node = nav.map
@onready var ui: CanvasLayer = map.get_node("UI")
var popup: ColorRect
var play_button: Button
var prev: Button
var next: Button
var buttons: Array[Button] = []


func _ready() -> void:
	map.title.hide()
	map.info.hide()
	_bar("Svet", "SVET", Vector2(18, 16), 156, TEAL, _world, "globe")
	_bar("Izgled", "IZGLED", Vector2(188, 16), 184, PINK, map._wardrobe.show, "flower")
	_bar("Friends", "PRIJATELJI", Vector2(-338, 16), 222, PURPLE, _friends, "paw")
	_bar("Settings", "", Vector2(-98, 16), 80, TEAL, _settings, "gear")
	prev = _bar("Previous", "", Vector2(32, -49), 98, PURPLE, func(): nav.visit(nav.island - 1), "left", 98)
	next = _bar("Next", "", Vector2(-130, -49), 98, PURPLE, func(): nav.visit(nav.island + 1), "right", 98)
	play_button = _bar("Play", "IGRAJ", Vector2(-185, -96), 370, PINK, nav.play, "play", 82)
	play_button.add_theme_font_size_override("font_size", 30)
	ui.get_node("Header").offset_top = 18
	ui.get_node("Header").add_theme_color_override("font_color", INK)


func _bar(id: String, title: String, pos: Vector2, width: int, color: Color,
		action: Callable, icon: String, height := 68) -> Button:
	var b := _button(ui, title, Vector2(width, height), color)
	b.name = id
	var anchor := Control.PRESET_TOP_LEFT
	if pos.x < 0:
		anchor = Control.PRESET_TOP_RIGHT
	if icon == "play":
		anchor = Control.PRESET_CENTER_BOTTOM
	elif icon in ["left", "right"]:
		anchor = Control.PRESET_CENTER_LEFT if icon == "left" else Control.PRESET_CENTER_RIGHT
	b.set_anchors_preset(anchor)
	b.offset_left = pos.x
	b.offset_top = pos.y
	b.offset_right = pos.x + width
	b.offset_bottom = pos.y + height
	if title:
		b.text = "      " + title
	b.draw.connect(_icon.bind(b, icon))
	b.pressed.connect(func():
		if nav.busy or blocked():
			return
		action.call()
	)
	buttons.append(b)
	return b


func _icon(b: Button, kind: String) -> void:
	var p := b.size * 0.5 if b.text.is_empty() else Vector2(34, b.size.y / 2)
	var white := Color.WHITE
	match kind:
		"globe":
			b.draw_circle(p, 19, white, false, 3, true)
			b.draw_line(p - Vector2(19, 0), p + Vector2(19, 0), white, 3, true)
			b.draw_set_transform(p, 0, Vector2(0.5, 1))
			b.draw_circle(Vector2.ZERO, 19, white, false, 4, true)
			b.draw_set_transform(Vector2.ZERO)
		"flower":
			for i in 5:
				b.draw_circle(p + Vector2.UP.rotated(i * TAU / 5) * 12, 8, white, true, -1, true)
			b.draw_circle(p, 8, Color("ffcf62"))
		"paw":
			for i in 4:
				b.draw_circle(p + Vector2(-15 + i * 10, -6 if i in [0, 3] else -14), 5, white)
			b.draw_circle(p + Vector2(0, 7), 12, white, true, -1, true)
		"gear":
			for i in 8:
				b.draw_circle(p + Vector2.UP.rotated(i * PI / 4) * 18, 5, white)
			b.draw_circle(p, 13, white, false, 9, true)
		"play":
			b.draw_colored_polygon(PackedVector2Array([p + Vector2(-9,-16), p + Vector2(16,0), p + Vector2(-9,16)]), white)
		"left", "right":
			var s := 1 if kind == "right" else -1
			b.draw_polyline(PackedVector2Array([p + Vector2(-10*s,-21), p + Vector2(12*s,0), p + Vector2(-10*s,21)]), white, 9, true)


func _button(parent: Node, title: String, size: Vector2, color: Color) -> Button:
	var b := Button.new()
	b.text = title
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = size
	b.add_theme_font_size_override("font_size", 23)
	Game.Style.button(b, color)
	parent.add_child(b)
	return b


func refresh() -> void:
	var isl := Game.island_data(nav.island)
	ui.get_node("Header").text = isl.name
	prev.visible = nav.island > 0
	next.visible = nav.island < Game.island_count() - 1
	var here := Game.level_unlocked(map._selected)
	play_button.text = "     IGRAJ" if here else "     NASTAVI IGRU"
	map.info.visible = not here
	if not here:
		map.info.text = "Prvo završi prethodno ostrvo"
		map.info.offset_top = -133
		map.info.offset_bottom = -101


func blocked() -> bool:
	return popup != null or map._wardrobe.visible or map._menu.is_shown()


func on_button(point: Vector2) -> bool:
	for b in buttons:
		if b.visible and b.get_global_rect().has_point(point):
			return true
	return false


func _close() -> void:
	if popup:
		popup.queue_free()
		popup = null


func _unhandled_input(event: InputEvent) -> void:
	if popup and event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()


func _panel(title: String) -> VBoxContainer:
	popup = ColorRect.new()
	popup.color = Color("392953bf")
	popup.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(popup)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	popup.add_child(center)
	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color("fff8ef")
	box.set_corner_radius_all(32)
	box.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", box)
	center.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	panel.add_child(col)
	var row := HBoxContainer.new()
	col.add_child(row)
	var heading := Label.new()
	heading.text = title
	heading.add_theme_color_override("font_color", INK)
	heading.add_theme_font_size_override("font_size", 32)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(heading)
	_button(row, "NAZAD", Vector2(162, 62), PURPLE).pressed.connect(_close)
	return col


func _grid(title: String, columns: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_panel(title).add_child(grid)
	return grid


func _world() -> void:
	var grid := _grid("Izaberi ostrvo", 5)
	for i in Game.island_count():
		var isl := Game.island_data(i)
		var open := Game.level_unlocked(nav.destination(i))
		var card := _button(grid, "", Vector2(222, 143), PINK if i == nav.island else TEAL)
		var texture := AtlasTexture.new()
		texture.atlas = Atlas
		var factor: Vector2 = Atlas.get_size() / (map.OVERVIEW_END - map.OVERVIEW_START)
		var crop: Vector2 = isl.size * Vector2(1.16, 1.25)
		texture.region = Rect2((isl.pos - map.OVERVIEW_START - crop / 2) * factor, crop * factor)
		var picture := TextureRect.new()
		picture.texture = texture
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.size = Vector2(210, 98)
		picture.position = Vector2(6, 6)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mask := StyleBoxFlat.new()
		mask.set_corner_radius_all(19)
		mask.bg_color = Color("88dce9")
		var water := Panel.new()
		water.add_theme_stylebox_override("panel", mask)
		water.position = picture.position
		water.size = picture.size
		water.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(water)
		card.add_child(picture)
		var label := Label.new()
		label.text = isl.name
		label.position = Vector2(0, 106)
		label.size.x = 222
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override("font_size", 19)
		card.add_child(label)
		if not open:
			var lock := Node2D.new()
			lock.position = Vector2(190, 78)
			lock.scale = Vector2.ONE * 1.4
			card.add_child(lock)
			map._add_lock(lock)
		card.pressed.connect(func():
			_close()
			nav.visit(i, false)
		)


func _friends() -> void:
	var grid := _grid("Moji prijatelji   %d / %d" % [Game.completed_count(), Game.playable_count()], 11)
	for i in Game.level_count():
		var tile := Control.new()
		tile.custom_minimum_size = Vector2(91, 118)
		grid.add_child(tile)
		var saved := Game.level_completed(i)
		tile.draw.connect(func(): tile.draw_circle(Vector2(46, 59), 44, Color("ffe0ef") if saved else Color("e9e2f1")))
		if saved:
			var friend := Friend.instantiate()
			friend.kind = Game.level_data(i).friend
			friend.monitoring = false
			friend.position = Vector2(46, 59)
			friend.scale = Vector2.ONE * 2.25
			tile.add_child(friend)
			friend.get_node("Visual/Cage").hide()
			friend.set_process(false)
		else:
			var mark := Label.new()
			mark.text = "?"
			mark.add_theme_color_override("font_color", Color("9986af"))
			mark.add_theme_font_size_override("font_size", 34)
			mark.position = Vector2(37, 34)
			tile.add_child(mark)


func _settings() -> void:
	var col := _panel("Podešavanja")
	var sound := _button(col, "Zvuk isključen" if Audio.is_muted() else "Zvuk uključen", Vector2(500, 80), TEAL)
	sound.pressed.connect(func():
		Audio.toggle_mute()
		sound.text = "Zvuk isključen" if Audio.is_muted() else "Zvuk uključen"
		Audio.play("checkpoint")
	)
	_button(col, "Rezultati", Vector2(500, 80), PINK).pressed.connect(func():
		_close()
		map._menu.show_menu()
	)
