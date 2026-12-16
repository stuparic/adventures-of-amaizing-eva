extends Control
signal closed

const StoryPlayer := preload("res://scripts/storybook/story_player.gd")
const Pet := preload("res://scripts/storybook/pet.gd")
const Toy := preload("res://scripts/storybook/toy.gd")
const Meadow := preload("res://scripts/storybook/meadow.gd")
const Workshop := preload("res://scripts/storybook/workshop.gd")
const PINK := Color("c84a83")
const TEAL := Color("207e89")
const PLUM := Color("8155a8")
const WATER := ["kit","skoljka","zabica","pahuljica","delfin","morskikonj","mornarka","rakic","hobotnica","vidra","labud","pingvin"]
const FRIENDS := {
	"pcela": ["Pčela Zuja", "Na nožicama nosim zlatan prah sa cvetova!"],
	"leptir": ["Leptir Šara", "Moja krila imaju iste šare sa obe strane."],
	"zabica": ["Žabica Skoka", "Mogu da pevam i dok sedim na listu!"],
	"puzic": ["Pužić Spirko", "Gde god da krenem, kućica je sa mnom."],
	"jagnje": ["Jagnje Vunica", "Moja kovrdžava vuna greje me i kad duva vetar."],
	"jednorog": ["Jednorog Luna", "Kad potrčim, za mnom ostane šarena staza!"],
	"kit": ["Kit Talas", "Pevam drugarima čak i kad su daleko u moru."],
	"skoljka": ["Školjka Bisera", "U svojoj kućici krijem sjajni biser."],
	"oblak": ["Oblačić Puf", "U meni stanu hiljade sićušnih kapi!"],
	"danica": ["Zvezda Danica", "Zatreperim kad mi Eva mahne pred spavanje."],
	"maca": ["Maca Čarli", "Kad me maziš iza ušiju, predem. Prrr!"],
	"zeka": ["Zeka Baki", "Dugim ušima čujem i kad šušne list!"],
	"veverica": ["Veverica Rila", "Sakrila sam lešnik. Gde li je sad?"],
	"delfin": ["Delfin Plisko", "Zviždukom zovem drugare da plivamo zajedno!"],
	"ptica": ["Ptica Cvrkut", "Čim sunce izađe, pevam celoj livadi!"],
	"panda": ["Panda Bamba", "Najviše volim da grickam hrskavi bambus."],
	"koala": ["Koala Snena", "Zagrlim granu, zatvorim oči i zaspim."],
	"kornjaca": ["Kornjača Žuća", "Kad se uplašim, uvučem glavu u oklop."],
	"lisica": ["Lisica Rumenka", "Kad mi je hladno, pokrijem nos repom."],
	"sova": ["Sova Mudra", "Noću vidim i malog miša u travi!"],
	"pingvin": ["Pingvin Frka", "Na ledu se spuštam na stomak i klizim!"],
	"jez": ["Jež Bodljko", "Kad se sklupčam, ličim na bodljikavu loptu!"],
	"macak": ["Mačak Gara", "Uvek nađem najsunčanije mesto za dremku."],
	"kuca": ["Kuca Roki", "Čim čujem tvoje korake, rep mi zaigra!"],
	"feniks": ["Feniks Žarko", "Ja sam čarobna ptica sa krilima od plamena!"],
	"hobotnica": ["Hobotnica Osmica", "Imam osam ruku za jedan veliki zagrljaj!"],
	"morskikonj": ["Morski konjić Pego", "Repićem se držim za morsku travu."],
	"labud": ["Labud Belko", "Zaronim dugi vrat i tražim biljke za ručak."],
	"zmaj": ["Zmaj Oblačko", "Letim visoko i pravim oblačiće od dima!"],
	"slepimis": ["Slepi miš Šuško", "Dok spavam, visim naglavačke!"],
	"krtica": ["Krtica Kopala", "Šapicama kopam hodnike ispod tvoje bašte."],
	"jelen": ["Jelen Šumko", "Svake godine mi izrastu novi rogovi!"],
	"vila": ["Vila Zvončica", "Kad zamahnem štapićem, procveta cela šuma!"],
	"medvedic": ["Medvedić Šećerko", "Pčele me znaju po njuškici punoj meda!"],
	"vevericaB": ["Veverica Bombona", "Na mom ostrvu i drveće miriše na slatkiše!"],
	"vanzemaljac": ["Vanzemaljac Zvezdan", "Na mojoj planeti svake noći sijaju tri meseca!"],
	"robot": ["Robot Kockica", "Kad se obradujem, zapištim dvaput. Bip, bip!"],
	"dabar": ["Dabar Gradiša", "Od grana i blata pravim branu na reci."],
	"vidra": ["Vidra Plivka", "Okrenem se na leđa i plutam kao čamčić!"],
	"crvenapanda": ["Crvena panda Riđa", "Rep mi pomaže da hodam po tankoj grani."],
	"zmajcic": ["Zmajčić Bambus", "Još učim da ričem. Čuješ li me? Grrr!"],
	"mornarka": ["Sirena Koralka", "Pevam ribicama dok tonu u san."],
	"rakic": ["Rakić Štipko", "Hodam u stranu. Možeš li i ti tako?"],
	"pile": ["Pile", "Kljunom sam kucnulo u ljusku i izašlo. Piju!"],
	"iskrica": ["Iskrica", "Kad kinem, iz nosa mi izleti mala zvezda!"],
	"pahuljica": ["Pahuljica", "Još sam mali pingvin i učim da plivam!"],
}

