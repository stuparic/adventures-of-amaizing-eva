extends Node
## Globalno stanje igre + sva podesavanja tezine na jednom mestu.
## Ovo je autoload, dostupan svuda kao `Game`.

# --- TEZINA: ovo su brojke koje menjas kad Eva igra ---
# Sve je namerno "lako": veliki skok, sporo padanje, puno vremena za gresku.

## Skok je namerno JAK, jer je merenje pokazalo da je stara vrednost bila
## pretezak za dete:
##
## Ranije (JUMP=-370, GS=0.72, kazna za pustanje 1.7x) skok je nosio 171px
## SAMO ako se taster DRZI. Kad dete samo tapne - a petogodisnjak skoro
## uvek tapne - nosio je 113px, dok su praznine u nivoima do 144px. Tap
## dakle nije prelazio ni obicne praznine, pa je igra izgledala pokvareno.
##
## Sada tap nosi 194px, drzanje 224px: dete prelazi ceo nivo i bez ucenja
## da taster treba drzati. Drzanje i dalje daje visi skok, pa se vestina
## nagradjuje - samo nije uslov za prolaz.
const PLAYER_SPEED := 162.0          # brzina hodanja (px/s)
const PLAYER_JUMP_VELOCITY := -400.0 # jacina skoka (negativno = gore)
const PLAYER_GRAVITY_SCALE := 0.64   # <1 = sporije padanje, vise vremena u vazduhu

## Coyote time: koliko dugo posle silaska sa platforme skok jos radi.
## Dete cesto pritisne skok tek kad je vec palo sa ivice - ovo to prasta.
const COYOTE_TIME := 0.25

## Jump buffer: ako pritisne skok malo pre sletanja, skok se pamti i odradi.
const JUMP_BUFFER_TIME := 0.28

## Neranjivost posle udarca - dovoljno duga da dete stigne da se izmakne.
const INVULN_TIME := 2.0

const MAX_HEARTS := 5                # broj zivota (Mario ima 1-2, mi dajemo 5)

## Kad padne u rupu ili je pogodjena: vraca se na poslednji checkpoint,
## NE na pocetak nivoa. Ovo je najvaznija stvar za dete.
const RESPAWN_DELAY := 0.6

## Ukupan broj zvezdica u nivou - postavlja LevelBase pri gradnji,
## da winning screen moze da prikaze "12 / 29".
var total_stars: int = 0

# --- NIVOI I MAPA SVETA ---

