extends Control

# Game state variables
@export var starting_health: int = 20
@export var starting_dna: int = 300
@export var starting_money: int = 500
@export var starting_wave: int = 1

var current_health: int
var current_dna: int
var current_money: int
var current_wave: int
var current_score: int = 0
var game_speed: float = 1.0
var is_paused: bool = false

# UI References
@onready var health_label: Label = $TopBar/HealthContainer/HealthLabel
@onready var DNA_label: Label = $TopBar/DNAContainer/DNALabel
@onready var money_label: Label = $TopBar/MoneyContainer/MoneyLabel
@onready var wave_label: Label = $TopBar/WaveContainer/WaveLabel

@onready var tower_panel: Panel = $TowerPanel
@onready var medicine_panel: Panel = $MedicinePanel
@onready var game_controls: HBoxContainer = $TopBar/GameControls
@onready var pause_button: Button = $TopBar/GameControls/Pause
@onready var speed_button: Button = $TopBar/GameControls/Speed
@onready var next_wave_button: Button = $TopBar/GameControls/NextWave
@onready var sell_button: Button = $"Sell Button"

# Tower selection
var selected_tower_type: String = ""
var tower_costs = {
	"t-cell": 50,
	"neutrophil": 100,
	"macrophage": 150
}

var selected_medicine_type: String = ""
var medicine_costs = {
	"vaccine": 300,
	"chemo": 500
}

# Signals
signal tower_selected(tower_type: String)
signal medicine_selected(medicine_type: String)
signal wave_start_requested
signal game_paused(paused: bool)
signal speed_changed(new_speed: float)
signal sell_selected()

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	initialize_game_state()
	setup_ui()
	connect_signals()

func setup_ui():
	create_tower_selection_panel()
	create_medicine_selection_panel()
	update_all_displays()

func initialize_game_state():
	current_health = starting_health
	current_dna = starting_dna
	current_money = starting_money
	current_wave = starting_wave

func connect_signals():
	if pause_button:
		pause_button.pressed.connect(_on_pause_pressed)
	if speed_button:
		speed_button.pressed.connect(_on_speed_pressed)
	if next_wave_button:
		next_wave_button.pressed.connect(_on_next_wave_pressed)
	if sell_button:
		sell_button.pressed.connect(_on_sell_selected)

func create_tower_selection_panel():
	# Add tower buttons to the panel
	var tower_buttons = tower_panel.get_node("VBoxContainer")
	if not tower_buttons:
		tower_buttons = VBoxContainer.new()
		tower_buttons.name = "VBoxContainer"
		tower_panel.add_child(tower_buttons)
	
	
	# Create tower selection buttons
	create_tower_button("T-Cells", "t-cell", 50, tower_buttons)
	create_tower_button("Neutrophils", "neutrophil", 100, tower_buttons)
	create_tower_button("Macrophages", "macrophage", 150, tower_buttons)

func create_medicine_selection_panel():
	# Add tower buttons to the panel
	var medicine_buttons = medicine_panel.get_node("VBoxContainer")
	if not medicine_buttons:
		medicine_buttons = VBoxContainer.new()
		medicine_buttons.name = "VBoxContainer"
		medicine_panel.add_child(medicine_buttons)
	
	
	# Create tower selection buttons
	create_medicine_button("Vaccine", "vaccine", 300, medicine_buttons)
	create_medicine_button("Chemo", "chemo", 500, medicine_buttons)

func create_tower_button(tower_name: String, tower_type: String, cost: int, parent: Node):
	var button = Button.new()
	button.text = "%s\n%d" % [tower_name, cost]
	button.custom_minimum_size = Vector2(120, 60)
	button.pressed.connect(func(): _on_tower_button_pressed(tower_type))
	parent.add_child(button)
	
	# Disable if can't afford
	button.disabled = current_money < cost

func create_medicine_button(medicine_name: String, medicine_type: String, cost: int, parent: Node):
	var button = Button.new()
	button.text = "%s\n$%d" % [medicine_name, cost]
	button.custom_minimum_size = Vector2(120, 60)
	button.pressed.connect(func(): _on_medicine_button_pressed(medicine_type))
	parent.add_child(button)
	
	# Disable if can't afford
	button.disabled = current_money < cost

func _on_tower_button_pressed(tower_type: String):
	if current_dna >= tower_costs[tower_type]:
		selected_tower_type = tower_type
		tower_selected.emit(tower_type)
		print("Selected tower: ", tower_type)

func _on_medicine_button_pressed(medicine_type: String):
	if current_money >= medicine_costs[medicine_type]:
		selected_medicine_type = medicine_type
		medicine_selected.emit(medicine_type)
		print("Selected medicine: ", medicine_type)

