class_name Parasite
extends BaseEnemy

func _ready():
	# Set enemy properties
	enemy_name = "parasite"
	max_health = 150
	speed = 50.0
	dna_value = 20
	damage_to_player = 1
	colour = Color.YELLOW
	
	# Call parent setup
	super._ready()

func setup_enemy():
	if sprite:
		sprite.modulate = colour
	
	# Adjust collision shape if needed
	if collision and collision.shape is CircleShape2D:
		var circle = collision.shape as CircleShape2D
		circle.radius = 16
