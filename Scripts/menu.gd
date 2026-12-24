extends Control

const DEFAULT_SKIN := "night_guard"
const DEFAULT_SKIN_TEXTURE := "res://Assets/fnaf1assets/fnaf1_animatronics/night_guard.png"
const EXCLUDED_TEXTURE_TOKENS := ["faztoken", "freddyove", "purpleguy"]
const FALLBACK_ERAS := [
	{"id": "fnaf1", "title": "FNaF 1", "default_open": true},
	{"id": "fnaf2", "title": "FNaF 2", "default_open": false},
	{"id": "fnaf3", "title": "FNaF 3", "default_open": false},
	{"id": "fnaf4", "title": "FNaF 4", "default_open": false},
	{"id": "fnaf5", "title": "FNaF 5", "default_open": false},
	{"id": "fnaf6", "title": "FNaF 6", "default_open": false},
	{"id": "special", "title": "Special", "default_open": false}
]

@onready var tokens_label: Label = get_node_or_null("TokensLabel") as Label
@onready var shop_scroll: ScrollContainer = get_node_or_null("ShopScroll") as ScrollContainer
@onready var shop_panel: PanelContainer = get_node_or_null("ShopScroll/ShopPanel") as PanelContainer
@onready var shop_tokens_label: Label = get_node_or_null("ShopScroll/ShopPanel/MarginContainer/VBoxContainer/ShopTokensLabel") as Label
@onready var close_shop_button: Button = get_node_or_null("ShopScroll/ShopPanel/MarginContainer/VBoxContainer/CloseShopButton") as Button
@onready var shop_sections_container: VBoxContainer = get_node_or_null("ShopScroll/ShopPanel/MarginContainer/VBoxContainer/ShopSections") as VBoxContainer
@onready var shop_button: Button = get_node_or_null("ShopButton") as Button
@onready var play_button: Button = get_node_or_null("PlayButton") as Button
@onready var character_preview: TextureRect = get_node_or_null("CharacterPreview") as TextureRect

var skin_rows: Dictionary = {}

func _ready() -> void:
	if shop_panel != null:
		shop_panel.visible = false
	if shop_scroll != null:
		shop_scroll.visible = false

	_build_shop_sections()

	if play_button != null:
		play_button.pressed.connect(func() -> void:
			var tree := get_tree()
			if tree != null:
				tree.change_scene_to_file("res://Scenes/main.tscn")
		)

	if shop_button != null and shop_panel != null:
		shop_button.pressed.connect(func() -> void:
			shop_panel.visible = true
			if shop_scroll != null:
				shop_scroll.visible = true
			refresh_shop()
		)

	if close_shop_button != null and shop_panel != null:
		close_shop_button.pressed.connect(func() -> void:
			shop_panel.visible = false
			if shop_scroll != null:
				shop_scroll.visible = false
			refresh_shop()
		)

	_update_character_preview()
	refresh_shop()

func _get_game_data() -> Node:
	return get_node_or_null("/root/GameData")

func _is_valid_texture(path: String) -> bool:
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

func _get_skins_dict(game_data: Node) -> Dictionary:
	if game_data == null:
		return {}
	if game_data.has_method("get_valid_skins"):
		return game_data.get_valid_skins()
	if game_data.get("SKINS") is Dictionary:
		var raw_skins: Dictionary = game_data.get("SKINS")
		var filtered := {}
		for raw_id in raw_skins.keys():
			var skin_id: String = str(raw_id)
			var info: Variant = raw_skins[skin_id]
			if info is Dictionary and _is_valid_texture(str(info.get("texture", ""))):
				filtered[skin_id] = info
		return filtered
	return {}

func _get_eras(game_data: Node) -> Array:
	if game_data != null and game_data.get("ERAS") is Array:
		return game_data.get("ERAS")
	return FALLBACK_ERAS

func _get_selected_skin(game_data: Node, skins: Dictionary) -> String:
	var selected_skin: String = str(game_data.get("selected_skin")) if game_data != null else DEFAULT_SKIN
	if not skins.has(selected_skin):
		return DEFAULT_SKIN
	return selected_skin

func _load_skin_texture(skin_id: String) -> Texture2D:
	var skins: Dictionary = _get_skins_dict(_get_game_data())
	var path: String = ""
	if skins.has(skin_id) and skins[skin_id] is Dictionary:
		path = str(skins[skin_id].get("texture", ""))
	if not _is_valid_texture(path):
		path = DEFAULT_SKIN_TEXTURE
	var tex: Texture2D = load(path) as Texture2D
	if tex == null:
		tex = load(DEFAULT_SKIN_TEXTURE) as Texture2D
	return tex

