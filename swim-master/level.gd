extends ParallaxBackground

@export var MAX_SPEED := 400.0
@export var acceleration := 30.0

var current_speed := 0.0 

const SAND_FACTOR = 0.5   
const ROCKS_FACTOR = 0.7  
const ROCKS2_FACTOR = 0.5 


@onready var paralax_sand: ParallaxLayer = $ParallaxSAND
@onready var paralax_rocks: ParallaxLayer = $ParallaxROCKS
@onready var paralax_rocks2: ParallaxLayer = $ParallaxROCKS2

func _process(delta):
	if Input.is_action_pressed("jump"):

		current_speed += acceleration * delta
		current_speed = min(current_speed, MAX_SPEED)
		
		var movement = current_speed * delta
		
		paralax_sand.motion_offset.x -= movement * SAND_FACTOR
		paralax_rocks.motion_offset.x -= movement * ROCKS_FACTOR
		paralax_rocks2.motion_offset.x -= movement * ROCKS2_FACTOR
		
	else:
		current_speed = 0.0
