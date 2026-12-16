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
	for cue in ["welcome","meal_start","meal_hint","meal_yum","meal_full","egg","group_photo","final_love"]:
		var clip := Audio._load_friend_voice(cue, false)
		check(clip != null and clip.get_length() > 1.0, "Poruka " + cue)
	var village := Village.new()
	add_child(village)
	await get_tree().process_frame
	check(village.board.has_node("egg"), "Prvo jaje")
	Game.home = {"egg_pile":true, "buddy":"pile"}
	check(Game.companion() == "pile", "Pratilac iz jajeta")
	for i in Game.level_count():
		var finale := Game.mark_completed(i,1,10.0)
		check(finale == (i == Game.level_count()-1), "Finale %d" % i)
		var stream := Audio._load_friend_voice(Game.LEVELS[i].friend)
		check(stream != null and stream.get_length() > 1.0, "Snimak %d" % i)
	check(not Game.mark_completed(0,2,9.0), "Finale na ponovljenom nivou")
	check(not Game.mark_completed(Game.level_count()-1,2,9.0), "Ponovljeno finale")
	check(Game.residents().size() == Game.level_count()+1, "Selo iz starog napretka")
	for i in ceili(Game.residents().size()/3.0):
		village.page = i
		village.show_page("village")
		check(village.board.has_node(Game.residents()[i*3]), "Kućica %d" % i)
		await get_tree().process_frame
	Game.home["egg_iskrica"] = true
	Game.home["egg_pahuljica"] = true
	var stories := {}
	var favorites := {}
	for key in Game.residents():
		village._visit(key)
		await get_tree().process_frame
		var name_clip := Audio._load_friend_voice("name_" + key, false)
		check(name_clip != null and name_clip.get_length() >= 0.5, "Ime " + key)
		var title: Label = village.board.get_node("FriendName")
		var story: Label = village.board.get_node("FriendStory")
		check(not title.text.is_empty() and not story.text.is_empty(), key)
		check(story.size.x <= 1000 and title.size.x <= 900, "Širina opisa " + key)
		check(not stories.has(story.text), "Ponovljen opis " + key)
		stories[story.text] = true
		village._act("apple")
		check(village.meal.size() == 3 and village.plates.size() == 3, "Tanjiri " + key)
		check(not favorites.has(village.meal[0]), "Omiljena hrana " + key)
		favorites[village.meal[0]] = true
		for food in village.meal:
			check(village.meal.count(food) == 1 and village.board.has_node(food), key+" "+food)
	village.album_page = floori((Game.level_count()-1)/12.0)
	village.show_page("album")
	check(village.board.has_node(Game.LEVELS[-1].friend), "Poslednja nalepnica")
	check(stories.size() == Game.LEVELS.size() + Game.BABIES.size(), "Svi opisi")
	village._visit("zeka")
	village._act("apple")
	check(village.mode == "meal" and village.meal[0] == "root", "Zekina užina")
	village._feed(village.meal[1])
	check(village.bites == 0, "Pogrešan zalogaj")
	for i in 3:
		village.board.get_node(village.meal[i]).pressed.emit()
		village._feed(village.meal[i])
		await get_tree().create_timer(0.9).timeout
		check(village.bites == i+1, "Zalogaj %d" % i)
	await get_tree().create_timer(1.4).timeout
	check(village.mode == "care", "Povratak posle užine")
	for action in ["bath","heart","ball","brush"]:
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
					for count in [8,10,13]:
						check(node.regions.size() == count, "Broj polja %d" % count)
						var reachable := {}
						for x in range(155,1050,10):
							for y in range(116,472,10):
								reachable[node._wing_index(Vector2(x,y))] = true
						for i in count:
							check(reachable.has(i), "Polje %d" % i)
						node._toggle_coloring()
					check(not node.coloring, "Slobodno crtanje")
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
