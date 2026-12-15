extends CanvasLayer

const Style := preload("res://scripts/storybook/style.gd")
var row: HBoxContainer
var title: Label
var options: HBoxContainer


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
	box.set_content_margin_all(26)
	panel.add_theme_stylebox_override("panel", box)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 20)
	panel.add_child(column)
	title = Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("673f73"))
	column.add_child(title)
	row = _row(column)
	options = _row(column)
	var bottom := _row(column)
	_button(bottom, "Klasična igra", 260, Color("427d89"), _wear.bind("classic"))
	_button(bottom, "Nazad na mapu", 280, Color("735797"), hide)
	hide()
	visibility_changed.connect(_refresh)


func _row(parent: Node) -> HBoxContainer:
	var strip := HBoxContainer.new()
	strip.alignment = BoxContainer.ALIGNMENT_CENTER
	strip.add_theme_constant_override("separation", 14)
	parent.add_child(strip)
	return strip


func _button(parent: Node, text: String, width: float, tint: Color, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(width, 76)
	button.add_theme_font_size_override("font_size", 23)
	Style.button(button, tint)
	parent.add_child(button)
	button.pressed.connect(action)
	return button


func _refresh() -> void:
	if not visible:
		return
	for strip in [row, options]:
		for child in strip.get_children():
			strip.remove_child(child)
			child.queue_free()
	title.text = "Evina garderoba    •    %d zvezdica" % Game.total_score()
	for key in Style.OUTFITS:
		if key == "classic":
			continue
		var need: int = Style.STARS[key]
		var locked: bool = Game.total_score() < need and Game.outfit != key
		var color := Color("417d92") if Game.outfit == key else Color("c85689")
		var card := _button(row, "", 176, Color("9185ad") if locked else color, _wear.bind(key))
		card.custom_minimum_size.y = 242
		var doll := Style.Doll.new()
		doll.outfit = key
		doll.position = Vector2(88, 119)
		doll.scale = Vector2.ONE * 3.65
		card.add_child(doll)
		var label := Label.new()
		label.text = Style.OUTFITS[key]
		label.position = Vector2(0, 194)
		label.size.x = 176
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override("font_size", 23)
		card.add_child(label)
		if locked:
			doll.modulate.a = 0.58
			Style.badge(card, "star")
			card.get_child(-1).position = Vector2(30, 23)
			card.get_child(-1).scale = Vector2.ONE * 1.9
			var price := Label.new()
			price.text = str(need)
			price.position = Vector2(54,8)
			price.add_theme_font_size_override("font_size",22)
			price.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(price)
		elif Game.outfit == key:
			Style.badge(card, "flower")
			card.get_child(-1).position = Vector2(25,21)
	for item in [["hair","Boja kose"], ["cut","Frizura"], ["bow","Mašna"], ["trail","Čarobni trag"]]:
		var active := bool(Game.home.get(item[0], item[0] == "trail"))
		var b := _button(options, "     " + item[1], 226, Color("328587") if active else Color("835fae"), _toggle.bind(item[0]))
		var icon := preload("res://scripts/storybook/toy.gd").new()
		icon.kind = item[0]
		icon.position = Vector2(34,38)
		icon.scale = Vector2.ONE * 0.54
		b.add_child(icon)


func _toggle(key: String) -> void:
	if key in ["hair", "cut"]:
		Game.remember(key, (int(Game.home.get(key, 0)) + 1) % (5 if key == "hair" else 3))
	else:
		Game.remember(key, not Game.home.get(key, key == "trail"))
	Audio.play("star")
	_refresh()


func _wear(key: String) -> void:
	if Game.total_score() < Style.STARS[key] and key != Game.outfit:
		title.text = "Sakupi još %d zvezdica" % (Style.STARS[key] - Game.total_score())
		Audio.play("land")
		return
	hide()
	if Game.outfit != key:
		Game.choose_outfit(key)
		get_tree().reload_current_scene()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		hide()
		get_viewport().set_input_as_handled()
