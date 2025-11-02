extends Node

# References to main systems
@onready var track = $"../Track"
@onready var ui: Control = $"../CanvasLayer/UI"

# Game state
var selected_tower_type: String = ""
var enemies: Array = []
var towers: Array = []
var current_wave: int = 1
var wave_in_progress: bool = false
var sell: bool = false

@export var parasite_range = 100
var enemy_scenes = {
	"basic": preload("res://Scenes/Enemies/basic_bacteria.tscn"),
	"strong": preload("res://scenes/Enemies/strong_bacteria.tscn"),
	"fast": preload("res://scenes/Enemies/fast_bacteria.tscn"),
	"virus": preload("res://scenes/Enemies/virus.tscn"),
	"cancer": preload("res://scenes/Enemies/cancer.tscn"),
	"clot": preload("res://scenes/Enemies/blood_clot.tscn"),
	"parasite": preload("res://scenes/Enemies/parasite.tscn"),
	"fungus": preload("res://scenes/Enemies/fungus.tscn")
}

var tower_scenes = {
	"t-cell": preload("res://Scenes/Towers/t_cell.tscn"),
	"neutrophil": preload("res://Scenes/Towers/neutrophil.tscn"),
	"macrophage": preload("res://Scenes/Towers/macrophage.tscn")
}

var vaccine_active: bool = false
var vaccine_waves: int = 0
var chemo_active: bool = false
var chemo_waves: int = 0

func _ready():
	setup_connections()

func setup_connections():
	# Connect UI signals
	if ui:
		ui.tower_selected.connect(_on_tower_selected)
		ui.medicine_selected.connect(_on_medicine_selected)
		ui.wave_start_requested.connect(_on_wave_start_requested)
		ui.game_paused.connect(_on_game_paused)
		ui.speed_changed.connect(_on_speed_changed)
		ui.sell_selected.connect(_on_sell)

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		handle_mouse_click(event.global_position)

func handle_mouse_click(pos: Vector2):
	if sell:
		for tower in towers:
			if (tower.global_position - pos).length() < 35:
				towers.erase(tower)
				tower.sell()
		sell = false
		return
	
	if selected_tower_type == "":
		return
		
	# Check if position is valid for tower placement
	if can_place_tower_at(pos):
		place_tower(pos, selected_tower_type)
		ui.on_tower_placed(selected_tower_type)
		selected_tower_type = ""
	else:
		print("Cannot place tower here!")

func can_place_tower_at(pos: Vector2) -> bool:
	# Check if position is on the track
	if track.has_method("is_position_on_track"):
		return not track.is_position_on_track(pos)
	return true

func place_tower(pos: Vector2, tower_type: String):
	print("Placing %s tower at %s" % [tower_type, pos])
	var tower_scene = tower_scenes[tower_type]
	var tower = tower_scene.instantiate()
	tower.global_position = pos
		
	get_parent().add_child(tower)
	towers.append(tower)
	
	if wave_in_progress:
		start_all_tower_production()

func _on_tower_selected(tower_type: String):
	selected_tower_type = tower_type
	print("Selected tower type: ", tower_type)

func _on_medicine_selected(medicine_type: String):
	ui.on_medicine_used(medicine_type)
	if medicine_type == "vaccine":
		vaccine_active = true
		vaccine_waves = 5
		print("Vaccine used")
	
	if medicine_type == "chemo":
		chemo_active = true
		chemo_waves = 3
		print("Chemo used")

func update_medicine():
	vaccine_waves -= 1
	chemo_waves -= 1

func _on_wave_start_requested():
	if not wave_in_progress:
		start_wave()

func _on_game_paused(paused: bool):
	get_tree().paused = paused
	print("Game paused: ", paused)

func _on_speed_changed(new_speed: float):
	Engine.time_scale = new_speed
	print("Speed changed to: ", new_speed)

func _on_sell():
	if not selected_tower_type == "":
		selected_tower_type = ""
	sell = true

func sell_tower(sell_value):
	ui.earn_dna(sell_value)

