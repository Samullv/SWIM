extends ParallaxBackground

@export var MAX_SPEED := 400.0
@export var acceleration := 100.0
@export var BASE_SPEED := 50.0
@export var deceleration := 220.0 

var current_speed := 0.0
var is_boosting := false 

const FISH_FACTOR = 0.3
const BACK_FACTOR = 0.2
const SAND_FACTOR = 0.5
const ROCKS_FACTOR = 0.4
const ROCKS2_FACTOR = 0.5

@onready var paralax_fish: ParallaxLayer = $ParallaxFISHS
@onready var paralax_back: ParallaxLayer = $ParallaxBACK
@onready var paralax_sand: ParallaxLayer = $ParallaxSAND
@onready var paralax_rocks: ParallaxLayer = $ParallaxROCKS
@onready var paralax_rocks2: ParallaxLayer = $ParallaxROCKS2
@onready var swim_timer: Timer = $SwimTimer

func _ready():
	if not swim_timer.timeout.is_connected(_on_swim_timer_timeout):
		swim_timer.timeout.connect(_on_swim_timer_timeout)

func _process(delta):
	# 1. Movimento Base Constante
	var base_movement = BASE_SPEED * delta
	paralax_fish.motion_offset.x -= base_movement * FISH_FACTOR
	paralax_back.motion_offset.x -= base_movement * BACK_FACTOR
	
	# 2. Checa o StateManager (Corrigido para == e reset de estado)
	if Statemanager.estado == true:
		if not is_boosting:
			is_boosting = true
			swim_timer.start()
		# IMPORTANTE: Se o player já processou o pulo, 
		# precisamos avisar o StateManager para voltar ao normal
		# senão o timer vai ficar resetando infinitamente.
		Statemanager.estado = false 
		
	# 3. Lógica de Velocidade (Boost)
	if is_boosting:
		current_speed += acceleration * delta
		current_speed = min(current_speed, MAX_SPEED)
	else:
		current_speed -= deceleration * delta
		current_speed = max(current_speed, 0.0)

	# 4. Movimento Extra (Parallax)
	var extra_movement = current_speed * delta
	
	paralax_fish.motion_offset.x -= extra_movement * FISH_FACTOR
	paralax_back.motion_offset.x -= extra_movement * BACK_FACTOR
	paralax_sand.motion_offset.x -= extra_movement * SAND_FACTOR
	paralax_rocks.motion_offset.x -= extra_movement * ROCKS_FACTOR
	paralax_rocks2.motion_offset.x -= extra_movement * ROCKS2_FACTOR

func _on_swim_timer_timeout():
	is_boosting = false
