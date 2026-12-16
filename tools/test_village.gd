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


func _tap(activity: Node, at: Vector2) -> void:
	var surface: Control = activity.host.board.get_node("PlaySurface")
	var event := InputEventScreenTouch.new()
	event.position = at-surface.position
	for down in [true,false]:
		event.pressed = down
		surface.gui_input.emit(event)


func _press_pet(pet: Control, at: Vector2, down: bool, finger := 0) -> void:
	var touch := InputEventScreenTouch.new()
	touch.index = finger
	touch.position = at
	touch.pressed = down
	pet._gui_input(touch)


func _test_petting(village: Control) -> void:
	var pet: Control = village.board.get_node("pet")
	var center := Vector2(200,175)
	for zone in ["head","nose","paw"]:
		var at: Vector2 = {"head":Vector2(200,80),"nose":center,"paw":Vector2(280,230)}[zone]
		_press_pet(pet,at,true)
		_press_pet(pet,at,false)
		check(pet.reaction==zone and not pet.voice.playing,"Dodir bez zvuka "+zone)
		await get_tree().create_timer(0.55).timeout
	_press_pet(pet,center,true)
	_press_pet(pet,center,false,1)
	check(pet.pointer==0,"Drugi prst ne prekida maženje")
	for x in [295,110,285]:
		var drag := InputEventScreenDrag.new()
		drag.position = Vector2(x,175)
		pet._gui_input(drag)
	_press_pet(pet,center,false)
	check(pet.sleeping and pet.model.sleepy,"San posle maženja")
	await get_tree().create_timer(1.0).timeout
	_press_pet(pet,center,true)
	_press_pet(pet,center,false)
	check(not pet.sleeping and pet.reaction=="wake","Buđenje")
	Audio._muted = false
	await get_tree().create_timer(0.55).timeout
	pet._react("nose")
	check(pet.voice.playing,"Glas ljubimca")
	pet.book.reading = true
	await get_tree().process_frame
	await get_tree().process_frame
	check(not pet.voice.playing,"Priča ima prednost")
	pet.book.reading = false
	Audio._muted = true


func _test_pictures(work: Workshop) -> void:
	var pages := {}
	for key in Workshop.friend_keys():
		work.open_friend(key)
		var portrait := work.portrait
		check(key == work.save_key.trim_prefix("paint_"),"List "+key)
		check(not pages.has(work.save_key),"Zasebna slika "+key)
		pages[work.save_key] = true
		check(work.wings.size() >= 10,"Detalji "+key)
		for i in portrait.shapes.size():
			var bounds := Rect2(portrait.shapes[i][0],Vector2.ZERO)
			for pt in portrait.shapes[i]: bounds = bounds.expand(pt)
			check(Workshop.SHEET.encloses(bounds),"Van papira "+key)
			var found := false
			for x in range(int(bounds.position.x),int(bounds.end.x),7):
				if found: break
				for y in range(int(bounds.position.y),int(bounds.end.y),7):
					var at := Vector2(x,y)
					if portrait.find_field(at) != i: continue
					found = true
					for j in 8:
						if portrait.find_field(at+Vector2.RIGHT.rotated(j*PI/4)*17) != i:
							found = false
							break
					if found: break
			check(found,"Dodir "+key+" "+str(i))
		work.pick(pages.size()%8,false)
		work.stamp(Vector2(600,286))
		check(work.wings.has(work.color),"Boja "+key)
		await get_tree().process_frame
	Game.home = JSON.parse_string(JSON.stringify(Game.home))
	work._toggle_coloring()
	check(not work.coloring,"Slobodno crtanje")
	work.open_friend("maca")
	check(work.wings.has(1),"Sačuvana maca")
	work.reset()
	work.open_friend("zeka")
	check(work.wings.has(2),"Brisanje menja samo aktivnu sliku")
	for i in work.portrait.shapes.size():
		var pts := work.portrait.shapes[i]
		for j in pts.size():
			var inside := pts[j].lerp(pts[(j+pts.size()/2)%pts.size()],0.12)
			if work._wing_index(inside)==i:
				work.stamp(inside)
				break
	check(not work.wings.has(-1),"Sve boje na zeki")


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
		var main_pet := village.board.get_node("pet")
		check(main_pet.voice.stream != null and main_pet.voice.stream.get_length()>0.3,"Zvuk "+key)
		check(main_pet.profile.size()==3,"Ponašanje "+key)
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
	await _test_petting(village)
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
		var activity := village.board.get_node("CareActivity")
		_tap(activity,Vector2(144,137))
		check(activity.completed==0,"Promašaj "+action)
		if action == "bath":
			for spot in activity.targets: _tap(activity,spot.position)
			check(activity.rinsing and activity.completed==0,"Sapun pre ispiranja")
		for i in 3:
			_tap(activity,activity.targets[0].position)
			if action == "ball":
				_tap(activity,activity.targets[0].position)
				await get_tree().create_timer(1.25).timeout
			check(activity.completed == i+1,"Napredak "+action)
		if action == "brush":
			village.board.get_node("bow").pressed.emit()
			check(Game.home.get("decoration_zeka")=="bow","Ukras za zeku")
		await get_tree().create_timer(1.8).timeout
		check(village.mode == "care","Kraj "+action)
		check(village.board.get_node("pet").sleeping==(action=="heart"),"San "+action)
	village._act("brush")
	var brushing := village.board.get_node("CareActivity")
	var surface := village.board.get_node("PlaySurface")
	var press := InputEventScreenTouch.new()
	press.pressed = true
	press.position = brushing.targets[0].position-surface.position
	surface.gui_input.emit(press)
	for i in 2:
		var drag := InputEventScreenDrag.new()
		drag.position = brushing.targets[0].position-surface.position
		surface.gui_input.emit(drag)
	check(brushing.completed==3,"Četkanje prevlačenjem")
	village.board.get_node("wipe").pressed.emit()
	check(Game.home.get("decoration_zeka")=="","Skidanje ukrasa")
	village.back()
	village._act("ball")
	_tap(village.board.get_node("CareActivity"),village.board.get_node("CareActivity").targets[0].position)
	village.back()
	village._paint_pet()
	await get_tree().create_timer(1.4).timeout
	check(village.mode=="paint","Prekid igre loptom")
	village.board.get_node("book").pressed.emit()
	check(village.mode=="gallery","Izbor bojanki")
	village._gallery_turn(4)
	village.board.get_node("sheet49").pressed.emit()
	check(village.mode=="paint","Poslednja bojanka")
	village.back()
	check(village.mode=="care","Povratak kod zeke")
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
					await _test_pictures(node)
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