## Definicija svih nivoa. `scene` je prazan za nivoe koji jos ne postoje -
## na mapi se prikazuju kao zatvorene tacke ("Uskoro").
##
## Kad napravis nov nivo: napisi scenu i upisi putanju u `scene`.
## Sve ostalo (mapa, putevi, otkljucavanje) radi samo.
## OSTRVA - definisana odvojeno od nivoa, jer na jednom ostrvu moze da
## bude vise nivoa. `biome` odredjuje kako ostrvo izgleda.
const ISLANDS: Array[Dictionary] = [
	{"id": "livada",   "name": "Zelena livada",   "biome": "livada",
	 "pos": Vector2(340, 700),   "size": Vector2(760, 520)},
	{"id": "plaza",    "name": "Sunčana plaža",   "biome": "plaza",
	 "pos": Vector2(1180, 300),  "size": Vector2(700, 470)},
	{"id": "dzungla",  "name": "Divlja džungla",  "biome": "dzungla",
	 "pos": Vector2(1900, 880),  "size": Vector2(800, 540)},
	{"id": "pustinja", "name": "Zlatna pustinja", "biome": "pustinja",
	 "pos": Vector2(2760, 300),  "size": Vector2(740, 490)},
	{"id": "sneg",     "name": "Ledeni vrhovi",   "biome": "sneg",
	 "pos": Vector2(3560, 880),  "size": Vector2(760, 510)},
	{"id": "vulkan",   "name": "Vatrena gora",    "biome": "vulkan",
	 "pos": Vector2(4400, 340),  "size": Vector2(720, 500)},

	# --- Drugi red arhipelaga ---
	#
	# Novih 9 ostrva ide u DRUGI RED ispod prvog, ne u nastavku linije: u
	# jednom redu bi mapa bila koridor od ~12000px, sto je na telefonu
	# neupotrebljivo. Lanac zato ide desno do "podvodni", pa se vraca
	# unazad, pa spusta - kao zmija.
	#
	# Razmaci su MERENI prema postojecim ostrvima: u normalizovanoj metrici
	# (1.0 = ivice se dodiruju) postojeci susedi su na 1.41-1.59, a ovde
	# nijedan par nije blizi od 1.41. Prva verzija je imala povratni red
	# previse visoko (dzungla-slatkisi na 0.64) i ostrva su se preklapala.
	{"id": "podvodni", "name": "Podvodni grad",    "biome": "podvodni",
	 "pos": Vector2(5240, 900),  "size": Vector2(760, 510)},
	{"id": "oblaci",   "name": "Ostrvo u oblacima", "biome": "oblaci",
	 "pos": Vector2(4640, 1500), "size": Vector2(760, 500)},
	{"id": "pecina",   "name": "Kristalna pećina", "biome": "pecina",
	 "pos": Vector2(3800, 2040), "size": Vector2(780, 520)},
	{"id": "bajka",    "name": "Čarobna šuma",     "biome": "bajka",
	 "pos": Vector2(2960, 1500), "size": Vector2(760, 500)},
	{"id": "slatkisi", "name": "Ostrvo slatkiša",  "biome": "slatkisi",
	 "pos": Vector2(2120, 2040), "size": Vector2(780, 520)},
	{"id": "svemir",   "name": "Zvezdana stanica", "biome": "svemir",
	 "pos": Vector2(1280, 1500), "size": Vector2(760, 500)},
	{"id": "mocvara",  "name": "Zelena močvara",   "biome": "mocvara",
	 "pos": Vector2(440, 2040),  "size": Vector2(780, 520)},
	{"id": "bambus",   "name": "Bambusov gaj",     "biome": "bambus",
	 "pos": Vector2(1050, 2740), "size": Vector2(780, 520)},
	{"id": "rif",      "name": "Koralni rif",      "biome": "rif",
	 "pos": Vector2(1950, 3220), "size": Vector2(760, 500)},
	{"id": "med", "name": "Medni vrt", "biome": "livada",
	 "pos": Vector2(2840, 2730), "size": Vector2(780, 520)},
	{"id": "lokvanj", "name": "Bara lokvanja", "biome": "mocvara",
	 "pos": Vector2(3700, 3240), "size": Vector2(780, 520)},
	{"id": "duga", "name": "Dolina duge", "biome": "bajka",
	 "pos": Vector2(4530, 2630), "size": Vector2(780, 520)},
	{"id": "biser", "name": "Biserni zaliv", "biome": "plaza",
	 "pos": Vector2(5410, 3220), "size": Vector2(780, 520)},
	{"id": "noc", "name": "Noćno nebo", "biome": "svemir",
	 "pos": Vector2(5470, 2120), "size": Vector2(780, 520)},
]

