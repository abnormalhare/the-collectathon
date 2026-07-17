extends Node

var total_stars := 0
var stars_collected: Array[String] = []
var respawn_location := Vector2()

func collect_star(star_name: String) -> void:
	stars_collected.append(star_name)
