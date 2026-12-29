extends RigidBody2D
 # xor. evil! continously shoots 4 laser beams and rotates with them.

var base
var go_vector
var inside = false
var killed = false

@export var rotationspeed: float
@export var direction = 1

func _ready() -> void:
	$sprite.play("open")
	gl.connect("die", reset)
	base = position
	

func _process(delta: float) -> void:
	detection()
	if gl.active == true:
		if killed == false:
			rotations(delta)
			if inside == true:
				if 0 <= gl.play_elevation and gl.play_elevation < 5:
					gl.emit_signal("kill")
		else:
			visible = false
			
func detection():
	if $detectors/detector1.is_colliding():
		$killers/killer1.target_position = to_local($detectors/detector1.get_collision_point())
	else:
		$killers/killer1.target_position = $detectors/detector1.target_position
	if $detectors/detector2.is_colliding():
		$killers/killer2.target_position = to_local($detectors/detector2.get_collision_point())
	else:
		$killers/killer2.target_position = $detectors/detector2.target_position
	if $detectors/detector3.is_colliding():
		$killers/killer3.target_position = to_local($detectors/detector3.get_collision_point())
	else:
		$killers/killer3.target_position = $detectors/detector3.target_position
	if $detectors/detector4.is_colliding():
		$killers/killer4.target_position = to_local($detectors/detector4.get_collision_point())
	else:
		$killers/killer4.target_position = $detectors/detector4.target_position
	
	$laser/laser1.set_point_position(1, $killers/killer1.target_position)
	$laser/laser2.set_point_position(1, $killers/killer2.target_position)
	$laser/laser3.set_point_position(1, $killers/killer3.target_position)
	$laser/laser4.set_point_position(1, $killers/killer4.target_position)

func rotations(delta):
	rotation += float(rotationspeed * delta * direction)

func reset():
	go_vector = position
	rotation = 0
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
