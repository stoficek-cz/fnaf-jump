extends Node

const SAVE_PATH := "user://fnaf_jump_save.cfg"
const DEFAULT_SKIN := "buff_helpy"
const DEFAULT_SKIN_TEXTURE := "res://Assets/special/buff_helpy.png"

const SKINS := {
	"buff_helpy": {"name": "Buff Helpy", "price": 0, "texture": "res://Assets/special/buff_helpy.png"},
	"dee_dee": {"name": "Dee Dee", "price": 25, "texture": "res://Assets/special/dee_dee.png"},
	"shadow_bb": {"name": "Shadow BB", "price": 40, "texture": "res://Assets/special/shadow_bb.png"},
	"purpleguy": {"name": "Purpleguy", "price": 60, "texture": "res://Assets/special/purpleguy.png"},
	"vanny": {"name": "Vanny", "price": 80, "texture": "res://Assets/special/vanny.png"},
	"capitan_foxy": {"name": "Capitan Foxy", "price": 100, "texture": "res://Assets/special/capitan_foxy.png"},
	"glitchtrap": {"name": "Glitchtrap", "price": 130, "texture": "res://Assets/special/glitchtrap.png"},
	"grimm_foxy": {"name": "Grimm Foxy", "price": 160, "texture": "res://Assets/special/grimm_foxy.png"},
	"old_man_consequences": {"name": "Old Man Consequences", "price": 200, "texture": "res://Assets/special/old_man_consequences.png"},
	"dreadbear": {"name": "Dreadbear", "price": 250, "texture": "res://Assets/special/dreadbear.png"}
}

var total_tokens: int = 0
var unlocked_skins: Array[String] = [DEFAULT_SKIN]
var selected_skin: String = DEFAULT_SKIN

func _ready():
	load_data()

func load_data():
	total_tokens = 0
	unlocked_skins = [DEFAULT_SKIN]
	selected_skin = DEFAULT_SKIN

	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return

	var saved_tokens: Variant = config.get_value("player", "tokens", 0)
	if typeof(saved_tokens) == TYPE_INT or typeof(saved_tokens) == TYPE_FLOAT:
		total_tokens = maxi(0, int(saved_tokens))

	var saved_selected: Variant = config.get_value("shop", "selected_skin", DEFAULT_SKIN)
	if typeof(saved_selected) == TYPE_STRING and SKINS.has(str(saved_selected)):
		selected_skin = str(saved_selected)
	else:
		selected_skin = DEFAULT_SKIN

	var saved_skins: Variant = config.get_value("shop", "unlocked_skins", [DEFAULT_SKIN])
	if saved_skins is Array:
		unlocked_skins.clear()
		for s in saved_skins:
			var skin_id: String = str(s)
			if SKINS.has(skin_id) and not unlocked_skins.has(skin_id):
				unlocked_skins.push_back(skin_id)
	if not unlocked_skins.has(DEFAULT_SKIN):
		unlocked_skins.push_back(DEFAULT_SKIN)
	if not unlocked_skins.has(selected_skin) or not SKINS.has(selected_skin):
		selected_skin = DEFAULT_SKIN

func save_data():
	var config := ConfigFile.new()
	config.set_value("player", "tokens", total_tokens)
	config.set_value("shop", "unlocked_skins", unlocked_skins)
	config.set_value("shop", "selected_skin", selected_skin)
	var err: Error = config.save(SAVE_PATH)
	if err != OK:
		push_warning("GameData: could not save data (error %d)" % err)

func add_token(amount: int = 1):
	total_tokens = maxi(0, total_tokens + amount)
	save_data()

func buy_or_select_skin(skin_id: String) -> bool:
	if not SKINS.has(skin_id):
		return false
	if unlocked_skins.has(skin_id):
		selected_skin = skin_id
		save_data()
		return true
	else:
		var price: int = int(SKINS[skin_id]["price"])
		if total_tokens >= price:
			total_tokens -= price
			if not unlocked_skins.has(skin_id):
				unlocked_skins.push_back(skin_id)
			selected_skin = skin_id
			save_data()
			return true
		else:
			return false
