extends BaseEnemy

func _ready():
	# Set enemy properties
	enemy_name = "Clot"
	max_health = 200
	speed = 0.0
	dna_value = 10
	damage_to_player = 0
	colour = Color.PURPLE
	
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

# Basic enemy has no special abilities, just uses base behavior
