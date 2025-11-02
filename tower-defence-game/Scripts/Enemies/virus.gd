extends BaseEnemy

var mutation_rate: float = 1.0 / 3.0
var mutation_timer: float = 0.0

func _ready():
	# Set enemy properties
	enemy_name = "Virus"
	max_health = 100
	speed = 80.0
	dna_value = 20
	damage_to_player = 1
	colour = Color.BLUE
	
	var game_manager = get_node("/root/Main/GameManager")
	if game_manager.vaccine_active:
		max_health /= 2
	
	# Call parent setup
	super._ready()

func setup_enemy():
	if sprite:
		sprite.modulate = colour
	
	# Adjust collision shape if needed
	if collision and collision.shape is CircleShape2D:
		var circle = collision.shape as CircleShape2D
		circle.radius = 16
	
	mutation_timer = 1.0 / mutation_rate
	process_mode = Node.PROCESS_MODE_PAUSABLE

func _process(delta):
	handle_mutation(delta)

func handle_mutation(delta):
	mutation_timer -= delta
	
	if mutation_timer <= 0:
		mutate()
		mutation_timer = 1.0 / mutation_rate

func mutate():
	var rand = randf()
	
	if rand < 0.4:
		inc_health(10)
	elif rand < 0.7:
		speed += 5
	elif rand < 0.9:
		dna_value -= 2
	else:
		damage_to_player += 1

func inc_health(health):
	max_health += health
	current_health += health
