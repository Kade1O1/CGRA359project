extends BaseEnemy

func _ready():
	# Set enemy properties - high health, slow, valuable
	enemy_name = "Strong Enemy"
	max_health = 150
	speed = 50.0
	dna_value = 25
	damage_to_player = 2
	colour = Color.RED
	
	var game_manager = get_node("/root/Main/GameManager")
	if game_manager.vaccine_active:
		max_health /= 2
	
	# Call parent setup
	super._ready()

func setup_enemy():
	if sprite:
		sprite.modulate = colour
	
	# Bigger collision shape
	if collision and collision.shape is CircleShape2D:
		var circle = collision.shape as CircleShape2D
		circle.radius = 16

func take_damage(damage: int):
	super.take_damage(damage)
	
	print("Strong enemy took ", damage)

# Strong enemy could have special death behavior
func die():
	print("Strong enemy defeated! Big money reward!")
	# Maybe spawn smaller enemies, or give bonus money
	super.die()
