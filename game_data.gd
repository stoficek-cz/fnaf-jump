extends Node

const SAVE_PATH := "user://fnaf_jump_save.cfg"

const SKINS := {
	"freddy": {"name": "Freddy", "price": 0, "color": Color(0.55, 0.32, 0.16)},
	"bonnie": {"name": "Bonnie", "price": 15, "color": Color(0.45, 0.30, 0.75)},
	"chica": {"name": "Chica", "price": 30, "color": Color(0.95, 0.82, 0.15)},
	"foxy": {"name": "Foxy", "price": 50, "color": Color(0.80, 0.20, 0.18)}
}

var total_tokens: int = 0
var unlocked_skins: Array[String] = ["freddy"]
var selected_skin: String = "freddy"

func _ready():
	load_data()

func load_data():
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		total_tokens = config.get_value("player", "tokens", 0)
		selected_skin = config.get_value("shop", "selected_skin", "freddy")
		var saved = config.get_value("shop", "unlocked_skins", ["freddy"])
		unlocked_skins.clear()
		for s in saved:
			unlocked_skins.append(str(s))
		if "freddy" not in unlocked_skins:
			unlocked_skins.append("freddy")

func save_data():
	var config := ConfigFile.new()
	config.set_value("player", "tokens", total_tokens)
	config.set_value("shop", "unlocked_skins", unlocked_skins)
	config.set_value("shop", "selected_skin", selected_skin)
	config.save(SAVE_PATH)

func add_token(amount: int = 1):
	total_tokens += amount
	save_data()

func buy_or_select_skin(skin_id: String) -> bool:
	if skin_id in unlocked_skins:
		selected_skin = skin_id
		save_data()
		return true
	else:
		var price: int = SKINS[skin_id]["price"]
		if total_tokens >= price:
			total_tokens -= price
			unlocked_skins.append(skin_id)
			selected_skin = skin_id
			save_data()
			return true
		else:
			return false
