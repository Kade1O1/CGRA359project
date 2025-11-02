extends Node2D

enum direction {NORTH, EAST, SOUTH, WEST}

@onready var sprite: Sprite2D = $Sprite2D

var straight = preload("res://Sprites/Blood_Vessels/bloodvessel_straight_h.png")
var corner = preload("res://Sprites/Blood_Vessels/bloodvessel_corner_tl.png")
var tJunction = preload("res://Sprites/Blood_Vessels/bloodvessel_tjunction.png")
var cross = preload("res://Sprites/Blood_Vessels/bloodvessel_cross.png")

func _ready():
	# Get the sprite child
	sprite = get_node("Sprite2D")
	if not sprite:
		push_error("Sprite2D not found in BloodVesselSegment!")

func set_sprite(start, end):
	# Get sprite if not set yet
	if not sprite:
		sprite = get_node_or_null("Sprite2D")
	
	# Safety check
	if not sprite:
		push_error("Sprite is null in BloodVesselSegment!")
		return
	
	# Reset rotation first
	sprite.rotation_degrees = 0
	
	# Same direction = straight piece
	if start == end:
		sprite.texture = straight
		if start == direction.NORTH or start == direction.SOUTH:
			sprite.rotation_degrees = 90
		return
	
	# Different directions = corner piece
	if start == direction.NORTH:
		if end == direction.EAST:
			sprite.texture = corner
			sprite.rotation_degrees = 180
		elif end == direction.WEST:
			sprite.texture = corner
	
	elif start == direction.EAST:
		if end == direction.NORTH:
			sprite.texture = corner
		elif end == direction.SOUTH:
			sprite.texture = corner
			sprite.rotation_degrees = 270
	
	elif start == direction.SOUTH:
		if end == direction.EAST:
			sprite.texture = corner
			sprite.rotation_degrees = 90
		elif end == direction.WEST:
			sprite.texture = corner
			sprite.rotation_degrees = 270
	
	elif start == direction.WEST:
		if end == direction.NORTH:
			sprite.texture = corner
		elif end == direction.SOUTH:
			sprite.texture = corner
			sprite.rotation_degrees = 270
