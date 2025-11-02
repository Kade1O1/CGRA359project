extends BaseEnemy

func _ready():
	# Set enemy properties - low health, very fast, medium value
	enemy_name = "Fast Enemy"
	max_health = 25
	speed = 150.0
	dna_value = 15
	damage_to_player = 1
	colour = Color.CYAN
	
	var game_manager = get_node("/root/Main/GameManager")
	if game_manager.vaccine_active:
		max_health /= 2
	
	# Call parent setup
	super._ready()

func setup_enemy():
	# Fast enemy appearance - smaller and blue
	if sprite:
		sprite.modulate = colour
	
	if collision and collision.shape is CircleShape2D:
		var circle = collision.shape as CircleShape2D
		circle.radius = 16

func _physics_process(delta):
	# Call parent movement
	super._physics_process(delta)

func move_along_path(delta: float):
		
	# Normal movement
	super.move_along_path(delta)

# Fast enemy is more vulnerable to damage (glass cannon)
func take_damage(damage: int):
	super.take_damage(damage)
	
	print("Fast enemy took ", damage)
