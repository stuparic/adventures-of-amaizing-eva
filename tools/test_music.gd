extends Node
## Ne upisuje korisnička podešavanja.

var failed := false


func check(ok: bool, detail: String) -> void:
	if not ok:
		failed = true
		push_error(detail)


func _ready() -> void:
	Game.outfit = "flower"
	Audio._muted = false
	for island in Game.ISLANDS:
		Audio.play_biome_music(island.biome)
		var stream := Audio._music.stream as AudioStreamOggVorbis
		check(stream.resource_path == Audio.SCORE_PATH % island.biome, island.biome)
		check(stream.loop and stream.get_length() > 30, "Petlja " + island.biome)
		await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	check(not Audio._previous.playing, "Prethodna tema i dalje svira")
	var player := Audio._music
	Audio.play_biome_music(Game.ISLANDS[-1].biome)
	check(player == Audio._music and player.playing, "Ponovno pokretanje iste teme")
	Audio.duck_music(0.15)
	Audio.play_biome_music("livada")
	check(Audio._previous.playing and Audio._music.playing, "Prelaz")
	await get_tree().create_timer(0.35).timeout
	check(Audio._gain_db < Audio.MUSIC_DB - 5, "Utišavanje")
	await get_tree().create_timer(1.55).timeout
	check(is_equal_approx(Audio._music.volume_db, Audio.MUSIC_DB), "Vraćanje jačine")
	Audio.play_win_music()
	check(not Audio._music_win.stream.loop and Audio._music_win.playing, "Pobeda")
	for data in Game.LEVELS:
		var voice := Audio._load_friend_voice(data.friend)
		check(voice != null and voice.get_length() > 0, data.friend)
	for i in range(34, 44):
		var key := "encourage_%d" % i
		var voice := Audio._load_friend_voice(key, false)
		check(voice != null and voice.get_length() > 0, key)
	Audio.celebrate_rescue("maca")
	check(Audio.speaking() and not Audio._music_win.playing, "Govor bez fanfare")
	await get_tree().create_timer(0.4).timeout
	check(Audio._gain_db <= Audio.MUSIC_DUCK_VOICE_DB + 0.1, "Muzika tokom govora")
	Audio.stop_speech()
	check(not Audio.speaking() and Audio._gain_db == Audio.MUSIC_DB, "Prekid govora")
	Audio.stop_music()
	Audio._muted = true
	Audio.celebrate_rescue("zeka")
	check(not Audio.speaking(), "Govor dok je zvuk isključen")
	Audio.play_biome_music("bajka")
	check(not Audio._music.playing, "Tišina")
	Audio._muted = false
	Audio.play_music()
	check(Audio._music.stream.resource_path.ends_with("/bajka.ogg"), "Izbor dok je zvuk isključen")
	Game.outfit = "classic"
	Audio.play_biome_music("livada")
	check(Audio._music.stream.resource_path == Audio.BIOME_MUSIC.livada, "Klasična tema")
	Audio.stop_music()
	await get_tree().create_timer(0.25).timeout
	print("Music FAILED" if failed else "Music OK")
	get_tree().quit(1 if failed else 0)
