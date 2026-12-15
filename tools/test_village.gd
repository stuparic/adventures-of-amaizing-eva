extends Node
## Provere bez upisa u korisnički profil. Pokrenuti sa --fixed-fps 60.

const Village := preload("res://scripts/storybook/village.gd")
const Companion := preload("res://scripts/storybook/companion.gd")
const Workshop := preload("res://scripts/storybook/workshop.gd")
var failed := false


func check(ok: bool, what: String) -> void:
	if not ok:
		failed = true
		push_error(what)


func _ready() -> void:
	Audio._muted = true
	Game.outfit = "flower"
	Game.home = {}
	Game.completed = {}
	Game.best = {}
	Game.reset_run()
	for i in 10:
		Game.take_damage()
	check(Game.hearts == 1, "Poslednje srce")
	var village := Village.new()
	add_child(village)
	await get_tree().process_frame
	check(village.board.has_node("egg"), "Prvo jaje")
	Game.home = {"egg_pile":true, "buddy":"pile"}
	check(Game.companion() == "pile", "Pratilac iz jajeta")
	for level in Game.LEVELS:
		Game.completed[level.id] = true
	check(Game.residents().size() == 34, "Selo iz starog napretka")
	for i in 12:
		village.page = i
		village.show_page("village")
		check(village.board.has_node(Game.residents()[i*3]), "Kućica %d" % i)
		await get_tree().process_frame
	Game.home["egg_iskrica"] = true
	Game.home["egg_pahuljica"] = true
	var stories := {}
	for key in Game.residents():
		village._visit(key)
		await get_tree().process_frame
		var title: Label = village.board.get_node("FriendName")
		var story: Label = village.board.get_node("FriendStory")
		check(not title.text.is_empty() and not story.text.is_empty(), key)
		check(story.size.x <= 1000 and title.size.x <= 900, "Širina opisa " + key)
		check(not stories.has(story.text), "Ponovljen opis " + key)
		stories[story.text] = true
	check(stories.size() == Game.LEVELS.size() + Game.BABIES.size(), "Svi opisi")
	village._visit("zeka")
	for action in ["apple","bath","heart","ball","brush"]:
		village._act(action)
		await get_tree().create_timer(0.9).timeout
		check(not village.playing, action)
	for activity in ["gift","album","cake","beads","garden","paint"]:
		village.show_page(activity)
		await get_tree().process_frame
		for node in village.board.get_children():
			if node is Workshop:
				if activity == "garden": continue
				node.stamp(Vector2(550,260))
				check(node.marks.size() == 1, activity)
				node.reset()
				check(node.marks.is_empty(), "Brisanje " + activity)
				if activity == "paint":
					node._toggle_coloring()
					check(node._wing_index(node._wing_center(5)) == 5, "Bojenje leptira")
	village.queue_free()
	await get_tree().process_frame
	for key in Game.Style.OUTFITS:
		Game.outfit = key
		Game.current_level = 0
		var level: Node = load(Game.level_data(0).scene).instantiate()
		add_child(level)
		await get_tree().physics_frame
		var found := false
		for actor in level.get_children():
			if actor is Companion:
				found = true
		check(found == Game.storybook, "Izbor pratioca " + key)
		level.queue_free()
		await get_tree().process_frame
	print("Village FAILED" if failed else "Village OK")
	get_tree().quit(1 if failed else 0)
