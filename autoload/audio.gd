extends Node
## Centralni audio menadzer. Autoload, dostupan svuda kao `Audio`.
##
## Bajkoviti izgled koristi snimljene instrumente, klasični originalne teme.
##
## Koriscenje:
##   Audio.play("star")
##   Audio.play_music()
##   Audio.set_muted(true)

const SFX_PATH := "res://audio/sfx_%s.wav"

## Glasnost po zvuku u decibelima. Podesavaj ovde ako je nesto
## previse/premalo glasno u odnosu na ostalo.
const SFX_DB := {
	"jump": -8.0,
	"land": -14.0,
	"star": -7.0,
	"heart": -5.0,
	"stomp": -7.0,
	"hurt": -6.0,
	"checkpoint": -7.0,
	"meow": -4.0,
	"win": -4.0,
	"gameover": -6.0,
}

## Broj paralelnih SFX kanala. Zvezdice u nizu se ne prekidaju.
const VOICES := 10

const MUSIC_DB := -14.0        # muzika je tiha podloga, ne takmici se sa SFX
const MUSIC_DUCK_DB := -24.0   # jos tise dok traje fanfara

## --- SNIMLJENI GLAS (opciono) ---
## Ako postoji fajl audio/voice_win.wav (ili .ogg / .mp3), pusta se na
## pobednickom ekranu umesto sintetickе fanfare.
##
## Kako da snimis - vidi README, sekciju "Snimljeni glas".
## Fajl NE mora da postoji: ako ga nema, igra normalno radi sa fanfarom.
const VOICE_WIN_PATHS: Array[String] = [
	"res://audio/voice_win.wav",
	"res://audio/voice_win.ogg",
	"res://audio/voice_win.mp3",
]

## Glas je glasniji od svega - to je poruka detetu, mora da se cuje jasno.
const VOICE_DB := -1.0

## Dok glas govori, muzika se utisa jos vise da ne smeta razumevanju.
const MUSIC_DUCK_VOICE_DB := -30.0

## --- GLAS PO PRIJATELJU (opciono) ---
##
## Ako postoji audio/voice/<vrsta>.wav, pusta se kad Eva oslobodi tog
## prijatelja: "Bravo Eva! Oslobodila si macu Carlija!".
##
## Snima se alatom tools/snimi_glas.py. Fajlovi su LICNI i gitignorovani,
## kao voice_win.wav - igra radi i bez njih.
##
## audio/voice/_opste.wav je rezerva: ako za nekog prijatelja nema snimka,
## pusta se opsta recenica ("...novog drugara!").
const VOICE_DIR := "res://audio/voice/"
const VOICE_FALLBACK := "_opste"
const VOICE_EXTS: Array[String] = [".wav", ".ogg", ".mp3"]

var _streams: Dictionary = {}
var _voices: Array[AudioStreamPlayer] = []
var _voice_idx := 0
var _music: AudioStreamPlayer
var _previous: AudioStreamPlayer
var _crossfade: Tween
var _music_win: AudioStreamPlayer
var _storybook_cues := {}
var _gain_db := MUSIC_DB:
	set(value):
		_gain_db = value
		_mix()
var _blend := 1.0:
	set(value):
		_blend = value
		_mix()
var _voice_win: AudioStreamPlayer
var _has_voice_win := false
## Glas po prijatelju: vrsta -> AudioStream. Ucitava se lenjo, na prvi
## poziv, da start igre ne ceka 33 fajla.
var _friend_voices: Dictionary = {}
var _voice_friend: AudioStreamPlayer
var _muted := false
var _duck_tween: Tween = null

## Busevi se prave u kodu, ne preko default_bus_layout.tres - tako ne
## zavisi od uvoza resursa i radi isto na webu i na desktopu.
const BUS_MUSIC := "Music"
const BUS_SFX := "Sfx"

## --- MUZIKA PO BIOMU ---
##
## Originalne teme za klasični izgled.
## Sve su CC0 (bez obaveze pripisivanja) - autori u CREDITS.md.
##
## Kljuc je isti kao `biome` u LevelBase i BiomeArt.PALETTES.
const BIOME_MUSIC := {
	"livada": "res://audio/music_livada.ogg",
	"plaza": "res://audio/music_plaza.ogg",
	"dzungla": "res://audio/music_dzungla.ogg",
	"pustinja": "res://audio/music_pustinja.ogg",
	"sneg": "res://audio/music_sneg.ogg",
	"vulkan": "res://audio/music_vulkan.ogg",
}

const SCORE_PATH := "res://audio/storybook/%s.ogg"
var _current_biome := ""


