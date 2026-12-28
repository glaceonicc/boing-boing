extends Area2D

@export var type = 1
var inside = false
var revealed = false
var collected = false

func _ready() -> void:
	visible = false
	gl.connect("die", reset)

func _process(delta: float) -> void:
	if gl.play_elevation < 15 and inside == true and gl.play_elevation >= 0 and collected == false and revealed == true:
		if type == 1:
			gl.cpoints += 10
			gl.ccc += 1
		if type == 2:
			gl.cpoints += 50
			gl.ccc += 1
		if type == 3:
			gl.cpoints += 100
			gl.ccc += 1
		if type == 4:
			gl.star1 = true
			gl.spoints += 1000
		if type == 5:
			gl.star2 = true
			gl.spoints += 1000
		if type == 6:
			gl.star3 = true
			gl.spoints += 1000
		if type == 7:
			gl.time += 10
		collected = true
		gl.begone.append(name)
	elif collected == true:
		visible = false


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("collect"):
		inside = true


func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		inside = false
		revealed = true
		visible = true

func reset():
	inside = false
	if revealed == true:
		revealed = false
		visible = false
	if collected == true:
		if name not in gl.Cbegone:
			collected = false
			visible = true
