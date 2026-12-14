extends CanvasLayer

const Style := preload("res://scripts/storybook/style.gd")
const Eva := preload("res://scenes/eva.tscn")


func _ready() -> void:
	layer = 91
	var shade := ColorRect.new()
	shade.color = Color("372b59b8")
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color("fff7ef")
	box.set_corner_radius_all(38)
	box.set_border_width_all(6)
	box.border_color = Color.WHITE
	box.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel", box)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 20)
	panel.add_child(column)
	var title := Label.new()
	title.text = "Izaberi svoju Evu"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color("673f73"))
	column.add_child(title)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	column.add_child(row)
	for key in Style.OUTFITS:
		_card(row, key)
	var back := Button.new()
	back.text = "Nazad na mapu"
	back.custom_minimum_size = Vector2(280, 58)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.add_theme_font_size_override("font_size", 23)
	Style.button(back, Color("735797"))
	back.pressed.connect(hide)
	column.add_child(back)
	hide()


func _card(row: HBoxContainer, key: String) -> void:
	var card := Button.new()
	card.name = key
	card.custom_minimum_size = Vector2(230, 298)
	var colors := {"flower": "d55283", "bunny": "8d63c2", "classic": "378b88"}
	Style.button(card, Color(colors[key]))
	row.add_child(card)
	var sample := Eva.instantiate()
	var visual := sample.get_node("Visual")
	if key != "classic":
		Style.dress(sample, key)
	sample.remove_child(visual)
	sample.free()
	card.add_child(visual)
	visual.position = Vector2(115, 134)
	visual.scale = Vector2.ONE * (4.0 if key == "classic" else 4.4)
	var caption := Label.new()
	caption.text = Style.OUTFITS[key] + ("\nStare mape" if key == "classic" else "\nNove mape")
	if Game.outfit == key:
		var check := Label.new()
		check.text = "Izabrana"
		check.position = Vector2(12, 5)
		check.add_theme_font_size_override("font_size", 16)
		check.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(check)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.position = Vector2(0, 218)
	caption.size.x = 230
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_font_size_override("font_size", 22)
	card.add_child(caption)
	card.pressed.connect(func():
		hide()
		if Game.outfit != key:
			Game.choose_outfit(key)
			get_tree().reload_current_scene()
	)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		hide()
		get_viewport().set_input_as_handled()
