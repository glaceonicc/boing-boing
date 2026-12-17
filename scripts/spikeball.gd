extends Area2D
 # spikeball
var inside = false

func _process(delta: float) -> void:
	if gl.active == true:
		if 0 <= gl.play_elevation and gl.play_elevation < 4 and inside == true:
			gl.emit_signal("kill")
			inside = false

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("collect"):
		inside = true


func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		inside = false
