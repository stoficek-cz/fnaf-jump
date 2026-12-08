extends Control

var tokens_label: Label
var shop_panel: PanelContainer
var shop_tokens_label: Label
var skin_buttons: Dictionary = {}

func _ready() -> void:
	# Propojení tlačítka pro spuštění hry (uprav název uzlu, pokud se jmenuje jinak)
	var play_btn := find_child("StartButton", true, false) as Button
	if play_btn == null:
		play_btn = find_child("PlayButton", true, false) as Button
	if play_btn != null:
		play_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://Scenes/main.tscn"))

	# Zobrazení Faz-Tokenů v horním rohu
	tokens_label = Label.new()
	tokens_label.position = Vector2(20, 20)
	add_child(tokens_label)

	# Tlačítko pro otevření obchodu
	var shop_btn := Button.new()
	shop_btn.text = "Obchod"
	shop_btn.position = Vector2(20, 60)
	shop_btn.custom_minimum_size = Vector2(140, 40)
	shop_btn.pressed.connect(_on_open_shop)
	add_child(shop_btn)

	_build_shop_ui()
	refresh_shop()

func _build_shop_ui() -> void:
	shop_panel = PanelContainer.new()
	shop_panel.visible = false
	shop_panel.size = Vector2(360, 340)
	shop_panel.position = Vector2(90, 310)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.12, 0.16, 0.96)
	style.set_border_width_all(2)
	style.border_color = Color(0.85, 0.65, 0.2, 1.0)
	style.set_corner_radius_all(8)
	shop_panel.add_theme_stylebox_override("panel", style)
	add_child(shop_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	shop_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "OBCHOD SE SKINY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	shop_tokens_label = Label.new()
	shop_tokens_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(shop_tokens_label)

	for skin_id in GameData.SKINS.keys():
		var skin_info: Dictionary = GameData.SKINS[skin_id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		vbox.add_child(row)

		var preview := ColorRect.new()
		preview.custom_minimum_size = Vector2(32, 32)
		preview.color = skin_info["color"]
		row.add_child(preview)

		var name_label := Label.new()
		name_label.text = skin_info["name"]
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)

		var action_btn := Button.new()
		action_btn.custom_minimum_size = Vector2(120, 32)
		action_btn.pressed.connect(_on_skin_button_pressed.bind(skin_id))
		row.add_child(action_btn)
		skin_buttons[skin_id] = action_btn

	var close_btn := Button.new()
	close_btn.text = "Zavřít"
	close_btn.pressed.connect(func(): shop_panel.visible = false)
	vbox.add_child(close_btn)

func _on_open_shop() -> void:
	shop_panel.visible = true
	refresh_shop()

func _on_skin_button_pressed(skin_id: String) -> void:
	GameData.buy_or_select_skin(skin_id)
	refresh_shop()

func refresh_shop() -> void:
	var tokens_text := "Faz-Tokens: " + str(GameData.total_tokens)
	tokens_label.text = tokens_text
	shop_tokens_label.text = tokens_text

	for skin_id in skin_buttons.keys():
		var btn: Button = skin_buttons[skin_id]
		var price: int = GameData.SKINS[skin_id]["price"]
		if skin_id == GameData.selected_skin:
			btn.text = "Vybráno"
			btn.disabled = true
		elif skin_id in GameData.unlocked_skins:
			btn.text = "Vybrat"
			btn.disabled = false
		else:
			btn.text = "Koupit (" + str(price) + ")"
			btn.disabled = GameData.total_tokens < price
