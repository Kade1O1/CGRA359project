class_name BaseTower
extends Node2D

# Tower properties
@export var tower_name: String = "Base Tower"
@export var damage: int = 10
@export var production_rate: float = 2.0  # Cells produced per second
@export var cost: int = 50
@export var cell_speed: float = 150.0  # Speed of cell moving along track
@export var cell_lifespan: float = 5.0  # How long cell lives (in seconds)

# Internal state
@onready var game_manager = get_node("/root/Main/GameManager")
var production_timer: float = 0.0
var track: Node2D = null
var closest_track_position: float = 0.0  # Progress on track (0.0 to 1.0)
var is_producing: bool = false
var detected_parasite = false
var is_chemo_active = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var parasite_detect: Area2D = $Area2D
@onready var parasite_range_shape: CollisionShape2D = $Area2D/CollisionShape2D

# Projectile scene
var cell_projectile_scene = preload("res://Scenes/Towers/cell_projectile.tscn")

# Signals
signal cell_produced
signal enemy_hit(enemy: Node, damage: int)
signal tower_sold(sell_value)

func _ready():
	setup_tower()
	find_track()
	find_closest_track_position()

func setup_tower():
	# Set up production timer
	production_timer = 1.0 / production_rate
	var circle = parasite_range_shape.shape as CircleShape2D
	circle.radius = game_manager.parasite_range
	tower_sold.connect(game_manager.sell_tower)
	process_mode = Node.PROCESS_MODE_PAUSABLE

func find_track():
	# Find the track in the scene
	track = get_node_or_null("/root/Main/Track")
	
	if not track:
		print("Warning: Tower couldn't find track!")

func find_closest_track_position() -> void:
	if not track or not track.has_method("get_waypoints"):
		return
	
	var waypoints = track.get_waypoints()
	var closest_distance = INF
	var closest_progress = 0.0
	
	# Check each segment of the track
	for i in range(waypoints.size() - 1):
		var start_point = waypoints[i]
		var end_point = waypoints[i + 1]
		
		# Find closest point on this segment
		var segment_closest = get_closest_point_on_segment(global_position, start_point, end_point)
		var distance = global_position.distance_to(segment_closest)
		
		if distance < closest_distance:
			closest_distance = distance
			# Calculate progress along entire track
			var distance_to_segment = 0.0
			for j in range(i):
				distance_to_segment += waypoints[j].distance_to(waypoints[j + 1])
			distance_to_segment += start_point.distance_to(segment_closest)
			closest_progress = distance_to_segment / track.get_total_path_distance()
	
	closest_track_position = closest_progress
	print(tower_name, " positioned at track progress: ", closest_progress)

func get_closest_point_on_segment(point: Vector2, seg_start: Vector2, seg_end: Vector2) -> Vector2:
	var seg_vec = seg_end - seg_start
	var point_vec = point - seg_start
	var seg_len = seg_vec.length()
	
	if seg_len == 0:
		return seg_start
	
	var t = clamp(point_vec.dot(seg_vec) / (seg_len * seg_len), 0.0, 1.0)
	return seg_start + t * seg_vec

func _process(delta):
	is_chemo_active = game_manager.chemo_active
	var enemies = parasite_detect.get_overlapping_bodies()
	detected_parasite = parasite_detection(enemies)
	
	if is_producing and !detected_parasite :
		handle_production(delta)

func parasite_detection(bodies):
	for body in bodies:
		if body is Parasite:
			return true
		
	return false

func handle_production(delta):
	production_timer -= delta
	
	if production_timer <= 0:
		produce_cell()
		production_timer = 1.0 / production_rate
		if is_chemo_active:
			production_timer *= 2.0

func produce_cell():
	if not track or not track.has_method("get_position_on_path"):
		return
	
	# Create cell projectile
	var cell = cell_projectile_scene.instantiate()
	get_parent().add_child(cell)
	
	# Position cell at closest point on track
	cell.global_position = global_position
	
	# Configure cell
	cell.setup(track, closest_track_position, damage, cell_speed, cell_lifespan, self)
	
	cell_produced.emit()
	print(tower_name, " produced defender cell")

func start_production():
	is_producing = true
	print(tower_name, " started producing cells")

func stop_production():
	is_producing = false
	print(tower_name, " stopped producing cells")

func on_cell_hit_enemy(enemy: Node, damage_dealt: int):
	enemy_hit.emit(enemy, damage_dealt)

func upgrade():
	# Increase production rate
	production_rate += 0.5
	print(tower_name, " upgraded! Production rate: ", production_rate)

func sell():
	var sell_value = int(cost * 0.6)
	tower_sold.emit(sell_value)
	queue_free()
