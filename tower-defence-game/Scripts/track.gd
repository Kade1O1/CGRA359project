extends Node2D

# Screen Size (1152, 648)  Track Size (1000, 600)
var path_points = [
	Vector2(0, 300),     
	Vector2(200, 300),   
	Vector2(200, 150),    
	Vector2(400, 150),    
	Vector2(400, 450),    
	Vector2(600, 450),    
	Vector2(600, 100),    
	Vector2(900, 100)
]




var track_width = 25
enum direction { NORTH, EAST, SOUTH, WEST}
var blood_vessel = preload("res://Scenes/blood_vessel.tscn")

func _ready():
	pass

func _draw():
	# Draw track path
	draw_track_segments()
	draw_start_end_markers()

func draw_track_segments():
	var tile_size = 50
	
	for i in range(path_points.size() - 1):
		var start_pos = path_points[i]
		var end_pos = path_points[i + 1]
		
		# Determine direction for this segment
		var segment_dir = get_direction(start_pos, end_pos)
		print(segment_dir)
		var add_vector: Vector2
		
		# Set movement vector based on direction
		if segment_dir == direction.EAST:
			add_vector = Vector2(tile_size, 0)
		elif segment_dir == direction.WEST:
			add_vector = Vector2(-tile_size, 0)
		elif segment_dir == direction.SOUTH:
			add_vector = Vector2(0, tile_size)
		elif segment_dir == direction.NORTH:
			add_vector = Vector2(0, -tile_size)
		
		# Calculate how many tiles we need for this segment
		var distance = start_pos.distance_to(end_pos)
		var num_tiles = int(distance / tile_size)
		
		# Get previous direction for corner detection
		var prev_dir = segment_dir
		if i > 0:
			prev_dir = get_direction(path_points[i - 1], path_points[i])
		
		# Place tiles along the segment
		for j in range(num_tiles):
			var pos = start_pos + (add_vector * j)
			
			var segment = blood_vessel.instantiate()
			segment.position = pos
			
			# First tile might be a corner
			if j == 0 and i > 0 and prev_dir != segment_dir:
				# This is a corner tile
				segment.set_sprite(prev_dir, segment_dir)
			else:
				# This is a straight tile
				segment.set_sprite(segment_dir, segment_dir)
			
			add_child(segment)

func get_direction(from_pos: Vector2, to_pos: Vector2) -> int:
	var delta = to_pos - from_pos
	
	if abs(delta.x) > abs(delta.y):
		# Horizontal movement
		return direction.EAST if delta.x > 0 else direction.WEST
	else:
		# Vertical movement
		return direction.SOUTH if delta.y > 0 else direction.NORTH

	"""@warning_ignore("integer_division")
	var add_length = track_width / 2
	
	# Draw path segments
	for i in range(path_points.size() - 1):
		
		var start_pos = path_points[i]
		var end_pos = path_points[i + 1]
		if(abs(path_points[i][0] - path_points[i + 1][0]) > abs(path_points[i][1] - path_points[i + 1][1])):
			if(start_pos[0] < end_pos[0]):
				start_pos[0] -= add_length
				end_pos[0] += add_length
			else:
				start_pos[0] += add_length
				end_pos[0] -= add_length
		else:
			if(start_pos[1] < end_pos[1]):
				start_pos[1] -= add_length
				end_pos[1] += add_length
			else:
				start_pos[1] += add_length
				end_pos[1] -= add_length
		
		# Draw track background (dirt)
		draw_line(start_pos, end_pos, Color(0.4, 0.25, 0.1), track_width)
		# Draw track borders
		draw_line(start_pos, end_pos, Color(0.3, 0.2, 0.05), track_width + 4) """

func draw_start_end_markers():
	# Draw start marker (green)
	draw_circle(path_points[0], 15, Color.GREEN)
	draw_circle(path_points[0], 12, Color.LIME_GREEN)
	
	# Draw end marker (red)
	draw_circle(path_points[-1], 15, Color.RED)
	draw_circle(path_points[-1], 12, Color.ORANGE_RED)

# Get the path for enemies to follow
func get_waypoints() -> Array:
	return path_points

# Get position along path (0.0 to 1.0)
func get_position_on_path(progress: float) -> Vector2:
	if progress <= 0.0:
		return path_points[0]
	if progress >= 1.0:
		return path_points[-1]
	
	var total_distance = get_total_path_distance()
	var target_distance = progress * total_distance
	var current_distance = 0.0
	
	for i in range(path_points.size() - 1):
		var segment_distance = path_points[i].distance_to(path_points[i + 1])
		
		if current_distance + segment_distance >= target_distance:
			var segment_progress = (target_distance - current_distance) / segment_distance
			return path_points[i].lerp(path_points[i + 1], segment_progress)
		
		current_distance += segment_distance
	
	return path_points[-1]

# Get total distance of the entire path
func get_total_path_distance() -> float:
	var total = 0.0
	for i in range(path_points.size() - 1):
		total += path_points[i].distance_to(path_points[i + 1])
	return total

# Check if a position is on the track (for tower placement)
func is_position_on_track(pos: Vector2) -> bool:
	for i in range(path_points.size() - 1):
		var start_pos = path_points[i]
		var end_pos = path_points[i + 1]
		
		var distance_to_line = distance_point_to_line(pos, start_pos, end_pos)
		if distance_to_line <= track_width / 2.0:
			return true
	
	return false

# Helper function to calculate distance from point to line segment
func distance_point_to_line(point: Vector2, line_start: Vector2, line_end: Vector2) -> float:
	var line_vec = line_end - line_start
	var point_vec = point - line_start
	var line_len = line_vec.length()
	
	if line_len == 0:
		return point_vec.length()
	
	var t = max(0, min(1, point_vec.dot(line_vec) / (line_len * line_len)))
	var projection = line_start + t * line_vec
	return point.distance_to(projection)