func _on_pause_pressed():
	is_paused = !is_paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Pause/unpause the game
	get_tree().paused = is_paused
	
	pause_button.text = "Resume" if is_paused else "Pause"
	game_paused.emit(is_paused)
	
	print("Game ", "paused" if is_paused else "resumed")

func _on_speed_pressed():
	match game_speed:
		1.0:
			game_speed = 2.0
			speed_button.text = "2x Speed"
		2.0:
			game_speed = 4.0
			speed_button.text = "4x Speed"
		4.0:
			game_speed = 1.0
			speed_button.text = "1x Speed"
	
	speed_changed.emit(game_speed)

func _on_next_wave_pressed():
	wave_start_requested.emit()
	next_wave_button.disabled = true

func _on_sell_selected():
	sell_selected.emit()

# Game state update functions
func update_health(new_health: int):
	current_health = max(0, new_health)
	update_health_display()
	
	if current_health <= 0:
		game_over()

func update_money(new_money: int):
	current_money = max(0, new_money)
	update_money_display()


func update_DNA(new_DNA: int):
	current_dna = max(0, new_DNA)
	update_dna_display()
	update_tower_button_states()

func update_wave(new_wave: int):
	current_wave = new_wave
	update_wave_display()
	next_wave_button.disabled = false

# Display update functions
func update_health_display():
	if health_label:
		health_label.text = "Health: %d" % current_health
		# Change color based on health
		if current_health <= 5:
			health_label.modulate = Color.RED
		elif current_health <= 10:
			health_label.modulate = Color.YELLOW
		else:
			health_label.modulate = Color.WHITE

func update_money_display():
	if money_label:
		money_label.text = "Money: $%d" % current_money

func update_dna_display():
	if DNA_label:
		DNA_label.text = "DNA: %d" % current_dna

func update_wave_display():
	if wave_label:
		wave_label.text = "Wave: %d" % current_wave

func update_all_displays():
	update_health_display()
	update_dna_display()
	update_money_display()
	update_wave_display()
	pause_button.text = "Pause"
	speed_button.text = "1x Speed"
	next_wave_button.text = "Start Wave"

func update_tower_button_states():
	var tower_buttons = tower_panel.get_node("VBoxContainer")
	if not tower_buttons:
		return
	
	for button in tower_buttons.get_children():
		if button is Button:
			var tower_type = ""
			var cost = 0
			
			if "T-Cells" in button.text:
				tower_type = "t-cell"
			elif "Neutrophils" in button.text:
				tower_type = "neutrophil"
			elif "Macrophages" in button.text:
				tower_type = "macrophage"
			
			if tower_type != "":
				cost = tower_costs[tower_type]
				button.disabled = current_dna < cost

func update_medicine_button_states():
	var medicine_buttons = medicine_panel.get_node("VBoxContainer")
	if not medicine_buttons:
		return
	
	for button in medicine_buttons.get_children():
		if button is Button:
			var medicine_type = ""
			var cost = 0
			
			if "Vaccine" in button.text:
				medicine_type = "vaccine"
			
			if "Chemo" in button.text:
				medicine_type = "chemo"
			
			if medicine_type != "":
				cost = medicine_costs[medicine_type]
				button.disabled = current_money < cost

func spend_money(amount: int) -> bool:
	if current_money >= amount:
		update_money(current_money - amount)
		return true
	return false

func spend_dna(amount: int) -> bool:
	if current_dna >= amount:
		update_DNA(current_dna - amount)
		return true
	return false

func earn_money(amount: int):
	update_money(current_money + amount)

func earn_dna(amount: int):
	update_DNA(current_dna + amount)

func take_damage(amount: int):
	update_health(current_health - amount)

func game_over():
	print("Game Over!")
	show_game_over_screen()

func show_game_over_screen():
	# Create game over popup
	var popup = AcceptDialog.new()
	popup.dialog_text = "Game Over!\nWaves Completed: %d" % [current_wave - 1]
	popup.title = "Game Over"
	popup.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(popup)
	popup.popup_centered()
	
	var ok_button = popup.get_ok_button()
	if ok_button:
		ok_button.pressed.connect(_on_game_over_confirmed)
	
	get_tree().paused = true

func _on_game_over_confirmed():
	get_tree().quit()

func on_tower_placed(tower_type: String):
	var cost = tower_costs[tower_type]
	spend_dna(cost)

func on_medicine_used(medicine_type: String):
	var cost = medicine_costs[medicine_type]
	spend_money(cost)

func on_wave_completed():
	earn_money(50)