##
## Kad napravis nov nivo: upisi `scene`. Prazan `scene` = "uskoro".
## NIVOI. `island` je id ostrva; `pos` je pozicija tacke.
## `kind` odredjuje TIP nivoa:
##   "platform"  - skakanje, kao klasicni Mario
##   "dots"      - spoji tacke po brojevima
##   "color"     - bojenje slike
##   "dress"     - obuci lutku
##   "match"     - spoji parove
##   "count"     - prebroj i izaberi
##
## Nivoi na ISTOM ostrvu spajaju se KOPNENIM putem (Eva ide peske).
## Nivoi na RAZLICITIM ostrvima spajaju se MORSKIM putem (brodicem).
const LEVELS: Array[Dictionary] = [
	# --- Zelena livada ---
	{"id": "livada_1", "name": "Prvi koraci", "scene": "res://scenes/levels/livada_1.tscn",
	 "island": "livada", "pos": Vector2(140, 640), "kind": "platform",
	 "friend": "maca"},
	{"id": "livada_2", "name": "Spoji zvezdice", "scene": "res://scenes/levels/livada_2.tscn",
	 "island": "livada", "pos": Vector2(380, 810), "kind": "dots",
	 "friend": "zeka"},
	{"id": "livada_3", "name": "Kroz šumu", "scene": "res://scenes/levels/livada_3.tscn",
	 "island": "livada", "pos": Vector2(600, 620), "kind": "platform",
	 "friend": "veverica"},

	# --- Sunčana plaža ---
	{"id": "plaza_1", "name": "Oboji školjku", "scene": "res://scenes/levels/plaza_1.tscn",
	 "island": "plaza", "pos": Vector2(990, 260), "kind": "color",
	 "friend": "delfin"},
	{"id": "plaza_2", "name": "Palmin gaj", "scene": "res://scenes/levels/plaza_2.tscn",
	 "island": "plaza", "pos": Vector2(1340, 380), "kind": "platform",
	 "friend": "ptica"},

	# --- Divlja džungla ---
	{"id": "dzungla_1", "name": "Gusto lišće", "scene": "res://scenes/levels/dzungla_1.tscn",
	 "island": "dzungla", "pos": Vector2(1660, 800), "kind": "platform",
	 "friend": "panda"},
	{"id": "dzungla_2", "name": "Nađi parove", "scene": "res://scenes/levels/dzungla_2.tscn",
	 "island": "dzungla", "pos": Vector2(1930, 990), "kind": "match",
	 "friend": "koala"},
	{"id": "dzungla_3", "name": "Skrivena reka", "scene": "res://scenes/levels/dzungla_3.tscn",
	 "island": "dzungla", "pos": Vector2(2180, 790), "kind": "platform",
	 "friend": "kornjaca"},

	# --- Zlatna pustinja ---
	{"id": "pustinja_1", "name": "Vruće dine", "scene": "res://scenes/levels/pustinja_1.tscn",
	 "island": "pustinja", "pos": Vector2(2560, 260), "kind": "platform",
	 "friend": "lisica"},
	{"id": "pustinja_2", "name": "Obuci Budžumboru", "scene": "res://scenes/levels/pustinja_2.tscn",
	 "island": "pustinja", "pos": Vector2(2950, 380), "kind": "dress",
	 "friend": "sova"},

	# --- Ledeni vrhovi ---
	{"id": "sneg_1", "name": "Snežna staza", "scene": "res://scenes/levels/sneg_1.tscn",
	 "island": "sneg", "pos": Vector2(3360, 830), "kind": "platform",
	 "friend": "pingvin"},
	{"id": "sneg_2", "name": "Prebroj pahulje", "scene": "res://scenes/levels/sneg_2.tscn",
	 "island": "sneg", "pos": Vector2(3750, 950), "kind": "count",
	 "friend": "jez"},

	# --- Vatrena gora ---
	{"id": "vulkan_1", "name": "Crna staza", "scene": "res://scenes/levels/vulkan_1.tscn",
	 "island": "vulkan", "pos": Vector2(4210, 300), "kind": "platform",
	 "friend": "macak"},
	{"id": "vulkan_2", "name": "Vrh vulkana", "scene": "res://scenes/levels/vulkan_2.tscn",
	 "island": "vulkan", "pos": Vector2(4580, 420), "kind": "platform",
	 "friend": "kuca"},
	# Vulkan je bio jedino ostrvo bez mini-igre - dodata da svako ostrvo
	# ima i jednu, kao na ostalim ostrvima.
	{"id": "vulkan_3", "name": "Ponovi vatru", "scene": "res://scenes/levels/vulkan_3.tscn",
	 "island": "vulkan", "pos": Vector2(4340, 480), "kind": "sequence",
	 "friend": "feniks"},
	# --- Podvodni grad ---
	{"id": "podvodni_1", "name": "Potonuli grad", "scene": "res://scenes/levels/podvodni_1.tscn",
	 "island": "podvodni", "pos": Vector2(5070, 840), "kind": "platform",
	 "friend": "hobotnica"},
	{"id": "podvodni_2", "name": "Uklopi oblike", "scene": "res://scenes/levels/podvodni_2.tscn",
	 "island": "podvodni", "pos": Vector2(5410, 1010), "kind": "shapes",
	 "friend": "morskikonj"},

	# --- Ostrvo u oblacima ---
	{"id": "oblaci_1", "name": "Skok po oblacima", "scene": "res://scenes/levels/oblaci_1.tscn",
	 "island": "oblaci", "pos": Vector2(4470, 1440), "kind": "platform",
	 "friend": "labud"},
	{"id": "oblaci_2", "name": "Ponovi redosled", "scene": "res://scenes/levels/oblaci_2.tscn",
	 "island": "oblaci", "pos": Vector2(4810, 1610), "kind": "sequence",
	 "friend": "zmaj"},

	# --- Kristalna pećina ---
	{"id": "pecina_1", "name": "Mračni hodnik", "scene": "res://scenes/levels/pecina_1.tscn",
	 "island": "pecina", "pos": Vector2(3630, 1980), "kind": "platform",
	 "friend": "slepimis"},
	{"id": "pecina_2", "name": "Nađi različito", "scene": "res://scenes/levels/pecina_2.tscn",
	 "island": "pecina", "pos": Vector2(3970, 2150), "kind": "odd",
	 "friend": "krtica"},

	# --- Čarobna šuma ---
	{"id": "bajka_1", "name": "Pečurke i vile", "scene": "res://scenes/levels/bajka_1.tscn",
	 "island": "bajka", "pos": Vector2(2790, 1440), "kind": "platform",
	 "friend": "jelen"},
	{"id": "bajka_2", "name": "Prva glasa", "scene": "res://scenes/levels/bajka_2.tscn",
	 "island": "bajka", "pos": Vector2(3130, 1610), "kind": "letters",
	 "friend": "vila"},

	# --- Ostrvo slatkiša ---
	{"id": "slatkisi_1", "name": "Kolač i karamela", "scene": "res://scenes/levels/slatkisi_1.tscn",
	 "island": "slatkisi", "pos": Vector2(1950, 1980), "kind": "platform",
	 "friend": "medvedic"},
	{"id": "slatkisi_2", "name": "Saberi bombone", "scene": "res://scenes/levels/slatkisi_2.tscn",
	 "island": "slatkisi", "pos": Vector2(2290, 2150), "kind": "addition",
	 "friend": "vevericaB"},

	# --- Zvezdana stanica ---
	{"id": "svemir_1", "name": "Skok bez gravitacije", "scene": "res://scenes/levels/svemir_1.tscn",
	 "island": "svemir", "pos": Vector2(1110, 1440), "kind": "platform",
	 "friend": "vanzemaljac"},
	{"id": "svemir_2", "name": "Lavirint do rakete", "scene": "res://scenes/levels/svemir_2.tscn",
	 "island": "svemir", "pos": Vector2(1450, 1610), "kind": "maze",
	 "friend": "robot"},

	# --- Zelena močvara ---
	{"id": "mocvara_1", "name": "Preko trske", "scene": "res://scenes/levels/mocvara_1.tscn",
	 "island": "mocvara", "pos": Vector2(270, 1980), "kind": "platform",
	 "friend": "dabar"},
	{"id": "mocvara_2", "name": "Uklopi oblike 2", "scene": "res://scenes/levels/mocvara_2.tscn",
	 "island": "mocvara", "pos": Vector2(610, 2150), "kind": "shapes",
	 "friend": "vidra"},

	# --- Bambusov gaj ---
	{"id": "bambus_1", "name": "Uz bambus", "scene": "res://scenes/levels/bambus_1.tscn",
	 "island": "bambus", "pos": Vector2(880, 2680), "kind": "platform",
	 "friend": "crvenapanda"},
	{"id": "bambus_2", "name": "Ponovi melodiju", "scene": "res://scenes/levels/bambus_2.tscn",
	 "island": "bambus", "pos": Vector2(1220, 2850), "kind": "sequence",
	 "friend": "zmajcic"},

	# --- Koralni rif ---
	{"id": "rif_1", "name": "Kroz koral", "scene": "res://scenes/levels/rif_1.tscn",
	 "island": "rif", "pos": Vector2(1780, 3160), "kind": "platform",
	 "friend": "mornarka"},
	{"id": "rif_2", "name": "Nađi različito 2", "scene": "res://scenes/levels/rif_2.tscn",
	 "island": "rif", "pos": Vector2(2120, 3330), "kind": "odd",
	 "friend": "rakic"},
	{"id": "med_1", "name": "Cvetne stepenice", "scene": "res://scenes/levels/med_1.tscn",
	 "island": "med", "pos": Vector2(2670, 2670), "kind": "platform",
	 "friend": "pcela"},
	{"id": "med_2", "name": "Šarena krila", "scene": "res://scenes/levels/med_2.tscn",
	 "island": "med", "pos": Vector2(3010, 2840), "kind": "puzzle",
	 "friend": "leptir"},
	{"id": "lokvanj_1", "name": "Skok po lokvanjima", "scene": "res://scenes/levels/lokvanj_1.tscn",
	 "island": "lokvanj", "pos": Vector2(3530, 3180), "kind": "platform",
	 "friend": "zabica"},
	{"id": "lokvanj_2", "name": "Put do kućice", "scene": "res://scenes/levels/lokvanj_2.tscn",
	 "island": "lokvanj", "pos": Vector2(3870, 3350), "kind": "puzzle",
	 "friend": "puzic"},
	{"id": "duga_1", "name": "Mekana brda", "scene": "res://scenes/levels/duga_1.tscn",
	 "island": "duga", "pos": Vector2(4360, 2570), "kind": "platform",
	 "friend": "jagnje"},
	{"id": "duga_2", "name": "Dugina ogrlica", "scene": "res://scenes/levels/duga_2.tscn",
	 "island": "duga", "pos": Vector2(4700, 2740), "kind": "puzzle",
	 "friend": "jednorog"},
	{"id": "biser_1", "name": "Preko talasa", "scene": "res://scenes/levels/biser_1.tscn",
	 "island": "biser", "pos": Vector2(5240, 3160), "kind": "platform",
	 "friend": "kit"},
	{"id": "biser_2", "name": "Gde je biser?", "scene": "res://scenes/levels/biser_2.tscn",
	 "island": "biser", "pos": Vector2(5580, 3330), "kind": "puzzle",
	 "friend": "skoljka"},
	{"id": "noc_1", "name": "Let iznad krošnji", "scene": "res://scenes/levels/noc_1.tscn",
	 "island": "noc", "pos": Vector2(5300, 2060), "kind": "platform",
	 "friend": "oblak"},
	{"id": "noc_2", "name": "Upali sazvežđe", "scene": "res://scenes/levels/noc_2.tscn",
	 "island": "noc", "pos": Vector2(5640, 2230), "kind": "puzzle",
	 "friend": "danica"},
]

