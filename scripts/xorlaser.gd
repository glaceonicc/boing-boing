extends RayCast2D

func _process(delta: float) -> void:
	if is_colliding() and gl.play_elevation < 2 and gl.active == true:
		gl.emit_signal("kill")
