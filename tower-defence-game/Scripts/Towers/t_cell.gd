extends BaseTower

func _ready():
	# Set tower properties
	tower_name = "T-Cells"
	damage = 15
	production_rate = 1.0  # Cells per second
	cost = 50
	cell_speed = 120.0
	cell_lifespan = 5.0  # In seconds
	
	# Call parent setup
	super._ready()