var page := 0
var selected := ""
var mode := "village"
var phase := 0
var board: Control
var hero: Node2D
var playing := false
var party: Node2D
var album_page := 0
var gallery_page := 0
var paint_from_care := false
var sheet := 0
var sketch: Array = []
const PetPlay := preload("res://scripts/storybook/pet_play.gd")
var nap := false
const Care := preload("res://scripts/storybook/care.gd")
var egg_announced := false
var meal_hint_given := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	phase = int(Game.home.get("phase",0))
	page = maxi(0, floori((Game.residents().size()-1)/3.0))
	show_page("village")
	resized.connect(_fit)


func _fit() -> void:
	var factor := minf(size.x / 1200.0, size.y / 610.0)
	board.scale = Vector2.ONE * factor
	board.position = (size - board.size * factor) / 2.0
	if mode == "care":
		# Na širokom ekranu prsti su bliži bočnim dugmadima.
		var extra := clampf((size.x/factor-1200)*0.27,0,80) if factor>0 else 0.0
		for child in board.get_children():
			if child.has_meta("rest_x"):
				var x := float(child.get_meta("rest_x"))
				child.position.x = x+signf(x-600)*extra


func icon(parent: Node, kind: String, p: Vector2, factor := 1.0, color := Color("ff99b3")) -> Node2D:
	var art := Toy.new()
	art.kind = kind
	art.tint = color
	art.position = p
	art.scale = Vector2.ONE * factor
	parent.add_child(art)
	return art


func pet(parent: Node, key: String, p: Vector2, factor: float) -> Node2D:
	var friend := Pet.new()
	friend.kind = key
	friend.position = p
	friend.scale = Vector2.ONE * factor
	parent.add_child(friend)
	return friend


func button(key: String, p: Vector2, action: Callable, tint := PLUM, extent := Vector2(110,92)) -> Button:
	var b := Button.new()
	b.name = key
	b.size = extent
	b.position = p - extent/2
	b.focus_mode = Control.FOCUS_NONE
	if tint.a > 0:
		Game.Style.button(b,tint)
	else:
		b.flat = true
		for state in ["hover","pressed","normal","focus"]:
			b.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	b.pressed.connect(action)
	board.add_child(b)
	return b


func tool(key: String, p: Vector2, action: Callable, tint := PLUM) -> Button:
	var b := button(key,p,action,tint)
	icon(b,key,b.size/2)
	return b


