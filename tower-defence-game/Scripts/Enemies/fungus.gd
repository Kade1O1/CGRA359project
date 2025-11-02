extends BaseEnemy

var heal_rate: float = 1.0 / 2.0
var heal_timer: float = 0.0
var heal_range_value = 100

@onready var heal_range: Area2D = $Area2D
@onready var heal_range_shape: CollisionShape2D = $Area2D/CollisionShape2D

func _ready():
	# Set enemy properties
	enemy_name = "Fungus"
	max_health = 100
	speed = 80.0
	dna_value = 20
	damage_to_player = 1
	colour = Color.PINK
	
	heal_range_shape.shape.radius = heal_range_value
	
	# Call parent setup
	super._ready()

func setup_enemy():
	if sprite:
		sprite.modulate = colour
	
	# Adjust collision shape if needed
	if collision and collision.shape is CircleShape2D:
		var circle = collision.shape as CircleShape2D
		circle.radius = 16
	
	heal_timer = 1.0 / heal_rate
	process_mode = Node.PROCESS_MODE_PAUSABLE

func _process(delta):
	handle_heal(delta)

func handle_heal(delta):
	heal_timer -= delta
	
	if heal_timer <= 0:
		heal()
		heal_timer = 1.0 / heal_rate

func heal():
	for body in heal_range.get_overlapping_bodies():
		if is_instance_valid(body) and body is BaseEnemy:
			body.heal_health(10)
