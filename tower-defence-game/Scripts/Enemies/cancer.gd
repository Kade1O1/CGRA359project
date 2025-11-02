extends BaseEnemy

var duplication_rate: float = 0.2
var duplication_timer: float = 0.0

@onready var game_manager = get_node("/root/Main/GameManager")

signal duplicated(progress: float)

func _ready():
	# Set enemy properties
	enemy_name = "Cancer"
	max_health = 100
	speed = 60.0
	dna_value = 20
	damage_to_player = 1
	colour = Color.ORANGE
	
	duplicated.connect(game_manager._on_duplicated)
	
	super._ready()


func setup_enemy():
	if sprite:
		sprite.modulate = colour
	
	# Adjust collision shape if needed
	if collision and collision.shape is CircleShape2D:
		var circle = collision.shape as CircleShape2D
		circle.radius = 16
	
	duplication_timer = 1.0 / duplication_rate
	process_mode = Node.PROCESS_MODE_PAUSABLE

func _process(delta):
	if not game_manager.chemo_active:
		handle_duplication(delta)

func handle_duplication(delta):
	duplication_timer -= delta
	
	if duplication_timer <= 0:
		duplicated.emit(path_progress)
		duplication_timer = 1.0 / duplication_rate
