extends Area2D

@export var Y: float
@export var off = false

func _ready() -> void:
	$icon.visible = false
	$icon.global_scale = Vector2(1,1)




func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("collect"):
		if off == true:
			gl.cameraystop = false
			gl.temporarymax_y = 0.0
		else:
			gl.cameraystop = true
			gl.temporarymax_y = Y


func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		gl.cameraystop = false
		gl.temporarymax_y = 0.0
