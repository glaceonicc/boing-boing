extends StaticBody2D

var enter = false
var past = false
var cynober = false

func _ready() -> void:
	gl.connect("die", reset)

func reset():
	enter = false
	past = false
	cynober = false

func _on_enter_area_entered(area: Area2D) -> void:
	if area.is_in_group("collect"):
		enter = true
		cynober = false
func _on_enter_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		enter = false
func _on_exit_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		if enter == false and cynober == false or enter == false and cynober == true and past == false:
			cynober = true
			$AnimationPlayer.play("rotating")
func _on_past_area_entered(area: Area2D) -> void:
	if area.is_in_group("collect"):
		past = true
func _on_past_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		past = false
		
