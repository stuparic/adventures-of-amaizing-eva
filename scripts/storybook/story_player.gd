extends Button
## Knjiga pripada jednom posetiocu sela. U memoriji ostaje samo otvorena priča.
const Toy := preload("res://scripts/storybook/toy.gd")
const PURPLE := Color("7851aa")
const TEAL := Color("207e89")
static var bookmarks := {}
var key: String
var player := AudioStreamPlayer.new()
var request: HTTPRequest
var symbol := Toy.new()
var caption := Label.new()
var progress := ProgressBar.new()
var restart := Button.new()
var reading := false


func setup(friend: String) -> void:
	key = friend
	name = "Story"
	position = Vector2(82,207)
	size = Vector2(222,166)
	focus_mode = Control.FOCUS_NONE
	Game.Style.button(self,PURPLE)
	pressed.connect(_toggle)
	player.bus = Audio.BUS_SFX
	player.volume_db = Audio.VOICE_DB
	if OS.has_feature("web"):
		player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(player)
	player.finished.connect(_finished)
	symbol.position = Vector2(111,59)
	symbol.scale = Vector2.ONE*1.45
	add_child(symbol)
	caption.position = Vector2(0,99)
	caption.size = Vector2(222,39)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size",25)
	caption.add_theme_color_override("font_color",Color.WHITE)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caption)
	progress.show_percentage = false
	progress.position = Vector2(21,140)
	progress.size = Vector2(180,9)
	progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(progress)
	restart.size = Vector2(184,69)
	restart.position = Vector2(19,186)
	restart.focus_mode = Control.FOCUS_NONE
	restart.text = "↺  Ispočetka"
	restart.add_theme_font_size_override("font_size",22)
	Game.Style.button(restart,TEAL)
	restart.pressed.connect(_restart)
	add_child(restart)
	_idle()


func _display(kind: String, title: String) -> void:
	symbol.kind = kind
	symbol.queue_redraw()
	caption.text = title
	tooltip_text = title


func _idle() -> void:
	var resume := bookmarks.has(key)
	_display("listen" if resume else "book", "Nastavi" if resume else "Priča")
	if Audio.is_muted():
		caption.text = "Uključi zvuk"
	restart.visible = resume
	progress.visible = resume and player.stream != null
	set_process(false)


func _toggle() -> void:
	if request:
		return
	if reading:
		_stop()
		return
	if Audio.is_muted():
		Audio.set_muted(false)
	if player.stream:
		_play()
		return
	var file := key + ".ogg"
	if not OS.has_feature("web"):
		var path := "res://stories/audio/" + file
		if FileAccess.file_exists(path):
			player.stream = AudioStreamOggVorbis.load_from_file(path)
		_play()
		return
	# Učitaj samo izabranu priču, relativno prema direktorijumu igre na Pages.
	var base := str(JavaScriptBridge.eval("new URL('.',document.baseURI).href",true))
	request = HTTPRequest.new()
	request.timeout = 25
	request.body_size_limit = 4000000
	add_child(request)
	request.request_completed.connect(_downloaded)
	_display("book","Učitavam…")
	restart.hide()
	if request.request(base+"stories/"+file+"?v=4") != OK:
		_downloaded(-1,0,PackedStringArray(),PackedByteArray())


func _downloaded(result: int, code: int, _headers: PackedStringArray, bytes: PackedByteArray) -> void:
	request.queue_free()
	request = null
	if not is_visible_in_tree():
		return
	if result == HTTPRequest.RESULT_SUCCESS and code == 200 and bytes.slice(0,4).get_string_from_ascii() == "OggS":
		player.stream = AudioStreamOggVorbis.load_from_buffer(bytes)
	_play()


func _play() -> void:
	if not player.stream:
		_display("book","Probaj opet")
		return
	Audio.stop_speech()
	player.stream.loop = false
	var duration := player.stream.get_length()
	var offset := float(bookmarks.get(key,0.0))
	if offset >= duration - 1.0:
		offset = 0.0
	player.play(offset)
	reading = true
	progress.max_value = duration
	progress.value = offset
	progress.show()
	restart.show()
	_display("pause","Pauza")
	Audio.duck_music(duration-offset,Audio.MUSIC_DUCK_VOICE_DB)
	set_process(true)


func _restart() -> void:
	bookmarks.erase(key)
	if reading:
		player.stop()
		reading = false
	_toggle()


func _process(_delta: float) -> void:
	if reading:
		progress.value = player.get_playback_position()
		if Audio.is_muted() or not is_visible_in_tree():
			_stop()


func _stop() -> void:
	if reading:
		bookmarks[key] = maxf(player.get_playback_position()-0.35,0)
		player.stop()
		reading = false
		Audio.restore_music()
		_idle()


func _finished() -> void:
	reading = false
	bookmarks.erase(key)
	Audio.restore_music()
	_idle()


func _exit_tree() -> void:
	if request:
		request.cancel_request()
	_stop()
