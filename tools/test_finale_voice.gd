extends Node
## Pokrenuti uz --max-fps da i zvuk i animacija teku u realnom vremenu.

func _ready() -> void:
	Audio._muted = false
	Game.outfit = "flower"
	Game.completed = {}
	for level in Game.LEVELS:
		Game.completed[level.id] = true
	var finale := preload("res://scenes/finale.tscn").instantiate()
	add_child(finale)
	const TIMEOUT := 45.0
	var limit := get_tree().create_timer(TIMEOUT)
	var heard: Array[String] = []
	var previous := ""
	var interrupted := false
	while limit.time_left > 0.0:
		await get_tree().process_frame
		var key := ""
		if Audio.speaking():
			key = Audio._voice_friend.stream.resource_path.get_file().get_basename()
		if key != previous and key != "":
			if previous != "":
				interrupted = true
			heard.append(key)
			print(key, " ", snappedf(TIMEOUT - limit.time_left, 0.01))
		previous = key
		if finale._done:
			break
	var ok := heard == ["group_photo", "final_love"] and not interrupted
	finale.queue_free()
	Audio.stop_speech()
	Audio.stop_music()
	await get_tree().create_timer(0.5).timeout
	if not ok:
		push_error("Glasovi u finalu: " + str(heard))
	get_tree().quit(0 if ok else 1)
