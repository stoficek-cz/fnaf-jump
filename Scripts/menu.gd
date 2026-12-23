extends Control

const SKIN_REGIONS := {
	"freddy": Rect2(86.81978, 76.9171, 89.99852, 166.35568),
	"bonnie": Rect2(623.0, 65.0, 96.0, 175.0),
	"chica": Rect2(1162.0, 160.0, 100.0, 178.0),
	"foxy": Rect2(1710.0, 285.0, 100.0, 168.0),
}

@onready var tokens_label: Label = $TokensLabel
@onready var shop_panel: PanelContainer = $ShopPanel
@onready var shop_tokens_label: Label = $ShopPanel/MarginContainer/VBoxContainer/ShopTokensLabel
@onready var close_shop_button: Button = $ShopPanel/MarginContainer/VBoxContainer/CloseShopButton
@onready var shop_button: Button = $ShopButton
@onready var play_button: Button = $PlayButton
@onready var character_preview: Sprite2D = $CharacterPreview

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
		refresh_shop()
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
	_update_character_preview()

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

func _update_character_preview() -> void:
	var skin_id: String = str(GameData.selected_skin)
	if not SKIN_REGIONS.has(skin_id):
		skin_id = "freddy"
	character_preview.region_enabled = true
	character_preview.region_rect = SKIN_REGIONS[skin_id]
	character_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