## Koji su nivoi zavrseni - kljuc je `id` iz LEVELS.
var completed: Dictionary = {}

## Najbolji rezultat po nivou: { id: {"stars": int, "time": float} }
var best: Dictionary = {}

## Koji nivo se trenutno igra (indeks u LEVELS).
var current_level: int = 0

## Ime prijatelja spasenog u zadnjem nivou (za winning screen).
var rescued_friend := "prijatelja"

## Da li se vracamo iz nivoa na mapu. Mapa tada oznaci TAJ nivo,
## a ne prvi neodigrani.
var returning_from_level := false
var new_unlock := -1


func level_count() -> int:
	return LEVELS.size()


## Da li je CELA igra predjena - svi nivoi koji postoje.
##
## Broji samo nivoe sa scenom: ako se kasnije doda nov, igra prestaje da
## bude "zavrsena" dok se i on ne predje, sto je tacno.
func all_completed() -> bool:
	for i in LEVELS.size():
		if not level_exists(i):
			continue
		if not level_completed(i):
			return false
	return true


## Svi prijatelji koje je Eva spasila, po redu nivoa.
func rescued_friends() -> Array[String]:
	var out: Array[String] = []
	for i in LEVELS.size():
		if level_exists(i) and level_completed(i):
			out.append(String(LEVELS[i]["friend"]))
	return out


