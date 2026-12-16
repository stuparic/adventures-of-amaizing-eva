extends Node
## Testira lokalni zvuk i ista stanja kontrola koja koristi veb izdanje.
const Village := preload("res://scripts/storybook/village.gd")
const Story := preload("res://scripts/storybook/story_player.gd")
var failed := false


func check(ok: bool, text: String) -> void:
	if not ok:
		push_error(text)
		failed = true


func _ready() -> void:
	Audio._muted = false
	Game.outfit = "flower"
	Game.home = {}
	Game.completed = {}
	for level in Game.LEVELS:
		Game.completed[level.id] = true
	for baby in Game.BABIES:
		Game.home["egg_"+baby] = true
	var village := Village.new()
	add_child(village)
	await get_tree().process_frame
	var total := 0.0
	for key in Game.residents():
		var path := "res://stories/audio/%s.ogg" % key
		if not FileAccess.file_exists(path):
			check(OS.get_environment("EVA_STORY_SMOKE") == "1", path)
			continue
		var data := FileAccess.get_file_as_bytes(path)
		var stream := AudioStreamOggVorbis.load_from_buffer(data)
		check(stream != null, key)
		if not stream:
			continue
		var duration := stream.get_length()
		check(duration >= 180 and duration <= 270, key+" trajanje "+str(duration))
		total += duration
		check(FileAccess.get_file_as_string("res://stories/%s.md"%key).contains("Eva"),key+" tekst")
	village._visit("maca")
	var book: Story = village.board.get_node("Story")
	book.pressed.emit()
	check(book.reading and book.player.playing,"Početak")
	if book.reading:
		book.player.seek(74)
		await get_tree().create_timer(0.3).timeout
		book.pressed.emit()
		check(not book.reading and not book.player.playing,"Pauza")
		check(absf(Story.bookmarks.maca-74.0)<2,"Mesto pauze")
		book.pressed.emit()
		await get_tree().create_timer(0.3).timeout
		check(book.player.get_playback_position()>71,"Nastavak")
		village.back()
		await get_tree().process_frame
		await get_tree().process_frame
		check(Story.bookmarks.has("maca") and not is_instance_valid(book),"Izlazak")
		village._visit("maca")
		book = village.board.get_node("Story")
		book.pressed.emit()
		await get_tree().create_timer(0.25).timeout
		check(book.player.get_playback_position()>71,"Ponovna poseta")
		book.restart.pressed.emit()
		await get_tree().create_timer(0.25).timeout
		check(book.player.playing and book.player.get_playback_position()<2,"Ispočetka")
		book.player.seek(book.player.stream.get_length()-0.2)
		await get_tree().create_timer(1.0).timeout
		check(not book.reading and not Story.bookmarks.has("maca"),"Kraj")
	village.queue_free()
	await get_tree().process_frame
	print("Stories FAILED" if failed else "Stories OK: %.1f min" % (total/60))
	get_tree().quit(1 if failed else 0)
