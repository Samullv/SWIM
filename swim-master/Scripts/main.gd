extends Node2D

@onready var anim = $transition
func _ready():
	anim.play("fade_in")