func start_wave():
	wave_in_progress = true
	ui.update_wave(current_wave)
	print("Starting wave ", current_wave)
	
	start_all_tower_production()
	
	# Spawn enemies for this wave
	spawn_wave_enemies()

func start_all_tower_production():
	for tower in towers:
		if tower and tower.has_method("start_production"):
			tower.start_production()

func stop_all_tower_production():
	for tower in towers:
		if tower and tower.has_method("stop_production"):
			tower.stop_production()

func kill_all_cells():
	# Get all cell projectiles in the scene
	var all_cells = get_tree().get_nodes_in_group("cells")
	
	print("Killing ", all_cells.size(), " defender cells")
	
	for cell in all_cells:
		if is_instance_valid(cell):
			cell.queue_free()
	
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	
	print("All cells eliminated")

func spawn_wave_enemies():
	var enemy_count = 5 + (current_wave * 2)
	for i in enemy_count:
		await get_tree().create_timer(0.8, false).timeout
		var enemy_type = choose_enemy_type()
		if enemy_type == "clot":
			var rand = randf()
			var prog = 0.5 * rand + 0.25
			spawn_enemy(enemy_type, prog)
		else:
			spawn_enemy(enemy_type, 0.0)
	finish_wave()

func choose_enemy_type() -> String:
	var rand = randf()
	
	if rand < 0.3:
		rand = randf()
		if rand < 0.5:
			return "basic"
		elif rand < 0.8:
			return "fast"
		else:
			return "strong"
	elif rand < 0.5:
		return "virus"  
	elif rand < 0.7:
		return "cancer"
	elif rand < 0.8:
		return "clot"
	elif rand < 0.9:
		return "fungus"
	else:
		return "parasite"

func spawn_enemy(enemy_type: String = "basic", start_progress: float = 0.0):
	if enemy_type in enemy_scenes:
		var enemy_scene = enemy_scenes[enemy_type]
		var enemy = enemy_scene.instantiate()
		
		# Set initial position based on progress (0.0 to 1.0)
		if track and track.has_method("get_position_on_path"):
			enemy.global_position = track.get_position_on_path(max(0, start_progress))
		else:
			# Fallback to first waypoint
			enemy.global_position = track.get_waypoints()[0]
		
		get_parent().add_child(enemy)
		
		# Set the enemy's path progress if it has that property
		if enemy.has_method("set_path_progress"):
			enemy.set_path_progress(start_progress)
		elif "path_progress" in enemy:
			enemy.path_progress = start_progress
		
		# Connect signals for when enemy dies/reaches end
		enemy.enemy_died.connect(_on_enemy_died)
		enemy.enemy_reached_end.connect(_on_enemy_reached_end)
		
		enemies.append(enemy)
		print("Spawned ", enemy_type, " enemy at progress: ", start_progress)

func _on_enemy_died(enemy: BaseEnemy):
	enemies.erase(enemy)
	ui.earn_dna(enemy.get_dna_value())  # Give money based on enemy type
	
	finish_wave()

func _on_enemy_reached_end(enemy: BaseEnemy):
	enemies.erase(enemy)
	ui.take_damage(enemy.get_damage_to_player())  # Damage based on enemy type
	
	finish_wave()

func _on_duplicated(progress: float = 0.0):
	spawn_enemy("cancer", progress - 0.05)

func finish_wave():
	if (enemies.is_empty() or check_for_clots()) and wave_in_progress:
		complete_wave()  # Auto-complete wave when all enemies are dead or passed

func check_for_clots() -> bool:
	for enemy in enemies:
		if is_instance_valid(enemy):
			if enemy.enemy_name != "Clot":
				return false
	return true

func complete_wave():
	on_wave_completed()
	print("All enemies defeated! Wave complete.")

func on_wave_completed():
	wave_in_progress = false
	current_wave += 1
	ui.on_wave_completed()
	ui.update_wave(current_wave)
	stop_all_tower_production()
	kill_all_cells()
	update_medicine()
	print("Wave completed! Next wave: ", current_wave)
