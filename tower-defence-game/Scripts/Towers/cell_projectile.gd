# CellProjectile.gd - Defender cell that patrols the bloodstream
extends Node2D

var track: Node2D = null
var progress: float = 0.0  # Position on track (0.0 to 1.0)
var damage: int = 10
var speed: float = 150.0
var lifespan: float = 5.0  # How long the cell lives
var tower: Node2D = null
var has_hit: bool = false
var age: float = 0.0  # How old the cell is

# Movement states
enum State { MOVING_TO_TRACK, PATROLLING }
var state = State.MOVING_TO_TRACK
var target_track_position: Vector2
var tower_position: Vector2

@onready var sprite: Sprite2D = $Sprite2D
@onready var detection_area: Area2D = $DetectionArea

func _ready():
	# Make cell pausable
	process_mode = Node.PROCESS_MODE_PAUSABLE
	
	add_to_group("cells")
	
	# Connect detection area
	if detection_area:
		detection_area.body_entered.connect(_on_body_entered)

func setup(p_track: Node2D, start_progress: float, p_damage: int, p_speed: float, p_lifespan: float, p_tower: Node2D):
	track = p_track
	progress = start_progress
	damage = p_damage
	speed = p_speed
	lifespan = p_lifespan
	tower = p_tower
	age = 0.0
	
	# Store tower position
	tower_position = p_tower.global_position
	
	# Calculate target position on track
	if track and track.has_method("get_position_on_path"):
		target_track_position = track.get_position_on_path(progress)
	
	# Start at tower position
	global_position = tower_position
	state = State.MOVING_TO_TRACK

func _process(delta):
	if not track or not track.has_method("get_position_on_path"):
		queue_free()
		return
	
	# Age the cell
	age += delta
	
	# Check if cell has expired
	if age >= lifespan:
		die_of_old_age()
		return
	
	# Update visual based on age
	update_aging_visual()
	
	# Handle movement based on state
	match state:
		State.MOVING_TO_TRACK:
			move_to_track(delta)
		State.PATROLLING:
			patrol_track(delta)

func move_to_track(delta):
	# Move from tower toward the track
	var direction = (target_track_position - global_position).normalized()
	var distance_to_travel = speed * delta
	var distance_to_target = global_position.distance_to(target_track_position)
	
	if distance_to_target <= distance_to_travel:
		# Reached the track
		global_position = target_track_position
		state = State.PATROLLING
		print("Defender cell reached track, starting patrol")
	else:
		# Keep moving toward track
		global_position += direction * distance_to_travel
		
		# Rotate to face movement direction
		if direction != Vector2.ZERO:
			rotation = direction.angle()

func patrol_track(delta):
	# Move backwards along track (towards start, hunting for invaders)
	var total_distance = track.get_total_path_distance()
	progress -= (speed * delta) / total_distance
	
	# Remove cell if it reaches the start
	if progress <= 0.0:
		die_of_old_age()
		return
	
	# Update position along track
	global_position = track.get_position_on_path(progress)
	
	# Update rotation to face backward along track
	if track.has_method("get_direction_on_path"):
		var direction = track.get_direction_on_path(progress)
		if direction != Vector2.ZERO:
			rotation = direction.angle() + PI  # Add PI to face backwards

func update_aging_visual():
	if sprite:
		# Fade out as cell ages (starts at 1.0, ends at 0.3 alpha)
		var life_remaining = 1.0 - (age / lifespan)
		var alpha = lerp(0.3, 1.0, life_remaining)
		sprite.modulate.a = alpha

func _on_body_entered(body: Node):
	if has_hit:
		return
	
	# Check if we hit an enemy (pathogen)
	if body.is_in_group("enemies"):
		attack_pathogen(body)

func attack_pathogen(enemy: Node):
	if has_hit:
		return
	
	has_hit = true
	print("Defender cell attacked pathogen!")
	
	# Deal damage
	if enemy.has_method("take_damage"):
		enemy.take_damage(damage)
	
	# Notify tower
	if tower and tower.has_method("on_cell_hit_enemy"):
		tower.on_cell_hit_enemy(enemy, damage)
	
	# Defender cell sacrifices itself in the attack
	queue_free()

func die_of_old_age():
	# Cell expired naturally
	create_death_effect()
	queue_free()

func create_death_effect():
	# Gentle fade when dying of old age
	if sprite:
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", Color.TRANSPARENT, 0.2)