func label(text: String, p: Vector2, width := 700.0, font := 36) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size",font)
	l.add_theme_color_override("font_color",Color("59355f"))
	l.add_theme_constant_override("outline_size",8 if phase==2 else 6)
	l.add_theme_color_override("font_outline_color",Color("fff9ed"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(width,58)
	l.position = p-l.size/2
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(l)
	return l


func show_page(which: String) -> void:
	if board:
		board.hide()
		board.queue_free()
	mode = which
	playing = false
	hero = null
	board = Control.new()
	board.size = Vector2(1200,610)
	add_child(board)
	# Menjamo samo providnost sadržaja, bez pomeranja dodirnih meta.
	var scene := Meadow.new()
	scene.phase = phase
	board.add_child(scene)
	if phase == 2:
		for i in 14:
			var glow := icon(board,"trail",Vector2(55+i*83,130+i*77%270),0.3)
			var tw := glow.create_tween().set_loops()
			tw.tween_property(glow,"position:y",glow.position.y-28,1.1+i*0.08).set_trans(Tween.TRANS_SINE)
			tw.tween_property(glow,"position:y",glow.position.y,1.1+i*0.08).set_trans(Tween.TRANS_SINE)
	tool("back",Vector2(76,58),back)
	match mode:
		"village": _village()
		"care": _care()
		"meal": _meal()
		"gallery": _gallery()
		"bath","ball","brush","heart":
			var activity := Care.new()
			board.add_child(activity)
			activity.setup(self,mode)
		"album": _album()
		"gift": _gift()
		_:
			var work := Workshop.new()
			board.add_child(work)
			work.setup(self,mode)
			if mode == "paint" and sheet != 0: work._turn_sheet(sheet)
	_fit()
	board.modulate.a = 0.78
	board.create_tween().tween_property(board,"modulate:a",1.0,0.14).set_trans(Tween.TRANS_SINE)


func back() -> void:
	Audio.stop_speech()
	if mode == "gallery":
		show_page("paint")
	elif mode in ["meal","bath","ball","brush","heart"] or (mode == "paint" and paint_from_care):
		show_page("care")
	elif mode == "village":
		closed.emit()
	else:
		show_page("village")


func _village() -> void:
	paint_from_care = false
	sheet = 0
	sketch.clear()
	var friends := Game.residents()
	label("Evino selo",Vector2(600,58),560,44)
	tool("moon" if phase == 2 else "day",Vector2(1124,58),_time_of_day,Color("554481"))
	var pages := maxi(1,ceili(friends.size()/3.0))
	page = clampi(page,0,pages-1)
	if page > 0: tool("back",Vector2(65,352),_turn.bind(-1),TEAL)
	if page+1 < pages: tool("next",Vector2(1135,352),_turn.bind(1),TEAL)
	var colors := [Color("f281a5"),Color("a695e8"),Color("ffc369")]
	for slot in 3:
		var index := page*3+slot
		var pos := Vector2(260+slot*340,310)
		if index < friends.size():
			var key := friends[index]
			var house := "home"
			if key in WATER: house = "pond"
			if key == "zeka": house = "carrot"
			if key in ["panda","crvenapanda"]: house = "bamboo"
			icon(board,house,pos,1.15,colors[slot])
			var b := button(key,pos+Vector2(0,28),_visit.bind(key),Color.TRANSPARENT,Vector2(260,294))
			var doll := pet(b,key,Vector2(130,181),2.75 if Game.BABIES.has(key) else 3.65)
			_decorate(doll,key)
			_bob(doll)
			if key == Game.companion(): icon(b,"heart",Vector2(198,128),0.72,ROSE_COLOR)
		else:
			var eva := Game.Style.Doll.new()
			eva.outfit = Game.outfit
			eva.position = pos + Vector2(0,33)
			eva.scale = Vector2.ONE * 4.4
			board.add_child(eva)
			_bob(eva)
			break
	for i in Game.BABIES.size():
		var key: String = Game.BABIES.keys()[i]
		if key not in friends and Game.completed_count() >= i*3:
			var egg := button("egg",Vector2([952,433,797][i],431),_hatch.bind(key),Color.TRANSPARENT)
			_bob(icon(egg,"egg",egg.size/2,1.15,colors[i]))
			if not egg_announced:
				var prompt := egg.create_tween()
				prompt.tween_interval(4.5)
				prompt.tween_callback(func():
					if not Audio.speaking():
						egg_announced = true
						Audio.greeting("egg")
				)
			break
	if friends.is_empty():
		label("Dodirni jaje!",Vector2(951,358),340,29)
	for i in 4:
		var key: String = ["cake","beads","garden","paint"][i]
		tool(key,Vector2(256+i*137,549),show_page.bind(key),[PINK,TEAL,PLUM,PINK][i])
	tool("gift",Vector2(944,549),show_page.bind("gift"),TEAL)
	var album := tool("album",Vector2(807,549),show_page.bind("album"))
	pet(album,"zeka",album.size/2+Vector2(0,6),2)
	if friends.size() > 3: label("%d / %d" % [page+1,pages],Vector2(600,455),170,24)


const ROSE_COLOR := Color("fa5687")


func _time_of_day() -> void:
	phase = (phase + 1) % 3
	Game.remember("phase",phase)
	show_page("village")


func _turn(direction: int) -> void:
	page += direction
	show_page("village")


func _bob(item: Node2D) -> void:
	var y := item.position.y
	var tw := item.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tw.tween_property(item,"position:y",y-9,0.8)
	tw.tween_property(item,"position:y",y,0.8)


func _hatch(key: String) -> void:
	Game.remember("egg_"+key,true)
	_visit(key)
	var newborn := board.get_node("pet") as Control
	newborn.pivot_offset = newborn.size/2
	newborn.scale = Vector2.ONE*0.1
	newborn.create_tween().tween_property(newborn,"scale",Vector2.ONE,0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	celebrate()


func _visit(key: String) -> void:
	selected = key
	Audio.stop_speech()
	Audio.greeting("name_" + key)
	page = floori(Game.residents().find(key)/3.0)
	show_page("care")


func _decorate(doll: Node2D, key: String) -> void:
	var accessory: String = Game.home.get("decoration_"+key,"")
	if accessory in Care.ACCESSORIES:
		icon(doll,accessory,Vector2(8,-11),0.13)


func _care() -> void:
	sheet = 0
	sketch.clear()
	var book := StoryPlayer.new()
	board.add_child(book)
	book.setup(selected)
	var profile: Array = FRIENDS[selected]
	label(profile[0],Vector2(600,41),900,38).name = "FriendName"
	var description := label(profile[1],Vector2(600,98),960,31)
	description.name = "FriendStory"
	description.add_theme_font_size_override("font_size",clampi(int(1710.0/profile[1].length()),27,33))
	var touch := PetPlay.new()
	board.add_child(touch)
	touch.setup(selected,book,nap)
	nap = false
	hero = touch.model
	_decorate(hero,selected)
	var food_button := button("apple",Vector2(252,545),_act.bind("apple"),TEAL)
	_snack(food_button,Snacks.MENU[selected][0],food_button.size/2,1.1)
	for i in 4:
		var key: String = ["ball","bath","brush","heart"][i]
		tool(key,Vector2(392+i*140,545),_act.bind(key),[PLUM,PINK,TEAL,PLUM][i])
	var chosen := selected == Game.companion()
	var follow := button("follow",Vector2(1007,290),_follow,TEAL if chosen else PINK,Vector2(222,166))
	var eva := Game.Style.Doll.new()
	eva.outfit = Game.outfit
	eva.scale = Vector2.ONE*2.5
	eva.position = Vector2(86,78)
	follow.add_child(eva)
	pet(follow,selected,Vector2(154,86),1.7)
	if chosen: icon(follow,"done",Vector2(189,28),0.55)
	tool("paint",Vector2(952,545),_paint_pet,PINK)
	var follow_label := label("Prati me",Vector2(1007,341),210,26)
	for item in [book,follow,follow_label]:
		item.set_meta("rest_x",item.position.x)


func _follow() -> void:
	Game.remember("buddy","" if selected == Game.companion() else selected)
	show_page("care")
	celebrate()


func _paint_pet() -> void:
	paint_from_care = true
	Audio.stop_speech()
	show_page("paint")
	for child in board.get_children():
		if child is Workshop: child.open_friend(selected)


func _act(key: String) -> void:
	Audio.stop_speech()
	show_page("meal" if key == "apple" else key)


func _choose_sheet(index: int) -> void:
	sheet = index
	show_page("paint")


func _gallery_turn(direction: int) -> void:
	gallery_page += direction
	show_page("gallery")


func _gallery() -> void:
	var friends := Workshop.friend_keys()
	var total := Workshop.TITLES.size()+friends.size()
	var pages := ceili(total/10.0)
	label("Moje bojanke    %d / %d" % [gallery_page+1,pages],Vector2(600,61))
	for i in 10:
		var index := gallery_page*10+i
		if index >= total: break
		var pos := Vector2(220+i%5*190,214+(i/5)*210)
		var tile := button("sheet"+str(index),pos,_choose_sheet.bind(index),TEAL if i%2 else PLUM,Vector2(164,174))
		var save_key: String
		if index < Workshop.TITLES.size():
			if index == 1:
				var butterfly := pet(tile,"leptir",tile.size/2,3.6)
				butterfly.set_process(false)
			else:
				icon(tile,["paint","","fish","garden"][index],tile.size/2,1.65)
			save_key = Workshop.SAVES[index]
		else:
			var key: String = friends[index-Workshop.TITLES.size()]
			var model := pet(tile,key,tile.size/2,3.6)
			model.set_process(false)
			save_key = "paint_"+key
		var colors: Array = Game.home.get(save_key,[])
		if not colors.is_empty() and not colors.has(-1):
			icon(tile,"done",Vector2(137,143),0.72)
	if gallery_page > 0: tool("back",Vector2(64,315),_gallery_turn.bind(-1))
	if gallery_page+1 < pages: tool("next",Vector2(1136,315),_gallery_turn.bind(1))


func _album() -> void:
	label("Moje nalepnice    %d / %d" % [Game.completed_count(),Game.level_count()],Vector2(600,58))
	for i in 12:
		var index := album_page*12+i
		if index >= Game.level_count(): break
		var key: String = Game.LEVELS[index].friend
		var pos := Vector2(270+i%4*220,179+floori(i/4.0)*149)
		var saved := Game.level_completed(index)
		var b := button(key,pos,_visit.bind(key),PINK if saved else Color("ae9abb"),Vector2(188,133))
		b.disabled = not saved
		if saved: pet(b,key,b.size/2,3.0)
		else: icon(b,"egg",b.size/2,1.1)
	if album_page > 0: tool("back",Vector2(74,334),_album_turn.bind(-1))
	if (album_page+1)*12 < Game.level_count(): tool("next",Vector2(1126,334),_album_turn.bind(1))


func _album_turn(delta: int) -> void:
	album_page += delta
	show_page("album")


func _gift() -> void:
	label("Pokloni    •    %d zvezdica" % Game.total_score(), Vector2(600,58))
	for i in 4:
		var key: String = ["princess","unicorn","pixie","mermaid"][i]
		var need: int = Game.Style.STARS[key]
		var p := Vector2(210+i*260,305)
		var b := button(key,p,_unwrap.bind(key),PINK if Game.total_score() >= need else PLUM,Vector2(227,275))
		if Game.home.get("opened_"+key,false):
			var doll := Game.Style.Doll.new()
			doll.outfit = key
			doll.position = b.size/2
			doll.scale = Vector2.ONE*5
			b.add_child(doll)
		else:
			icon(b,"chest",b.size/2,2.55)
		Game.Style.badge(b,"star")
		b.get_child(-1).position = Vector2(39,35)
		b.get_child(-1).scale = Vector2.ONE*2.3
		label(str(need),p+Vector2(-29,-102),70,26)
		label(Game.Style.OUTFITS[key],p+Vector2(0,101),220,25)


func _unwrap(key: String) -> void:
	if Game.total_score() < Game.Style.STARS[key]:
		Audio.play("land")
		var note := label("Još %d zvezdica" % (Game.Style.STARS[key] - Game.total_score()),Vector2(600,510))
		var tw := note.create_tween()
		tw.tween_property(note, "modulate:a",0,0.6).set_delay(1)
		tw.tween_callback(note.queue_free)
		return
	if Game.home.get("opened_"+key,false):
		Game.choose_outfit(key)
		get_tree().reload_current_scene()
		return
	Game.remember("opened_"+key,true)
	show_page("gift")
	celebrate()


func celebrate() -> void:
	Audio.play("heart")
	if is_instance_valid(party): party.queue_free()
	var bits := preload("res://scripts/confetti.gd").new()
	party = bits
	board.add_child(bits)
	bits._area = board.size
	bits.start()
	var tw := bits.create_tween()
	tw.tween_property(bits,"modulate:a",0,0.65).set_delay(1.8)
	tw.tween_callback(bits.queue_free)


const Snacks := preload("res://scripts/storybook/snacks.gd")
var meal: Array = []
var bites := 0
var wish: Node2D
var plates: Array[Button] = []


func _snack(parent: Node, food: String, pos: Vector2, factor: float) -> Node2D:
	var drawing := Snacks.new()
	drawing.kind = food
	drawing.position = pos
	drawing.scale = Vector2.ONE*factor
	parent.add_child(drawing)
	return drawing


func _meal() -> void:
	meal_hint_given = false
	Audio.greeting("meal_start")
	meal = Snacks.MENU[selected].duplicate()
	bites = 0
	plates.clear()
	label("Šta mi se jede?",Vector2(600,52),760,40)
	hero = pet(board,selected,Vector2(528,270),7.3)
	var bubble := button("wish",Vector2(800,210),_hint_food,Color("fff8ee"),Vector2(177,148))
	wish = _snack(bubble,meal[0],bubble.size/2,1.85)
	var order := meal.duplicate()
	order.shuffle()
	for i in 3:
		var food: String = order[i]
		var plate := button(food,Vector2(371+229*i,503),_feed.bind(food),Color("fff2d8"),Vector2(189,132))
		_snack(plate,food,plate.size/2,1.65)
		plates.append(plate)
		icon(board,"heart",Vector2(742+58*i,337),0.81,Color("fbe5ed")).name = "Bite"+str(i)


func _hint_food() -> void:
	if playing or bites >= meal.size(): return
	for plate in plates:
		if plate.name == meal[bites]:
			var toy := plate.get_child(0)
			var pulse := toy.create_tween()
			pulse.tween_property(toy,"scale",Vector2.ONE*2.03,0.16)
			pulse.tween_property(toy,"scale",Vector2.ONE*1.65,0.2)


func _finish_meal_voice(page_board: Control) -> void:
	# Sačekaj kraj prethodne poruke samo dok je ista užina otvorena.
	while Audio.speaking():
		await get_tree().process_frame
		if not is_instance_valid(page_board) or page_board != board:
			return
	Audio.greeting("meal_full")


func _feed(food: String) -> void:
	if playing or bites >= meal.size(): return
	if food != meal[bites]:
		_hint_food()
		if not meal_hint_given and not Audio.speaking():
			meal_hint_given = true
			Audio.greeting("meal_hint")
		return
	playing = true
	var plate := board.get_node(food) as Button
	var item := _snack(board,food,plate.position+plate.size/2,1.65)
	plate.disabled = true
	plate.modulate.a = 0.42
	var last := bites == meal.size()-1
	var tw := board.create_tween()
	tw.tween_property(item,"position",hero.position,0.38).set_trans(Tween.TRANS_SINE)
	tw.tween_property(item,"scale",Vector2.ZERO,0.16)
	tw.tween_callback(func():
		item.queue_free()
		Audio.play("heart",0,1.0+0.1*bites)
		var heart = board.get_node("Bite"+str(bites))
		heart.tint = ROSE_COLOR
		heart.queue_redraw()
		bites += 1
		if bites == 1:
			Audio.greeting("meal_yum")
		if bites < meal.size():
			wish.kind = meal[bites]
		else:
			_finish_meal_voice(board)
			wish.kind = "heart"
			wish.tint = ROSE_COLOR
			celebrate()
		wish.queue_redraw()
	)
	tw.tween_property(hero,"scale",Vector2(7.8,6.65),0.11)
	tw.tween_property(hero,"scale",Vector2.ONE*7.3,0.16)
	tw.tween_callback(func(): playing = false)
	if last:
		tw.tween_interval(1.25)
		tw.tween_callback(show_page.bind("care"))