func island_count() -> int:
	return ISLANDS.size()


func island_data(index: int) -> Dictionary:
	if index < 0 or index >= ISLANDS.size():
		return {}
	return ISLANDS[index]


## Ostrvo na kome je dati nivo.
func island_of(level_index: int) -> Dictionary:
	var d := level_data(level_index)
	if not d.has("island"):
		return {}
	for isl in ISLANDS:
		if isl["id"] == d["island"]:
			return isl
	return {}


## Da li su dva nivoa na istom ostrvu? Ako jesu, put je KOPNENI.
func same_island(a: int, b: int) -> bool:
	var da := level_data(a)
	var db := level_data(b)
	return da.has("island") and db.has("island") and da["island"] == db["island"]


func level_data(index: int) -> Dictionary:
	if index < 0 or index >= LEVELS.size():
		return {}
	var data := LEVELS[index]
	if storybook and Style.MAPS.has(data.id):
		return data.merged(Style.MAPS[data.id], true)
	return data


## Nivo postoji ako ima scenu. Ostali su "uskoro".
func level_exists(index: int) -> bool:
	var d := level_data(index)
	return d.has("scene") and String(d["scene"]) != ""


## Nivo je otkljucan ako je prvi, ili ako je prethodni zavrsen.
func level_unlocked(index: int) -> bool:
	if index <= 0:
		return true
	var prev := level_data(index - 1)
	return prev.has("id") and completed.has(prev["id"])


