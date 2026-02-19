extends CharacterBody2D

@export var speed = 50.0 # Velocidade de AVANÇO (Caça)
@export var recuo_rate = 0.5 # Força do recuo (Recua a 50% da velocidade de ataque)
@export var lerp_rate = 0.1 # Suavidade do movimento (Para o freio e recuo)
@export var recuo_position: Vector2 = Vector2(-124, 189) # Posição de RETORNO FIXA
@export var parada_distancia = 5.0 # Distância para parar completamente no ponto de recuo
@onready var anim = $AnimatedSprite2D
@onready var bite = $Mordida
var player = null          # Referência ao nó do Player

func _ready():
	# Garante que a busca pelo Player ocorra após todos os nós estarem prontos.
	call_deferred("find_player")
	

func find_player():
	# Procura o nó do Player no grupo "player"
	var players_in_scene = get_tree().get_nodes_in_group("player")
	
	if players_in_scene.size() > 0:
		player = players_in_scene[0]

# Usamos '_delta' para evitar o aviso de parâmetro não utilizado
func _physics_process(_delta):
	# Checagem de segurança
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return
		
	if anim:
		anim.play("nado")
	# 1. VERIFICAÇÃO PRINCIPAL: Player está 'idle'? (Chama a função is_idle() do Player)
	if player.is_idle():
		# --- AÇÃO: AVANÇAR (CAÇAR) ---
		
		# Calcular a direção para o Player
		var direction_to_player = (player.global_position - global_position).normalized()
		velocity = direction_to_player * speed
		
		var collision = move_and_slide()
		
		for i in range(get_slide_collision_count()):
			var collision_data = get_slide_collision(i)
			if collision_data.get_collider() == player:
				bite.play()
				print("COLISÃO FATAL: Jogo Fechando...")
				get_tree().change_scene_to_file("res://Scenes/game_over.tscn") 
				return # Sai da função para evitar processamento desnecessário
		move_and_slide()

	else:
		# --- AÇÃO: RECUAR GRADUALMENTE PARA A POSIÇÃO FIXA ---
		
		# 1. Se já estiver muito perto do ponto de recuo, pare completamente.
		if global_position.distance_to(recuo_position) < parada_distancia:
			velocity = Vector2.ZERO
			move_and_slide()
			return
			
		# 2. Calcular a direção para a posição fixa de recuo
		var direction_to_recuo = (recuo_position - global_position).normalized()
		
		# 3. Definir a velocidade alvo: Mover em direção à posição de recuo com recuo_rate
		var target_velocity = direction_to_recuo * speed * recuo_rate

		# 4. INTERPOLAÇÃO (LERP): Suaviza a transição da velocidade de ataque para a de recuo.
		velocity = velocity.lerp(target_velocity, lerp_rate)
			 
		move_and_slide()