## Napravi Music i Sfx busove ako ih nema.
func _setup_buses() -> void:
	for bus_name in [BUS_MUSIC, BUS_SFX]:
		if AudioServer.get_bus_index(bus_name) != -1:
			continue
		var idx := AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")


## Playback tip za web.
##
## Podrazumevani "Sample" playback u single-threaded web buildu NE prolazi
## kroz audio buseve - a nasa muzika ide preko Music busa, pa se gubi.
## "Stream" prolazi kroz buseve; ima vecu latenciju, sto je za platformer
## nevidljivo.
##
## Postavlja se PO PLEJERU, ne kroz project.godot. Mereno: podesavanje
## audio/general/default_playback_type.web se cita iz project.godot
## (has_setting = true, vrednost 1) ali ga Godot NE pakuje u
## project.binary - u exportovanom .pck ga nema ni jednom. Znaci kroz
## podesavanje nikad ne stigne do web builda.
##
## Koristi se ENUM, ne broj: izmereno da je STREAM = 1 a SAMPLE = 2, pa
## bi pogodjena "2" postavila upravo ono sto ne radi.


## Primeni Stream playback na plejer, samo na webu.
func _apply_web_playback(p: AudioStreamPlayer) -> void:
	if OS.has_feature("web"):
		p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM


func _ready() -> void:
	_setup_buses()
	# Ucitaj SFX-ove.
	for key: String in SFX_DB:
		var path: String = SFX_PATH % key
		var stream: AudioStream = load(path)
		if stream != null:
			_streams[key] = stream
		else:
			push_warning("Audio: nema fajla %s" % path)

	# Kanali za SFX.
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = BUS_SFX
		_apply_web_playback(p)
		add_child(p)
		_voices.append(p)

	for cue in ["star", "heart", "checkpoint"]:
		_storybook_cues[cue] = load(SCORE_PATH % cue)
	_music = _music_player()
	_previous = _music_player()
	_music_win = _music_player()
	_music_win.volume_db = MUSIC_DB + 4.0
	_load_voice_win()
	_setup_friend_voice()
	_load_mode()


