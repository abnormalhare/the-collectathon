extends Node2D
class_name GameWorld

@onready var tiles = $Tiles
@export var colors: Dictionary[Vector2i, Vector4]
