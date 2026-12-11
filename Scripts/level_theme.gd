class_name LevelTheme
extends Resource

@export var level_name: String = "FNaF 1"
@export var bg_color: Color = Color(0.18, 0.14, 0.22, 1.0)
@export var bg_texture: Texture2D
@export var bg_start_texture: Texture2D
@export var bg_middle_texture: Texture2D
@export var bg_end_texture: Texture2D
## Legacy tuning values kept for resource compatibility. Background zones now
## fit exactly one middle texture column and a whole number of vertical tiles.
@export var bg_middle_tile_width: float = 270.0
@export var bg_middle_scale: float = 0.45

@export_group("Platforms (Colors - temporary)")
@export var color_normal: Color = Color(0.55, 0.25, 0.15, 1.0)
@export var color_moving: Color = Color(0.25, 0.45, 0.75, 1.0)
@export var color_disappearing: Color = Color(0.85, 0.85, 0.90, 1.0)
@export var color_breakable: Color = Color(0.35, 0.20, 0.10, 1.0)

@export_group("Platforms (Textures - later)")
@export var tex_normal: Texture2D
@export var tex_moving: Texture2D
@export var tex_disappearing: Texture2D
@export var tex_breakable: Texture2D

@export_group("Enemies")
@export var enemy_colors: Array[Color] = []
@export var enemy_textures: Array[Texture2D] = []