func level_completed(index: int) -> bool:
	var d := level_data(index)
	return d.has("id") and completed.has(d["id"])


## Upisi rezultat i zapamti najbolji (najvise zvezdica, pa najkrace vreme).
##
## Cuva se i `max` - koliko zvezdica nivo UOPSTE ima. Bez toga meni ne moze
## da prikaze "12 / 29", jer se ukupan broj zna samo dok nivo tece
## (Game.total_stars se postavlja pri gradnji nivoa).
func mark_completed(index: int, stars: int, seconds: float) -> bool:
	var d := level_data(index)
	if not d.has("id"):
		return false
	var id: String = d["id"]
	var first_clear := not completed.has(id)
	if storybook and first_clear and level_exists(index + 1):
		new_unlock = index + 1
	completed[id] = true

	var prev: Dictionary = best.get(id, {})
	var better := prev.is_empty() \
		or stars > int(prev.get("stars", -1)) \
		or (stars == int(prev.get("stars", -1)) and seconds < float(prev.get("time", 1e9)))
	if better:
		best[id] = {"stars": stars, "time": seconds, "max": total_stars}
	elif total_stars > 0:
		# Rezultat nije bolji, ali maksimum ipak zapamti - stariji zapisi
		# ga nemaju, pa se dopunjava prvim sledecim prolazom.
		best[id]["max"] = maxi(int(prev.get("stars", 0)), total_stars)
	return first_clear and all_completed()


## Ukupno sakupljenih zvezdica preko svih nivoa - "high score" igre.
func total_score() -> int:
	var n := 0
	for id in best:
		n += int((best[id] as Dictionary).get("stars", 0))
	return n