func _build_shop_sections() -> void:
	skin_rows.clear()
	if shop_sections_container == null or not is_instance_valid(shop_sections_container):
		return

	var game_data: Node = _get_game_data()
	var skins: Dictionary = _get_skins_dict(game_data)
	var eras: Array = _get_eras(game_data)

	for raw_era in eras:
		if not (raw_era is Dictionary):
			continue
		var era_id: String = str(raw_era.get("id", ""))
		var era_title: String = str(raw_era.get("title", era_id))
		var default_open: bool = bool(raw_era.get("default_open", false))

		var era_skins: Array[String] = []
		for raw_skin_id in skins.keys():
			var candidate_id: String = str(raw_skin_id)
			var info: Variant = skins[candidate_id]
			if info is Dictionary and str(info.get("era", "")) == era_id:
				era_skins.push_back(candidate_id)

		var section := VBoxContainer.new()
		section.name = "Section_" + era_id
		section.add_theme_constant_override("separation", 4)

		var header := Button.new()
		header.name = "HeaderButton"
		header.custom_minimum_size = Vector2(0, 34)
		section.add_child(header)

		var body := VBoxContainer.new()
		body.name = "Rows"
		body.visible = default_open
		section.add_child(body)

		_update_section_header(header, era_title, era_skins.size(), body.visible)
		header.pressed.connect(_on_section_header_pressed.bind(header, era_title, era_skins.size(), body))

		for skin_id in era_skins:
			_add_skin_row(body, skin_id, skins[skin_id])

		shop_sections_container.add_child(section)

func _update_section_header(header: Button, title: String, count: int, is_open: bool) -> void:
	if header == null or not is_instance_valid(header):
		return
	var arrow: String = "▼" if is_open else "▶"
	header.text = arrow + " " + title + " (" + str(count) + ")"

func _on_section_header_pressed(header: Button, title: String, count: int, body: VBoxContainer) -> void:
	if body == null or not is_instance_valid(body):
		return
	body.visible = not body.visible
	_update_section_header(header, title, count, body.visible)

func _add_skin_row(body: VBoxContainer, skin_id: String, skin_info: Variant) -> void:
	var info: Dictionary = skin_info if skin_info is Dictionary else {}

	var row := HBoxContainer.new()
	row.name = "Row_" + skin_id

	var thumb := TextureRect.new()
	thumb.name = "Preview"
	thumb.custom_minimum_size = Vector2(44, 44)
	thumb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	thumb.texture = _load_skin_texture(skin_id)
	row.add_child(thumb)

	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.custom_minimum_size = Vector2(120, 0)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.text = str(info.get("name", skin_id))
	row.add_child(name_label)

	var btn := Button.new()
	btn.name = "SkinButton"
	btn.custom_minimum_size = Vector2(110, 0)
	btn.pressed.connect(_on_skin_button_pressed.bind(skin_id))
	row.add_child(btn)

	body.add_child(row)
	skin_rows[skin_id] = {"button": btn, "preview": thumb, "name_label": name_label}

func _on_skin_button_pressed(skin_id: String) -> void:
	var game_data: Node = _get_game_data()
	if game_data == null or not game_data.has_method("buy_or_select_skin"):
		return
	game_data.buy_or_select_skin(skin_id)
	refresh_shop()
	_update_character_preview()

func refresh_shop() -> void:
	var game_data: Node = _get_game_data()
	var tokens_text: String = "Faz-Tokens: " + str(game_data.get("total_tokens")) if game_data != null else "Faz-Tokens: 0"
	if tokens_label != null and is_instance_valid(tokens_label):
		tokens_label.text = tokens_text
	if shop_tokens_label != null and is_instance_valid(shop_tokens_label):
		shop_tokens_label.text = tokens_text

	var skins: Dictionary = _get_skins_dict(game_data)
	var selected_skin: String = _get_selected_skin(game_data, skins)
	var unlocked_skins: Array = game_data.get("unlocked_skins") if game_data != null and game_data.get("unlocked_skins") is Array else [DEFAULT_SKIN]
	var total_tokens: int = int(game_data.get("total_tokens")) if game_data != null else 0

	for raw_id in skin_rows.keys():
		var skin_id: String = str(raw_id)
		var row: Variant = skin_rows[skin_id]
		if not (row is Dictionary):
			continue
		var btn: Button = row.get("button") as Button
		if btn == null or not is_instance_valid(btn):
			continue
		var skin_info: Variant = skins.get(skin_id)
		var price: int = int(skin_info.get("price", 0)) if skin_info is Dictionary else 0
		if skin_id == selected_skin:
			btn.text = "Vybráno"
			btn.disabled = true
		elif unlocked_skins.has(skin_id):
			btn.text = "Vybrat"
			btn.disabled = false
		else:
			btn.text = "Koupit (" + str(price) + ")"
			btn.disabled = total_tokens < price

		var thumb: TextureRect = row.get("preview") as TextureRect
		if thumb != null and is_instance_valid(thumb):
			thumb.texture = _load_skin_texture(skin_id)

	_update_character_preview()

func _update_character_preview() -> void:
	if character_preview == null or not is_instance_valid(character_preview):
		return
	var game_data: Node = _get_game_data()
	var skins: Dictionary = _get_skins_dict(game_data)
	var skin_id: String = _get_selected_skin(game_data, skins)
	character_preview.texture = _load_skin_texture(skin_id)
	character_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
