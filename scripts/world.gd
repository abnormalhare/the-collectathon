extends Node2D
class_name GameWorld

@onready var tiles: TileMapLayer = $Tiles
@export var colors: Dictionary[Vector2i, Vector4]