## Ukupno moguce zvezdica u nivoima koji su ODIGRANI barem jednom.
## Nivoi koji nikad nisu igrani se ne racunaju - ne zna se njihov maksimum.
func total_possible() -> int:
	var n := 0
	for id in best:
		n += int((best[id] as Dictionary).get("max", 0))
	return n


## Koliko je nivoa predjeno.
func completed_count() -> int:
	return completed.size()


## Koliko nivoa uopste ima scenu (ostali su "uskoro").
func playable_count() -> int:
	var n := 0
	for i in LEVELS.size():
		if level_exists(i):
			n += 1
	return n


func best_for(index: int) -> Dictionary:
	var d := level_data(index)
	if not d.has("id"):
		return {}
	return best.get(d["id"], {})


# --- CUVANJE NAPRETKA ---
# Na webu ide u IndexedDB (Godot to radi sam za user://), pa napredak
# prezivi zatvaranje browsera.

const Style := preload("res://scripts/storybook/style.gd")
const OUTFIT_PATH := "user://outfit.cfg"
var outfit := "flower"
var home := {}
var greeted := false
var map_greeted := false
const BABIES := {"pile": "ptica", "iskrica": "zmajcic", "pahuljica": "pingvin"}
var storybook: bool:
	get:
		return outfit != "classic"


func residents() -> Array[String]:
	var pets: Array[String] = []
	for i in level_count():
		if level_completed(i):
			pets.append(LEVELS[i].friend)
	for baby in BABIES:
		if home.get("egg_" + baby, false) and not pets.has(baby):
			pets.append(baby)
	return pets


func companion() -> String:
	var pet := String(home.get("buddy", ""))
	return pet if pet in residents() else ""


func remember(key: String, value: Variant) -> void:
	home[key] = value
	save_progress()


func choose_outfit(key: String) -> void:
	if not Style.OUTFITS.has(key):
		return
	outfit = key
	var config := ConfigFile.new()
	config.set_value("style", "outfit", key)
	if config.save(OUTFIT_PATH) != OK:
		push_warning("Izgled nije sačuvan na uređaju.")


const SAVE_PATH := "user://progress.json"


var touch_device := false


func _ready() -> void:
	touch_device = DisplayServer.is_touchscreen_available()
	if touch_device:
		Engine.max_fps = 60
	var config := ConfigFile.new()
	if config.load(OUTFIT_PATH) == OK:
		var key: Variant = config.get_value("style", "outfit", "flower")
		if key is String and Style.OUTFITS.has(key):
			outfit = key
	load_progress()

	if OS.has_feature("web"):
		_check_url_reset()
		_expose_debug_api()


## Reset preko URL-a: dodaj ?reset=1 na adresu igre.
##   https://stuparic.github.io/adventures-of-amaizing-eva/?reset=1
## Napredak se obrise pri ucitavanju, pa mozes odmah da igras od pocetka.
func _check_url_reset() -> void:
	var q: Variant = JavaScriptBridge.eval("window.location.search || '';", true)
	if q == null:
		return
	var search := String(q)
	if search.find("reset=1") >= 0:
		reset_progress()
		# Skini parametar iz adrese da reload ne resetuje ponovo.
		JavaScriptBridge.eval("""
			history.replaceState(null, '', window.location.pathname);
		""", true)
		print("Game: napredak obrisan (?reset=1)")


## Debug API u konzoli. U browseru (F12 -> Console) napisi:
##   evaReset()     - obrisi ceo napredak
##   evaUnlockAll() - otkljucaj sve nivoe (za testiranje)
##   evaStatus()    - ispisi sta je predjeno
## Komanda se izvrsi pri sledecem frejmu (igra je cita iz window.evaDbg).
func _expose_debug_api() -> void:
	JavaScriptBridge.eval("""
		window.evaDbg = 0;
		window.evaReset     = function () { window.evaDbg = 1;
			console.log('Eva: napredak ce biti obrisan...'); };
		window.evaUnlockAll = function () { window.evaDbg = 2;
			console.log('Eva: otkljucavam sve nivoe...'); };
		window.evaStatus    = function () { window.evaDbg = 3; };
	""", true)


