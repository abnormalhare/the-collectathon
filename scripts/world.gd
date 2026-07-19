extends Node2D
class_name GameWorld

@onready var tiles: TileMapLayer = $Tiles
@onready var star_list: Node2D = $Stars
@onready var respawn_list: Node2D = $Respawns
@onready var death_plane_list: Node2D = $DeathPlanes
@export var colors: Dictionary[Vector2i, Vector4]

@onready var stars_left_in_world := star_list.get_child_count()

var player: Player

func setup_stars() -> void:
	for star in star_list.get_children():
		if star.name in Save.stars_collected:
			star.queue_free()
			star_list.remove_child(star)
			stars_left_in_world -= 1
			continue

		if star is Star:
			star.update_star_count.connect(update_star_count.bind(star))
			continue
		else:
			assert(false, "There's something that isn't a star in the star list!")

func setup_respawns() -> void:
	for respawn in respawn_list.get_children():
		if respawn is RespawnPoint:
			respawn.set_respawn_point.connect(set_respawn_point)
		else:
			assert(false, "There's something that isn't a respawn in the respawn list!")

func setup_death_planes() -> void:
	for death_plane in death_plane_list.get_children():
		if death_plane is DeathPlane:
			death_plane.kill_player.connect(kill_player)
		else:
			assert(false, "There's something that isn't a death plane in the death plane list!")

func _ready() -> void:
	setup_stars()
	setup_respawns()
	setup_death_planes()

func update_star_count(star: Star) -> void:
	stars_left_in_world -= 1
	print("%s collected" % star.name)
	print("stars: ", stars_left_in_world)

func set_respawn_point(pos: Vector2) -> void:
	Save.respawn_location = pos

func kill_player() -> void:
	player.kill()
