class_name BaseEnemy
extends CharacterBody2D

# Enemy properties
@export var enemy_name: String = "Base Enemy"
@export var max_health: int = 50
@export var speed: float = 100.0
@export var dna_value: int = 10
@export var damage_to_player: int = 1
@export var colour: Color = Color.WHITE

# Current state
var current_health: int
var path_progress: float = 0.0
var track: Node2D
var is_dead: bool = false
@onready var sprite: Sprite2D = $Sprite2D
# @onready var health_bar: ProgressBar = $HealthBar
@onready var collision: CollisionShape2D = $CollisionShape2D



# Signals
signal enemy_died(enemy: BaseEnemy)
signal enemy_reached_end(enemy: BaseEnemy)
signal health_changed(current_health: int, max_health: int)

func _ready():
	# Initialize health
	current_health = max_health
	
	# Add to enemies group
	add_to_group("enemies")
	
	# Find the track
	track = get_node("/root/Main/Track")
	
	# Setup visuals
	setup_enemy()
	# update_health_bar()

func setup_enemy():
	# Override in specific enemy types for unique visuals
	pass

func _physics_process(delta):
	if not is_dead and track:
		if current_health > max_health:
			current_health = max_health
		move_along_path(delta)

func move_along_path(delta: float):
	if not track or not track.has_method("get_total_path_distance"):
		return
	
	var total_distance = track.get_total_path_distance()
	path_progress += (speed * delta) / total_distance
	
	if path_progress >= 1.0:
		# Enemy reached the end
		reach_end()
		return
	
	# Update position and rotation
	if track.has_method("get_position_on_path"):
		global_position = track.get_position_on_path(path_progress)
	
	if track.has_method("get_direction_on_path"):
		var direction = track.get_direction_on_path(path_progress)
		if direction != Vector2.ZERO:
			rotation = direction.angle()

func take_damage(damage: int):
	if is_dead:
		return
		
	current_health -= damage
	current_health = max(0, current_health)
	
	# Flash effect when hit
	flash_damage()
	
	if current_health <= 0:
		die()

func heal_health(health: int):
	if is_dead:
		return
		
	current_health += health
	current_health = min(max_health, current_health)
	
	# Flash effect when hit
	flash_heal()

func flash_damage():
	# Simple damage flash effect
	if sprite:
		sprite.modulate = Color.RED
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", colour, 0.2)

func flash_heal():
	# Simple damage flash effect
	if sprite:
		sprite.modulate = Color.GREEN
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", colour, 0.2)

func die():
	if is_dead:
		return
		
	is_dead = true
	enemy_died.emit(self)
	
	# Death animation (simple fade)
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.3)
	tween.tween_callback(queue_free)

func reach_end():
	if is_dead:
		return
		
	enemy_reached_end.emit(self)
	queue_free()

func get_health() -> int:
	return current_health

func get_max_health() -> int:
	return max_health

func get_path_progress() -> float:
	return path_progress

func get_dna_value() -> int:
	return dna_value

func get_damage_to_player() -> int:
	return damage_to_player
