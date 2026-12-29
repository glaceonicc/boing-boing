extends RigidBody2D
 # xog. evil! shoots wide log lasers.

var base
var go_vector
var inside = false
var killed = false

@export var mecha = false

var l = load("res://elements/log.tscn")
#@onready var s = $spawn

func _ready() -> void:
	$sprite.play("closed")
	gl.connect("die", reset)
	base = position
	
	var t 
	t = gl.BPM / 4.0
	t = 60.0 / t
	
	shoot()
	
	$Timer.wait_time = t
	$Timer.start()

func _process(delta: float) -> void:
	if gl.active == true:
		$Timer.paused = false
		if killed == false:
			
			if inside == true:
				if 0 <= gl.play_elevation and gl.play_elevation < 5:
					gl.emit_signal("kill")
		else:
			visible = false
			
	else:
		$Timer.paused = true

func reset():
	go_vector = position
	linear_velocity = Vector2(0, 0)
	position = base
	killed = false
	visible = true

func _on_kill_area_entered(area: Area2D) -> void:
	if area.is_in_group("collect"):
		inside = true

func _on_kill_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		inside = false

func animation():
	$sprite.play("open")
	await get_tree().create_timer(0.5).timeout
	$sprite.play("closed")

func shoot():
	animation()
	if killed == false and gl.active == true:
		var logs = l.instantiate()
		logs.bullettype = "log"
		add_child(logs)

func _on_timer_timeout() -> void:
	shoot()
	$Timer.start()
