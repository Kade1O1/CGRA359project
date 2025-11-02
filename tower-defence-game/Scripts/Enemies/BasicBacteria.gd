extends BaseEnemy

func _ready():
	# Set enemy properties
	enemy_name = "Basic Enemy"
	max_health = 50
	speed = 80.0
	dna_value = 10
	damage_to_player = 1
	colour = Color.GREEN
	
	var game_manager = get_node("/root/Main/GameManager")
	if game_manager.vaccine_active:
		max_health /= 2
	
	# Call parent setup
	super._ready()

func setup_enemy():
	# Basic enemy appearance
	if sprite:
		sprite.modulate = colour
	
	# Adjust collision shape if needed
	if collision and collision.shape is CircleShape2D:
		var circle = collision.shape as CircleShape2D
		circle.radius = 16
