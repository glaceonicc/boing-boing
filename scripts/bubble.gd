extends Area2D
#bubel
var popped = false
var inside = false

func _ready() -> void:
	visible = true
	$sprite.play("default")
	gl.connect("die", reset)

func _process(delta: float) -> void:
	if gl.active == true:
		if popped == false:
			if inside == true and gl.play_elevation >= 0 and gl.play_elevation < 12 and gl.hitstop == false:
				pop()
	else:
		$sprite.play("default")
		popped = false
		$back.stop()
		$timer.stop()
		visible = true

func pop():
	gl.hitstop = true
	
	var a = $sprite.get_modulate()
	$sprite.set_modulate(Color(100.0, 100.0, 100.0))
	await get_tree().create_timer(0.1).timeout
	$sprite.set_modulate(a)
	
	gl.hitstop = false
	
	if gl.can_bounce == true or gl.hitstopjump == true:
		gl.emit_signal("high_boing", false)
	else:
		gl.emit_signal("boing", false)
	gl.hitstopjump = false
	$sprite.play("pop")
	$timer.start()
	popped = true


func _on_timer_timeout() -> void:
	if gl.active == true:
		visible = false
		$hitbox.set_deferred("disabled", true)
		$back.start()

func _on_back_timeout() -> void:
	$hitbox.set_deferred("disabled", false)
	popped = false
	visible = true
	$sprite.play("default")


func reset():
	$back.stop()
	$timer.stop()
	$hitbox.set_deferred("disabled", false)
	popped = false
	$sprite.play("default")

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("collect"):
		inside = true
func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		inside = false
