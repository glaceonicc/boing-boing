extends Node2D

@export var speed: float
@export var direction: float


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if gl.hitstop == false:
		rotation += float(speed * delta * direction)
