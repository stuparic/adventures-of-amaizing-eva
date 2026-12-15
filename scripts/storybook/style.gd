extends RefCounted

const Doll := preload("res://scripts/storybook/doll.gd")
const Trinket := preload("res://scripts/storybook/trinket.gd")
const Landscape := preload("res://scripts/storybook/landscape.gd")
const OUTFITS := {
	"flower": "Cvetić", "bunny": "Zeka", "princess": "Princeza", "unicorn": "Jednorog",
	"pixie": "Vila", "mermaid": "Sirena", "classic": "Klasična",
}
const STARS := {"flower": 0, "bunny": 0, "princess": 3, "unicorn": 8, "pixie": 14, "mermaid": 22, "classic": 0}
const MAPS := {
	"livada_1": {"name": "Vrt mašnica", "scene": "res://scenes/levels/vrt.tscn"},
	"livada_3": {"name": "Dugine stepenice", "scene": "res://scenes/levels/duga.tscn"},
}


static func replace_visual(parent: Node, replacement: Node2D) -> void:
	for child in parent.get_children():
		if child is CanvasItem:
			child.hide()
	parent.add_child(replacement)


static func dress(actor: Node, outfit: String, moving := false) -> void:
	var doll := Doll.new()
	doll.outfit = outfit
	if moving:
		doll.actor = actor as CharacterBody2D
	replace_visual(actor.get_node("Visual"), doll)


static func badge(parent: Node, kind: String) -> void:
	var item := Trinket.new()
	item.kind = kind
	parent.add_child(item)


static func trinket(parent: Node, kind: String) -> void:
	var item := Trinket.new()
	item.kind = kind
	replace_visual(parent, item)


static func sky(level: Node, puzzle := false) -> void:
	var bg := level.get_node_or_null("Sky/Bg") as ColorRect
	if bg == null:
		return
	var parallax := level.get_node_or_null("Parallax") as CanvasLayer
	if parallax:
		parallax.hide()
	decorate_sky(bg, puzzle)


static func decorate_sky(bg: ColorRect, puzzle := false) -> void:
	var art := Landscape.new()
	art.mode = "puzzle" if puzzle else "sky"
	art.tint = bg.color.lerp(Color("c5eaff"), 0.56)
	bg.add_child(art)
	art.extent = bg.size
	bg.resized.connect(func():
		art.extent = bg.size
		art.queue_redraw()
	)


static func button(b: Button, tint: Color) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = tint
	box.set_corner_radius_all(24)
	box.set_border_width_all(3)
	box.border_color = Color("fff8fb")
	box.shadow_color = Color("57366340")
	box.shadow_size = 2
	box.shadow_offset = Vector2(0, 4)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_stylebox_override("normal", box)
	var hover := box.duplicate() as StyleBoxFlat
	hover.bg_color = tint.lightened(0.13)
	b.add_theme_stylebox_override("hover", hover)
	var pressed := box.duplicate() as StyleBoxFlat
	pressed.bg_color = tint.darkened(0.1)
	pressed.shadow_size = 0
	b.add_theme_stylebox_override("pressed", pressed)
