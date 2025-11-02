extends BaseTower

@export var splash_radius: float = 100.0

func _ready():
	# Set tower properties
	tower_name = "Macrophage Generator"
	damage = 20
	production_rate = 0.8  # Moderate production
	cost = 150
	cell_speed = 80.0  # Slower but area effect
	cell_lifespan = 5.0
	
	# Call parent setup
	super._ready()
	
	# Set sprite color/texture
	if sprite:
		sprite.modulate = Color.ORANGE

# Macrophages engulf multiple pathogens at once
func on_cell_hit_enemy(enemy: Node, damage_dealt: int):
	print("Macrophage engulfing pathogens!")
	
	var explosion_pos = enemy.global_position
	deal_splash_damage(explosion_pos)
	
	# Emit signal for main hit
	enemy_hit.emit(enemy, damage_dealt)

func deal_splash_damage(center_pos: Vector2):
	# Find all enemies within splash radius (macrophage engulfing area)
	var all_enemies = get_tree().get_nodes_in_group("enemies")
	
	for enemy in all_enemies:
		if is_instance_valid(enemy):
			var distance = enemy.global_position.distance_to(center_pos)
			if distance <= splash_radius:
				if enemy.has_method("take_damage"):
					enemy.take_damage(damage)
				
				print("Macrophage damaged pathogen for ", damage)
