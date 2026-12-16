extends Node
## Školica, ikone nivoa i izbor pisma. Pokreni sa --headless --fixed-fps 60.
## Menja user://pismo.cfg, pa je pokreći u kopiji projekta.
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


func _press(school: Control, title: String) -> void:
	for b in school.choices:
		if b.text == title:
			b.pressed.emit()
			return
	check(false, "Nema dugmeta " + title)


func _ready() -> void:
	check(Pismo.to_cyrillic("Ljuljaška NJIVA džem Đak") == "Љуљашка ЊИВА џем Ђак", "Preslovljavanje")
	check(Pismo.split_letters("BODLJKO") == ["B","O","D","LJ","K","O"], "LJ je jedno slovo")
	for n in range(1, 11):
		check(ResourceLoader.exists("res://audio/narration/broj_%d.ogg" % n), "Glas za broj %d" % n)
	check(ResourceLoader.exists("res://audio/narration/name_eva.ogg"), "Glas za Evu")
	Game.outfit = "flower"
	Game.completed = {}
	Game.best = {}
	Audio._muted = true
	var world := World.instantiate()
	add_child(world)
	await frames(4)
	var nav: Node = world.navigator
	for level in Game.level_count():
		var symbol: Node = world._dots[level].get_node_or_null("LevelSymbol")
		check(symbol != null and symbol.jumping == (Game.level_data(level).kind == "platform"),
			"Ikona nivoa %d" % level)
	var school_button := world.get_node("UI/School") as Button
	var play := world.get_node("UI/Play") as Button
	check(not school_button.get_global_rect().intersects(play.get_global_rect()), "Školica ne zaklanja IGRAJ")
	await click(school_button)
	check(nav.menu.blocked() and not nav.is_visible_in_tree(), "Školica se otvara")
	var school: Control = nav.menu.popup.get_child(0)
	check(school.board.has_node("letters") and school.board.has_node("numbers"), "Dve igre")

	school.start("letters")
	await frames(2)
	check(school.letters.size() >= 3 and school.cursor == 0, "Ime za slaganje")
	var wrong := ""
	for b in school.choices:
		if b.text != school.letters[0]:
			wrong = b.text
	_press(school, wrong)
	check(school.cursor == 0, "Pogrešno slovo ne pomera")
	for letter in school.letters.duplicate():
		_press(school, letter)
	check(school.locked, "Složeno ime")
	await frames(140)
	check(school.stage == 1 and not school.locked, "Sledeće ime")

	school.start("numbers")
	await frames(2)
	school._number(school.total)
	check(school.stage == 1, "Broj bez brojanja je prihvaćen")
	await frames(60)
	for i in school.total:
		school._count(i)
		school._count(i)
	check(school.cursor == school.total and school.counter.text == str(school.total), "Brojanje dodirom")
	school._number(school.total + 1)
	check(not school.locked and school.stage == 1, "Pogrešan broj ne prolazi")
	school._number(school.total)
	check(school.locked, "Tačan broj")
	await frames(60)

	school.back()
	await frames(2)
	check(school.mode == "", "Nazad na izbor igre")
	var toggle := school.board.get_node("Script") as Button
	check(toggle.text == "Latinica", "Početno pismo")
	toggle.pressed.emit()
	await frames(2)
	check(Pismo.cyrillic and toggle.text == "Ћирилица", "Ćirilica uključena")
	check(school.board.get_node("Abc").text == "А Б В", "Azbuka")
	var header := world.get_node("UI/Header") as Label
	check(header.atr(header.text) == Pismo.to_cyrillic(header.text) and header.atr(header.text) != header.text, "Mapa na ćirilici")
	check(school.atr("Prebroj") == "Преброј", "Natpis na ćirilici")
	var saved := ConfigFile.new()
	check(saved.load(Pismo.FILE) == OK and saved.get_value("ui","cyrillic") == true, "Pismo sačuvano")
	toggle.pressed.emit()
	await frames(2)
	check(not Pismo.cyrillic and school.board.get_node("Abc").text == "A B C", "Nazad na latinicu")
	check(school.atr("Prebroj") == "Prebroj", "Latinica bez prevoda")
	school.back()
	await frames(2)
	check(not nav.menu.blocked() and nav.is_visible_in_tree(), "Povratak na mapu")
	await click(world.get_node("UI/Settings"))
	check(nav.menu.popup.find_child("Script", true, false) != null, "Pismo u podešavanjima")
	nav.menu._close()
	world.queue_free()
	await frames(2)
	print("School FAILED" if failed else "School OK")
	get_tree().quit(1 if failed else 0)
