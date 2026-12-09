extends Control

@onready var tokens_label: Label = $TokensLabel
@onready var shop_panel: PanelContainer = $ShopPanel
@onready var shop_tokens_label: Label = $ShopPanel/MarginContainer/VBoxContainer/ShopTokensLabel
@onready var close_shop_button: Button = $ShopPanel/MarginContainer/VBoxContainer/CloseShopButton
@onready var shop_button: Button = $ShopButton
@onready var play_button: Button = $PlayButton

var skin_buttons: Dictionary = {}

func _ready() -> void:
	skin_buttons = {
		"freddy": $ShopPanel/MarginContainer/VBoxContainer/FreddyRow/FreddyBtn,
		"bonnie": $ShopPanel/MarginContainer/VBoxContainer/BonnieRow/BonnieBtn,
		"chica": $ShopPanel/MarginContainer/VBoxContainer/ChicaRow/ChicaBtn,
		"foxy": $ShopPanel/MarginContainer/VBoxContainer/FoxyRow/FoxyBtn,
	}

	play_button.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://Scenes/main.tscn")
	)

	shop_button.pressed.connect(func() -> void:
		shop_panel.visible = true
		refresh_shop()
	)

	close_shop_button.pressed.connect(func() -> void:
		shop_panel.visible = false
	)

	for skin_id in skin_buttons.keys():
		var btn: Button = skin_buttons[skin_id]
		btn.pressed.connect(_on_skin_button_pressed.bind(skin_id))

	refresh_shop()

func _on_skin_button_pressed(skin_id: String) -> void:
	GameData.buy_or_select_skin(skin_id)
	refresh_shop()

func refresh_shop() -> void:
	var tokens_text: String = "Faz-Tokens: " + str(GameData.total_tokens)
	tokens_label.text = tokens_text
	shop_tokens_label.text = tokens_text

	for skin_id in skin_buttons.keys():
		var btn: Button = skin_buttons[skin_id]
		var price: int = int(GameData.SKINS[skin_id]["price"])
		if skin_id == GameData.selected_skin:
			btn.text = "Vybráno"
			btn.disabled = true
		elif skin_id in GameData.unlocked_skins:
			btn.text = "Vybrat"
			btn.disabled = false
		else:
			btn.text = "Koupit (" + str(price) + ")"
			btn.disabled = GameData.total_tokens < price
