extends Control

const DEFAULT_SKIN := "buff_helpy"
const DEFAULT_SKIN_TEXTURE := "res://Assets/special/buff_helpy.png"

@onready var tokens_label: Label = get_node_or_null("TokensLabel") as Label
@onready var shop_panel: PanelContainer = get_node_or_null("ShopPanel") as PanelContainer
@onready var shop_tokens_label: Label = get_node_or_null("ShopPanel/MarginContainer/VBoxContainer/ShopTokensLabel") as Label
@onready var close_shop_button: Button = get_node_or_null("ShopPanel/MarginContainer/VBoxContainer/CloseShopButton") as Button
@onready var shop_rows_container: VBoxContainer = get_node_or_null("ShopPanel/MarginContainer/VBoxContainer/ShopScroll/ShopRows") as VBoxContainer
@onready var shop_button: Button = get_node_or_null("ShopButton") as Button
@onready var play_button: Button = get_node_or_null("PlayButton") as Button
@onready var character_preview: TextureRect = get_node_or_null("CharacterPreview") as TextureRect

var skin_rows: Dictionary = {}

func _ready() -> void:
	_build_shop_rows()

	if play_button != null:
		play_button.pressed.connect(func() -> void:
			var tree := get_tree()
			if tree != null:
				tree.change_scene_to_file("res://Scenes/main.tscn")
		)

	if shop_button != null and shop_panel != null:
		shop_button.pressed.connect(func() -> void:
			shop_panel.visible = true
			refresh_shop()
		)

	if close_shop_button != null and shop_panel != null:
		close_shop_button.pressed.connect(func() -> void:
			shop_panel.visible = false
			refresh_shop()
		)

	_update_character_preview()
	refresh_shop()

func _get_game_data() -> Node:
	return get_node_or_null("/root/GameData")

func _get_skins_dict(game_data: Node) -> Dictionary:
	if game_data != null and game_data.get("SKINS") is Dictionary:
		return game_data.get("SKINS")
	return {}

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
	if path.is_empty() or not ResourceLoader.exists(path):
		path = DEFAULT_SKIN_TEXTURE
	var tex: Texture2D = load(path) as Texture2D
	if tex == null:
		tex = load(DEFAULT_SKIN_TEXTURE) as Texture2D
	return tex

func _build_shop_rows() -> void:
	skin_rows.clear()
	if shop_rows_container == null or not is_instance_valid(shop_rows_container):
		return

	var skins: Dictionary = _get_skins_dict(_get_game_data())
	for raw_id in skins.keys():
		var skin_id: String = str(raw_id)
		var skin_info: Variant = skins[skin_id]
		if not (skin_info is Dictionary):
			continue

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
		name_label.custom_minimum_size = Vector2(110, 0)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.text = str(skin_info.get("name", skin_id))
		row.add_child(name_label)

		var btn := Button.new()
		btn.name = "SkinButton"
		btn.custom_minimum_size = Vector2(105, 0)
		btn.pressed.connect(_on_skin_button_pressed.bind(skin_id))
		row.add_child(btn)

		shop_rows_container.add_child(row)
		skin_rows[skin_id] = {"button": btn, "preview": thumb, "name_label": name_label}

func _on_skin_button_pressed(skin_id: String) -> void:
	var game_data: Node = _get_game_data()
	if game_data == null or not game_data.has_method("buy_or_select_skin"):
		return
	game_data.buy_or_select_skin(skin_id)
	refresh_shop()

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
