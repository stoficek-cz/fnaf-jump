extends Node

const SAVE_PATH := "user://fnaf_jump_save.cfg"
const DEFAULT_SKIN := "night_guard"
const DEFAULT_SKIN_TEXTURE := "res://Assets/fnaf1assets/fnaf1_animatronics/night_guard.png"
const EXCLUDED_TEXTURE_TOKENS := ["faztoken", "freddyove", "purpleguy"]

const ERAS := [
	{"id": "fnaf1", "title": "FNaF 1", "default_open": true},
	{"id": "fnaf2", "title": "FNaF 2", "default_open": false},
	{"id": "fnaf3", "title": "FNaF 3", "default_open": false},
	{"id": "fnaf4", "title": "FNaF 4", "default_open": false},
	{"id": "fnaf5", "title": "FNaF 5", "default_open": false},
	{"id": "fnaf6", "title": "FNaF 6", "default_open": false},
	{"id": "special", "title": "Special", "default_open": false}
]

const SKINS := {
	# FNaF 1 (Night Guard is free, 25-120)
	"night_guard": {"name": "Night Guard", "price": 0, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/night_guard.png"},
	"freddy": {"name": "Freddy Fazbear", "price": 25, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/freddy.png"},
	"bonnie": {"name": "Bonnie", "price": 30, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/bonnie.png"},
	"chica": {"name": "Chica", "price": 35, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/chica.png"},
	"foxy": {"name": "Foxy", "price": 40, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/foxy.png"},
	"cupcake": {"name": "Cupcake", "price": 45, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/cupcake.png"},
	"endo": {"name": "Endo-01", "price": 50, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/endo.png"},
	"freddy_plush": {"name": "Freddy Plush", "price": 55, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/freddy_plush.png"},
	"bonnie_plush": {"name": "Bonnie Plush", "price": 60, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/bonnie_plush.png"},
	"chica_plush": {"name": "Chica Plush", "price": 65, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/chica_plush.png"},
	"foxy_plush": {"name": "Foxy Plush", "price": 70, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/foxy_plush.png"},
	"golden_freddy": {"name": "Golden Freddy", "price": 85, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/golden_freddy.png"},
	"golden_freddy_plush": {"name": "Golden Freddy Plush", "price": 100, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/golden_freddy_plush.png"},
	"purple_guy": {"name": "Purple Guy", "price": 120, "era": "fnaf1", "texture": "res://Assets/fnaf1assets/fnaf1_animatronics/purple_guy.png"},

	# FNaF 2 (90-220)
	"toy_freddy": {"name": "Toy Freddy", "price": 90, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/toy_freddy.png"},
	"toy_bonnie": {"name": "Toy Bonnie", "price": 95, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/toy_bonnie.png"},
	"toy_chica": {"name": "Toy Chica", "price": 100, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/toy_chica.png"},
	"toy_chica_2": {"name": "Toy Chica (Alt)", "price": 105, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/toy_chica_2.png"},
	"balloon_boy": {"name": "Balloon Boy", "price": 110, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/balloon_boy.png"},
	"cupcake_2": {"name": "Toy Cupcake", "price": 115, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/cupcake_2.png"},
	"jj": {"name": "JJ", "price": 120, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/jj.png"},
	"edno_2": {"name": "Endo-02", "price": 125, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/edno_2.png"},
	"mangle": {"name": "Mangle", "price": 130, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/mangle.png"},
	"puppet": {"name": "The Puppet", "price": 140, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/puppet.png"},
	"shadow_freddy": {"name": "Shadow Freddy", "price": 150, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/shadow_freddy.png"},
	"shadow_bonnie": {"name": "Shadow Bonnie", "price": 160, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/shadow_bonnie.png"},
	"golden_freddy_2": {"name": "Golden Freddy (FNaF 2)", "price": 170, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/golden_freddy_2.png"},
	"withered_freddy": {"name": "Withered Freddy", "price": 185, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/withered_freddy.png"},
	"withered_bonnie": {"name": "Withered Bonnie", "price": 195, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/withered_bonnie.png"},
	"withered_chica": {"name": "Withered Chica", "price": 205, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/withered_chica.png"},
	"withered_foxy": {"name": "Withered Foxy", "price": 220, "era": "fnaf2", "texture": "res://Assets/fnaf2assets/fnaf2_animatronics/withered_foxy.png"},

	# FNaF 3 (140-300)
	"springtrap": {"name": "Springtrap", "price": 140, "era": "fnaf3", "texture": "res://Assets/fnaf3assets/fnaf3_animatronics/springtrap.png"},
	"phantom_freddy": {"name": "Phantom Freddy", "price": 150, "era": "fnaf3", "texture": "res://Assets/fnaf3assets/fnaf3_animatronics/phantom_freddy.png"},
	"phantom_bb": {"name": "Phantom BB", "price": 160, "era": "fnaf3", "texture": "res://Assets/fnaf3assets/fnaf3_animatronics/phantom_bb.png"},
	"phantom_chica": {"name": "Phantom Chica", "price": 170, "era": "fnaf3", "texture": "res://Assets/fnaf3assets/fnaf3_animatronics/phantom_chica.png"},
	"phantom_foxy": {"name": "Phantom Foxy", "price": 180, "era": "fnaf3", "texture": "res://Assets/fnaf3assets/fnaf3_animatronics/phantom_foxy.png"},
	"phantom_puppet": {"name": "Phantom Puppet", "price": 190, "era": "fnaf3", "texture": "res://Assets/fnaf3assets/fnaf3_animatronics/phantom_puppet.png"},
	"phantom_mangle": {"name": "Phantom Mangle", "price": 210, "era": "fnaf3", "texture": "res://Assets/fnaf3assets/fnaf3_animatronics/phantom_mangle.png"},
	"phantom_cupcake": {"name": "Phantom Cupcake", "price": 230, "era": "fnaf3", "texture": "res://Assets/fnaf3assets/fnaf3_animatronics/phantom_cupcake.png"},
	"gold_cupcake": {"name": "Gold Cupcake", "price": 250, "era": "fnaf3", "texture": "res://Assets/fnaf3assets/fnaf3_animatronics/gold_cupcake.png"},
	"crying_spirit": {"name": "Crying Spirit", "price": 275, "era": "fnaf3", "texture": "res://Assets/fnaf3assets/fnaf3_animatronics/crying_spirit.png"},
	"purple_guy_minigame": {"name": "Purple Guy (Minigame)", "price": 300, "era": "fnaf3", "texture": "res://Assets/fnaf3assets/fnaf3_animatronics/purple_guy_minigame.png"},

	# FNaF 4 (180-360)
	"boy_bonnie": {"name": "Boy Bonnie", "price": 180, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/boy_bonnie.png"},
	"boy_chica": {"name": "Boy Chica", "price": 185, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/boy_chica.png"},
	"boy_foxy": {"name": "Boy Foxy", "price": 190, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/boy_foxy.png"},
	"boy_freddy": {"name": "Boy Freddy", "price": 195, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/boy_freddy.png"},
	"crying_child": {"name": "Crying Child", "price": 200, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/crying_child.png"},
	"fredbear": {"name": "Fredbear", "price": 205, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/fredbear.png"},
	"fredbear_plush": {"name": "Fredbear Plush", "price": 210, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/fredbear_plush.png"},
	"freddle": {"name": "Freddle", "price": 215, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/freddle.png"},
	"nightmare": {"name": "Nightmare", "price": 220, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/nightmare.png"},
	"nightmare_bonnie": {"name": "Nightmare Bonnie", "price": 225, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/nightmare_bonnie.png"},
	"nightmare_chica": {"name": "Nightmare Chica", "price": 230, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/nightmare_chica.png"},
	"nightmare_cupcake": {"name": "Nightmare Cupcake", "price": 235, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/nightmare_cupcake.png"},
	"nightmare_foxy": {"name": "Nightmare Foxy", "price": 240, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/nightmare_foxy.png"},
	"nightmare_fredbear": {"name": "Nightmare Fredbear", "price": 245, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/nightmare_fredbear.png"},
	"nightmare_freddy": {"name": "Nightmare Freddy", "price": 250, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/nightmare_freddy.png"},
	"plushtrap": {"name": "Plushtrap", "price": 260, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/plushtrap.png"},
	"spring_bonnie": {"name": "Spring Bonnie", "price": 270, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/spring_bonnie.png"},
	"jack_o_bonnie": {"name": "Jack-O-Bonnie", "price": 285, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/fnaf4_halloween/jack_o_bonnie.png"},
	"jack_o_chica": {"name": "Jack-O-Chica", "price": 300, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/fnaf4_halloween/jack_o_chica.png"},
	"jack_o_chica_cupcake": {"name": "Jack-O-Chica Cupcake", "price": 315, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/fnaf4_halloween/jack_o_chica_cupcake.png"},
	"nightmare_bb": {"name": "Nightmare BB", "price": 330, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/fnaf4_halloween/nightmare_bb.png"},
	"nightmare_mangle": {"name": "Nightmare Mangle", "price": 345, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/fnaf4_halloween/nightmare_mangle.png"},
	"nightmarionne": {"name": "Nightmarionne", "price": 360, "era": "fnaf4", "texture": "res://Assets/fnaf4assets/fnaf4_animatronics/fnaf4_halloween/nightmarionne.png"},

	# FNaF 5 (220-420)
	"ballora": {"name": "Ballora", "price": 220, "era": "fnaf5", "texture": "res://Assets/fnaf5assets/fnaf5_animatronics/ballora.png"},
	"bidibab": {"name": "Bidybab", "price": 240, "era": "fnaf5", "texture": "res://Assets/fnaf5assets/fnaf5_animatronics/bidibab.png"},
	"bonnet": {"name": "Bonnet", "price": 260, "era": "fnaf5", "texture": "res://Assets/fnaf5assets/fnaf5_animatronics/bonnet.png"},
	"circus_baby": {"name": "Circus Baby", "price": 280, "era": "fnaf5", "texture": "res://Assets/fnaf5assets/fnaf5_animatronics/circus_baby.png"},
	"ennard": {"name": "Ennard", "price": 300, "era": "fnaf5", "texture": "res://Assets/fnaf5assets/fnaf5_animatronics/ennard.png"},
	"funtime_freddy": {"name": "Funtime Freddy", "price": 320, "era": "fnaf5", "texture": "res://Assets/fnaf5assets/fnaf5_animatronics/funtime_freddy.png"},
	"funtime_foxy": {"name": "Funtime Foxy", "price": 340, "era": "fnaf5", "texture": "res://Assets/fnaf5assets/fnaf5_animatronics/funtime_foxy.png"},
	"lolbit": {"name": "Lolbit", "price": 360, "era": "fnaf5", "texture": "res://Assets/fnaf5assets/fnaf5_animatronics/lolbit.png"},
	"minireena": {"name": "Minireena", "price": 390, "era": "fnaf5", "texture": "res://Assets/fnaf5assets/fnaf5_animatronics/minireena.png"},
	"yenndo": {"name": "Yenndo", "price": 420, "era": "fnaf5", "texture": "res://Assets/fnaf5assets/fnaf5_animatronics/yenndo.png"},

	# FNaF 6 (260-500)
	"helpy": {"name": "Helpy", "price": 260, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/helpy.png"},
	"happy_frog": {"name": "Happy Frog", "price": 270, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/happy_frog.png"},
	"bucket_bob": {"name": "Bucket Bob", "price": 280, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/bucket_bob.png"},
	"el_chip": {"name": "El Chip", "price": 290, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/el_chip.png"},
	"mr_hippo": {"name": "Mr. Hippo", "price": 300, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/mr_hippo.png"},
	"mr_hugs": {"name": "Mr. Hugs", "price": 310, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/mr_hugs.png"},
	"mr_can_do": {"name": "Mr. Can-Do", "price": 320, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/mr_can-do.png"},
	"music_man": {"name": "Music Man", "price": 330, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/music_man.png"},
	"nedd_bear": {"name": "Nedd Bear", "price": 340, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/nedd_bear.png"},
	"orville_elepthant": {"name": "Orville Elephant", "price": 350, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/orville_elepthant.png"},
	"pan_stan": {"name": "Pan Stan", "price": 360, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/pan_stan.png"},
	"pigpatch": {"name": "Pigpatch", "price": 375, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/pigpatch.png"},
	"funtime_chica": {"name": "Funtime Chica", "price": 390, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/funtime_chica.png"},
	"funtime_cupcake": {"name": "Funtime Cupcake", "price": 405, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/funtime_cupcake.png"},
	"molten_freddy": {"name": "Molten Freddy", "price": 420, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/molten_freddy.png"},
	"lefty": {"name": "Lefty", "price": 435, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/lefty.png"},
	"scrap_baby": {"name": "Scrap Baby", "price": 450, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/scrap_baby.png"},
	"scraptrap": {"name": "Scraptrap", "price": 460, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/scraptrap.png"},
	"rockstar_freddy": {"name": "Rockstar Freddy", "price": 470, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/rockstar_freddy.png"},
	"rockstar_bonnie": {"name": "Rockstar Bonnie", "price": 480, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/rockstar_bonnie.png"},
	"rockstar_chica": {"name": "Rockstar Chica", "price": 490, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/rockstar_chica.png"},
	"rockstar_foxy": {"name": "Rockstar Foxy", "price": 500, "era": "fnaf6", "texture": "res://Assets/fnaf6assets/fnaf6_animatronics/rockstar_foxy.png"},

	# Special (350-750)
	"dee_dee": {"name": "Dee Dee", "price": 350, "era": "special", "texture": "res://Assets/special/dee_dee.png"},
	"shadow_bb": {"name": "Shadow BB", "price": 390, "era": "special", "texture": "res://Assets/special/shadow_bb.png"},
	"buff_helpy": {"name": "Buff Helpy", "price": 430, "era": "special", "texture": "res://Assets/special/buff_helpy.png"},
	"dreadbear": {"name": "Dreadbear", "price": 510, "era": "special", "texture": "res://Assets/special/dreadbear.png"},
	"vanny": {"name": "Vanny", "price": 550, "era": "special", "texture": "res://Assets/special/vanny.png"},
	"capitan_foxy": {"name": "Capitan Foxy", "price": 590, "era": "special", "texture": "res://Assets/special/capitan_foxy.png"},
	"glitchtrap": {"name": "Glitchtrap", "price": 630, "era": "special", "texture": "res://Assets/special/glitchtrap.png"},
	"grimm_foxy": {"name": "Grimm Foxy", "price": 690, "era": "special", "texture": "res://Assets/special/grimm_foxy.png"},
	"old_man_consequences": {"name": "Old Man Consequences", "price": 750, "era": "special", "texture": "res://Assets/special/old_man_consequences.png"}
}

var total_tokens: int = 0
var unlocked_skins: Array[String] = [DEFAULT_SKIN]
var selected_skin: String = DEFAULT_SKIN

static func is_valid_texture_path(path: String) -> bool:
	if path.is_empty():
		return false
	var lower_path: String = path.to_lower()
	for raw_token in EXCLUDED_TEXTURE_TOKENS:
		var token: String = str(raw_token)
		if lower_path.contains(token):
			return false
	if OS.has_feature("editor"):
		return FileAccess.file_exists(path)
	return ResourceLoader.exists(path)

static func get_valid_skins() -> Dictionary:
	var valid_skins := {}
	for raw_id in SKINS.keys():
		var skin_id: String = str(raw_id)
		var info: Variant = SKINS[skin_id]
		if info is Dictionary and is_valid_texture_path(str(info.get("texture", ""))):
			valid_skins[skin_id] = info
	return valid_skins

func _ready():
	load_data()

func load_data():
	total_tokens = 0
	unlocked_skins = [DEFAULT_SKIN]
	selected_skin = DEFAULT_SKIN

	var valid_skins := get_valid_skins()

	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return

	var saved_tokens: Variant = config.get_value("player", "tokens", 0)
	if typeof(saved_tokens) == TYPE_INT or typeof(saved_tokens) == TYPE_FLOAT:
		total_tokens = maxi(0, int(saved_tokens))

	var saved_selected: Variant = config.get_value("shop", "selected_skin", DEFAULT_SKIN)
	if typeof(saved_selected) == TYPE_STRING and valid_skins.has(str(saved_selected)):
		selected_skin = str(saved_selected)
	else:
		selected_skin = DEFAULT_SKIN

	var saved_skins: Variant = config.get_value("shop", "unlocked_skins", [DEFAULT_SKIN])
	if saved_skins is Array:
		unlocked_skins.clear()
		for s in saved_skins:
			var skin_id: String = str(s)
			if valid_skins.has(skin_id) and not unlocked_skins.has(skin_id):
				unlocked_skins.push_back(skin_id)
	if not unlocked_skins.has(DEFAULT_SKIN):
		unlocked_skins.push_back(DEFAULT_SKIN)
	if not unlocked_skins.has(selected_skin) or not valid_skins.has(selected_skin):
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
	var valid_skins := get_valid_skins()
	if not valid_skins.has(skin_id):
		return false
	if unlocked_skins.has(skin_id):
		selected_skin = skin_id
		save_data()
		return true
	else:
		var price: int = int(valid_skins[skin_id]["price"])
		if total_tokens >= price:
			total_tokens -= price
			if not unlocked_skins.has(skin_id):
				unlocked_skins.push_back(skin_id)
			selected_skin = skin_id
			save_data()
			return true
		else:
			return false
