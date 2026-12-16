extends Node
## Izbor pisma za ceo tekst u igri. Izvorni tekst, ključevi i sačuvani
## napredak ostaju na latinici; ćirilica se dobija preslovljavanjem pri prikazu.
signal changed
const FILE := "user://pismo.cfg"
const LETTERS := "abcčćdđefghijklmnoprsštuvzž"
const CYRILLIC := "абцчћдђефгхијклмнопрсштувзж"
const PAIRS := {"lj":"љ","nj":"њ","dž":"џ"}
var cyrillic := false
var translation := Serbian.new()


class Serbian extends Translation:
	func _get_message(src_message: StringName, _context: StringName) -> StringName:
		return StringName(Pismo.to_cyrillic(String(src_message)))


## Deli reč na slova, a LJ, NJ i DŽ ostaju jedno slovo.
static func split_letters(word: String) -> Array[String]:
	var letters: Array[String] = []
	var i := 0
	while i < word.length():
		var pair := word.substr(i,2)
		if PAIRS.has(pair.to_lower()):
			letters.append(pair)
			i += 2
		else:
			letters.append(word[i])
			i += 1
	return letters


static func to_cyrillic(source: String) -> String:
	var result := ""
	for letter in split_letters(source):
		var lower := letter.to_lower()
		var index := LETTERS.find(lower)
		var mapped: String = PAIRS.get(lower,letter)
		if index >= 0: mapped = CYRILLIC[index]
		result += mapped.to_upper() if letter != lower else mapped
	return result


## Tekst u pismu koje je trenutno izabrano.
func text(source: String) -> String:
	return to_cyrillic(source) if cyrillic else source


func _ready() -> void:
	translation.locale = "sr_Cyrl"
	var config := ConfigFile.new()
	if config.load(FILE) == OK:
		cyrillic = config.get_value("ui","cyrillic",false)
	_apply()


func toggle() -> void:
	cyrillic = not cyrillic
	_apply()
	var config := ConfigFile.new()
	config.set_value("ui","cyrillic",cyrillic)
	if config.save(FILE) != OK: push_warning("Pismo nije sačuvano.")
	changed.emit()


func _apply() -> void:
	if cyrillic:
		TranslationServer.add_translation(translation)
	else:
		TranslationServer.remove_translation(translation)
	TranslationServer.set_locale("sr_Cyrl" if cyrillic else "sr_Latn")
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.evaScript && window.evaScript(%s)" % str(cyrillic),true)


## Dugme prikazuje trenutno pismo, a dodir ga menja.
func attach(button: Button, prefix := "") -> void:
	button.name = "Script"
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var label := func(): button.text = text(prefix + ("Ćirilica" if cyrillic else "Latinica"))
	label.call()
	changed.connect(label)
	button.tree_exiting.connect(func(): if changed.is_connected(label): changed.disconnect(label))
	button.pressed.connect(func():
		toggle()
		Audio.play("checkpoint")
	)