## Anketiraj debug komande iz konzole (samo web).
func _process(_delta: float) -> void:
	if not OS.has_feature("web"):
		return
	var raw: Variant = JavaScriptBridge.eval(
		"var d = window.evaDbg || 0; window.evaDbg = 0; d;", true)
	if raw == null:
		return
	match int(raw):
		1:
			reset_progress()
			print("Game: napredak OBRISAN")
			JavaScriptBridge.eval("console.log('Eva: napredak obrisan. Reload za pocetak.');", true)
		2:
			for lvl in LEVELS:
				completed[lvl["id"]] = true
			save_progress()
			print("Game: svi nivoi otkljucani")
			JavaScriptBridge.eval("console.log('Eva: svi nivoi otkljucani. Reload.');", true)
		3:
			var done := completed.keys()
			print("Game: predjeno %d nivoa: %s" % [done.size(), done])
			JavaScriptBridge.eval("console.log('Eva: predjeno %d nivoa: %s');" % [
				done.size(), ", ".join(done)], true)


func save_progress() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"completed": completed, "best": best, "home": home}))
	f.close()


func load_progress() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var raw := f.get_as_text()
	f.close()

	var data: Variant = JSON.parse_string(raw)
	if typeof(data) != TYPE_DICTIONARY:
		return
	var d: Dictionary = data
	if d.has("completed") and typeof(d["completed"]) == TYPE_DICTIONARY:
		completed = d["completed"]
	if d.has("best") and typeof(d["best"]) == TYPE_DICTIONARY:
		best = d["best"]
	if d.get("home") is Dictionary:
		home = d.home


## Za testiranje: obrisi napredak.
func reset_progress() -> void:
	new_unlock = -1
	returning_from_level = false
	completed.clear()
	best.clear()
	home.clear()
	save_progress()

# --- Stanje tokom igre ---
var hearts: int = MAX_HEARTS
var stars_collected: int = 0
var checkpoint_position: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false

# --- Merenje vremena ---
var _run_started_ms: int = 0
var _run_finished_ms: int = 0
var _timing := false

signal hearts_changed(value: int)
signal stars_changed(value: int)
signal level_won
signal player_died   # potroseni svi zivoti


func reset_run() -> void:
	hearts = MAX_HEARTS
	stars_collected = 0
	has_checkpoint = false
	checkpoint_position = Vector2.ZERO
	_run_started_ms = Time.get_ticks_msec()
	_run_finished_ms = 0
	_timing = true
	hearts_changed.emit(hearts)
	stars_changed.emit(stars_collected)


## Zaustavi sat - zove se kad spasi macu.
func stop_timer() -> void:
	if _timing:
		_run_finished_ms = Time.get_ticks_msec()
		_timing = false


## Proteklo vreme u sekundama. Posle zavrsetka vraca fiksno vreme.
func elapsed_seconds() -> float:
	var end_ms := _run_finished_ms if not _timing else Time.get_ticks_msec()
	return float(end_ms - _run_started_ms) / 1000.0


## Vreme kao "2:35" - format koji dete moze da procita.
func elapsed_string() -> String:
	var total := int(elapsed_seconds())
	return "%d:%02d" % [total / 60, total % 60]


func set_checkpoint(pos: Vector2) -> void:
	checkpoint_position = pos
	has_checkpoint = true


func add_star() -> void:
	stars_collected += 1
	stars_changed.emit(stars_collected)


func take_damage() -> void:
	if storybook and hearts <= 1:
		return
	hearts -= 1
	hearts_changed.emit(hearts)
	if hearts <= 0:
		player_died.emit()


## Nagrada umesto kazne: skupljanje zvezdica vraca srce.
func maybe_reward_heart() -> void:
	if stars_collected > 0 and stars_collected % 10 == 0 and hearts < MAX_HEARTS:
		hearts += 1
		hearts_changed.emit(hearts)