## Trazi snimljeni glas. Ako ga nema, igra radi normalno sa fanfarom.
func _load_voice_win() -> void:
	# Snimljeni glas ide na Sfx: to je poruka detetu, ne pozadinska
	# muzika - treba da se cuje i kad je muzika iskljucena.
	_voice_win = AudioStreamPlayer.new()
	_voice_win.bus = BUS_SFX
	_voice_win.volume_db = VOICE_DB
	_apply_web_playback(_voice_win)
	add_child(_voice_win)

	for path in VOICE_WIN_PATHS:
		# ResourceLoader.exists() a ne load() - load() na fajl koji ne
		# postoji ispisuje gresku u konzolu.
		if not ResourceLoader.exists(path):
			continue
		var stream: AudioStream = load(path)
		if stream == null:
			continue
		# Snimljeni glas ne sme da se vrti u petlji.
		if stream is AudioStreamWAV:
			(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED
		elif stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = false
		elif stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = false
		_voice_win.stream = stream
		_has_voice_win = true
		print("Audio: snimljeni glas ucitan (%s, %.1fs)" % [path, stream.get_length()])
		return


func has_voice_win() -> bool:
	return _has_voice_win


## --- GLAS PO PRIJATELJU ---

func _setup_friend_voice() -> void:
	# Isti bus i glasnoca kao voice_win: to je poruka detetu, mora da se
	# cuje jasno i kad je muzika tiha.
	_voice_friend = AudioStreamPlayer.new()
	_voice_friend.bus = BUS_SFX
	_voice_friend.volume_db = VOICE_DB
	_apply_web_playback(_voice_friend)
	add_child(_voice_friend)


## Ucitaj snimak za jednog prijatelja. Vraca null ako ga nema.
##
## Lenjo: prvi poziv trazi fajl, ostali citaju iz kesa. Kesira se i
## NEUSPEH (kao null), da se fajl ne trazi 33 puta po nivou.
func _load_friend_voice(kind: String) -> AudioStream:
	if _friend_voices.has(kind):
		return _friend_voices[kind]

	var found: AudioStream = null
	for ext in VOICE_EXTS:
		var path := VOICE_DIR + kind + ext
		# ResourceLoader.exists() a ne load() - load() na fajl koji ne
		# postoji ispisuje gresku u konzolu.
		if not ResourceLoader.exists(path):
			continue
		var stream: AudioStream = load(path)
		if stream == null:
			continue
		# Glas ne sme da se vrti u petlji.
		if stream is AudioStreamWAV:
			(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED
		elif stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = false
		elif stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = false
		found = stream
		break

	_friend_voices[kind] = found
	return found


## Ima li snimak za ovog prijatelja (ili opstu rezervu)?
func has_friend_voice(kind: String) -> bool:
	if _load_friend_voice(kind) != null:
		return true
	return _load_friend_voice(VOICE_FALLBACK) != null


## Pusti "Bravo Eva! Oslobodila si <prijatelja>!".
##
## Ako za tu vrstu nema snimka, pusta opstu recenicu. Ako ni nje nema,
## vraca false i nivo pusta obicnu fanfaru.
func play_friend_voice(kind: String) -> bool:
	if _muted:
		return false

	var stream := _load_friend_voice(kind)
	if stream == null:
		stream = _load_friend_voice(VOICE_FALLBACK)
	if stream == null:
		return false

	_voice_friend.stream = stream
	_voice_friend.play()
	# Utisaj muziku dok govori, pa je vrati.
	duck_music(stream.get_length(), MUSIC_DUCK_VOICE_DB)
	return true


## Pusti zvucni efekat. `name` je kljuc iz SFX_DB (bez "sfx_" prefiksa).
## `pitch_var` daje blagu varijaciju visine da ponavljanje ne zvuci robotski.
func play(name: String, pitch_var := 0.06, pitch := 1.0) -> void:
	if _muted or not _streams.has(name):
		return

	var p := _voices[_voice_idx]
	_voice_idx = (_voice_idx + 1) % VOICES

	var acoustic := Game.storybook and _storybook_cues.has(name)
	p.stream = _storybook_cues[name] if acoustic else _streams[name]
	p.volume_db = float(SFX_DB.get(name, -8.0)) - (5.0 if acoustic else 0.0)
	# Bez nasumičnog raštimavanja melodijskih tonova.
	p.pitch_scale = pitch if acoustic else pitch * (1.0 + randf_range(-pitch_var, pitch_var))
	p.play()


func _music_player() -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = BUS_MUSIC
	_apply_web_playback(player)
	add_child(player)
	return player


## Glas i fanfara utišavaju oba kanala i tokom prelaza između ostrva.
func _mix() -> void:
	_music.volume_db = _gain_db + linear_to_db(maxf(0.0001, sin(_blend * PI / 2)))
	_previous.volume_db = _gain_db + linear_to_db(maxf(0.0001, cos(_blend * PI / 2)))


func play_biome_music(biome: String) -> void:
	_current_biome = biome
	if _muted:
		return
	_ensure_master_audible()
	var path: String = BIOME_MUSIC.get(biome, BIOME_MUSIC.livada)
	if Game.storybook and ResourceLoader.exists(SCORE_PATH % biome):
		path = SCORE_PATH % biome
	if _music.stream != null and _music.stream.resource_path == path and _music.playing:
		return
	var stream := load(path) as AudioStreamOggVorbis
	if stream == null:
		return
	stream.loop = true
	if _crossfade:
		_crossfade.kill()
	# Pri brzom listanju zadrži glasniju temu umesto da naglo pojačaš
	# onu koja je upravo počela da svira.
	if _previous.playing and _blend < 0.5:
		var quieter := _music
		_music = _previous
		_previous = quieter
		_blend = 1.0 - _blend
	_previous.stop()
	if _music.stream == stream and _music.playing:
		_crossfade = create_tween()
		_crossfade.tween_property(self, "_blend", 1.0, 0.15)
		return
	var outgoing := _music
	_music = _previous
	_previous = outgoing
	_music.stream = stream
	_blend = 0.0
	_music.play()
	_crossfade = create_tween()
	_crossfade.tween_property(self, "_blend", 1.0, 0.85 if outgoing.playing else 0.35)
	_crossfade.tween_callback(outgoing.stop)


## Sigurnosna mreza: vrati Master bus na 0 dB ako je zaostao utisan.
##
## PauseMgr fejduje Master na -80 dB pri gubitku fokusa i vraca ga na
## zapamcenu vrednost. Ako se to dvoje preklopi u nepovoljnom trenutku,
## Master ostane na medjuvrednosti i cela igra svira nemo iako su i
## muzika i busevi ispravni.
##
## Mereno: Master je na webu zavrsavao na -27.8 dB dok je _music.playing
## bio true. Zato se pri svakom pustanju muzike proveri i ispravi.
## Prag -0.5 dB: sve ispod toga je nenamerno (mute ide kroz bus mute,
## ne kroz volumen).
func _ensure_master_audible() -> void:
	# NE diraj dok je igra pauzirana - tada je utisavanje namerno i ovo
	# bi se borilo sa PauseMgr-ovim fade-om.
	var pm := get_node_or_null("/root/PauseMgr")
	if pm != null and pm.has_method("is_paused_by_us") and pm.is_paused_by_us():
		return

	var m := AudioServer.get_bus_index("Master")
	if m < 0:
		return
	if AudioServer.get_bus_volume_db(m) < -0.5:
		AudioServer.set_bus_volume_db(m, 0.0)


func play_music() -> void:
	play_biome_music(_current_biome if not _current_biome.is_empty() else "livada")


func stop_music() -> void:
	if _crossfade:
		_crossfade.kill()
	if _duck_tween:
		_duck_tween.kill()
	_music.stop()
	_previous.stop()
	_music_win.stop()
	_gain_db = MUSIC_DB


## Utisaj muziku privremeno (dok traje fanfara ili glas), pa je vrati.
## Cuva referencu na tween: novi duck prekida stari, inace se dva tweena
## bore za volume_db i muzika ostane trajno utisana.
func duck_music(duration := 3.0, duck_to := MUSIC_DUCK_DB) -> void:
	if not _music.playing:
		return

	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()

	_duck_tween = create_tween()
	_duck_tween.tween_property(self, "_gain_db", duck_to, 0.3)
	_duck_tween.tween_interval(duration)
	_duck_tween.tween_property(self, "_gain_db", MUSIC_DB, 1.2)


## Pobednicka tema + utisana podloga.
func play_win_music() -> void:
	if _muted:
		return
	if Game.storybook:
		_music_win.stream = load(SCORE_PATH % "bravo")
	else:
		play("win")
		_music_win.stream = load("res://audio/music_win.wav")
	duck_music(_music_win.stream.get_length(), -32.0 if Game.storybook else MUSIC_DUCK_DB)
	_music_win.play()


## Pusti snimljeni glas i utisaj muziku dok govori.
## Vraca true ako glas postoji i pusten je.
func play_voice_win() -> bool:
	if _muted or not _has_voice_win:
		return false

	var dur := _voice_win.stream.get_length()
	_voice_win.play()

	# Utisaj muziku dok govori, pa je vrati. Ide kroz duck_music da bi
	# prekinuo eventualni prethodni duck (npr. od fanfare).
	duck_music(dur, MUSIC_DUCK_VOICE_DB)

	return true


## --- MUTE: jedno dugme, gasi SVE ---

const MODE_PATH := "user://audio.json"


## Iskljuci/ukljuci sav zvuk. Jedno dugme, gasi SVE - i muziku i efekte.
##
## Gusi Music i Sfx bus, NE Master. Master je zauzet: PauseMgr fejduje
## njegov volumen na -80dB kad se prozor minimizuje i vraca ga na
## zapamcenu vrednost. Kad se mute i taj fade preklope, Master ostane
## na tudjoj vrednosti i dugme naizgled ne radi.
##
## Odvojeni busevi resavaju to: mute i fade vise ne diraju isti kanal.
func set_muted(value: bool) -> void:
	_muted = value
	AudioServer.set_bus_mute(AudioServer.get_bus_index(BUS_MUSIC), value)
	AudioServer.set_bus_mute(AudioServer.get_bus_index(BUS_SFX), value)

	if value:
		# Zaustavi muziku, ne samo utisaj - inace tece nemo i posle
		# vracanja zvuka ulazi na sredini petlje.
		stop_music()
	else:
		# Vrati muziku odmah: dete ne treba da ceka sledeci nivo da bi
		# cuo da je zvuk vracen.
		play_music()

	_save_mode()


func is_muted() -> bool:
	return _muted


func toggle_mute() -> void:
	set_muted(not _muted)


## --- Pamcenje izbora ---

func _save_mode() -> void:
	var f := FileAccess.open(MODE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"muted": _muted}))
	f.close()


func _load_mode() -> void:
	if not FileAccess.file_exists(MODE_PATH):
		return
	var f := FileAccess.open(MODE_PATH, FileAccess.READ)
	if f == null:
		return
	var raw := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary and (parsed as Dictionary).has("muted"):
		# Primeni tiho, bez play_music() i bez ponovnog upisa.
		_muted = bool((parsed as Dictionary)["muted"])
		AudioServer.set_bus_mute(AudioServer.get_bus_index(BUS_MUSIC), _muted)
		AudioServer.set_bus_mute(AudioServer.get_bus_index(BUS_SFX), _muted)
