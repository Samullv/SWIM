extends CharacterBody2D

const ESP_IP_ADDRESS = "192.168.137.5" 
const WS_PORT = 81 

var WS_URL = "ws://%s:%d" % [ESP_IP_ADDRESS, WS_PORT]
var peer = WebSocketPeer.new()

@export var gravity := 800.0
@export var jump_force := -350.0

@onready var anim = $AnimatedSprite2D
@onready var swim_timer: Timer = $SwimTempo
@onready var swimsound = $SwimSound

var is_swimming := false 

func _ready():
	if not swim_timer.timeout.is_connected(_on_swim_timer_timeout):
		swim_timer.timeout.connect(_on_swim_timer_timeout)
	
	print("Conectando ao ESP32: ", WS_URL)
	peer.connect_to_url(WS_URL)

func _process(_delta):
	peer.poll()
	var state = peer.get_ready_state()
	
	if state == WebSocketPeer.STATE_OPEN:
		while peer.get_available_packet_count() > 0:
			var packet = peer.get_packet()
			var message = packet.get_string_from_utf8().strip_edges()
			_handle_esp_message(message)
	
	if Input.is_action_just_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_start_swimming()

func _handle_esp_message(message: String):
	match message:
		"START_RUN":
			Statemanager.estado = true
			_start_swimming()
		"STOP_RUN":
			# Opcional: descomente a linha abaixo se quiser que o sensor pare o boost na hora
			# _on_swim_timer_timeout()
			pass

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0
	
	velocity.x = 0 
	
	if is_swimming:
		anim.play("swim")
	else:
		anim.play("idle")
		
	move_and_slide()

func _start_swimming():
	if not is_swimming:
		is_swimming = true
		velocity.y = jump_force
		
		if swimsound: 
			swimsound.play()
		
		# ACIONA A GLOBAL
		if has_node("/root/StateManager"):
			Statemanager.is_boost_requested = true
			
		swim_timer.start()

func _on_swim_timer_timeout():
	is_swimming = false
	# DESLIGA A GLOBAL
	if has_node("/root/StateManager"):
		Statemanager.is_boost_requested = false
func is_idle() -> bool:
	return not is_swimming
