extends Node2D

var attacksight = false
var shootwait = false

var yorbanana = load("res://elements/bullet.tscn") # yorb's stupid projectile

func _process(delta: float) -> void:
	if gl.active == true:
		if $"..".killed == false:
			if attacksight == true and shootwait == false:
				shootwait = true
				shoot()

func shoot():
	$thethingthatshoots.rotation = get_angle_to(gl.play_pos)
	var bullet = yorbanana.instantiate()
	bullet.rotation = get_angle_to(gl.play_pos)
	bullet.bullettype = "banana"
	add_child(bullet)
	$shootimer.start()

func _on_attacksight_area_entered(area: Area2D) -> void:
	if area.is_in_group("collect"):
		attacksight = true

func _on_attacksight_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		attacksight = false

func _on_shootimer_timeout() -> void:
	shootwait = false
