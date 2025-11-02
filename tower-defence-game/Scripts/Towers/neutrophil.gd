extends BaseTower

func _ready():
	# Set tower properties
	tower_name = "Neutrophil Generator"
	damage = 50
	production_rate = 0.5
	cost = 100
	cell_speed = 200.0
	cell_lifespan = 8.0
	
	# Call parent setup
	super._ready()
