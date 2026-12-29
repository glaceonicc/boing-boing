extends Camera2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	gl.connect("die", reset)
	gl.connect("win", win)
 # FIX OMG
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var tmpy
	if gl.cameraystop == false or gl.cameraystop == true and position.y > gl.temporarymax_y:
		tmpy = false
	else:
		tmpy = true
	if position.y > gl.play_y + 10 and position.y > gl.max_y and tmpy == false and gl.active == true:
		var cynober = position.y - gl.play_y + 10
		cynober *= 6
		position.y =  move_toward(position.y, gl.play_y - 10, cynober*delta)
	if gl.active == false:
		if gl.checkpointnew == true:
			position.y = (gl.checkpointxy.y - 10)
		else: 
			position.y = 0
	
	$timer/time.text = str(gl.time)
	$points/amount.text = str(gl.points)
	if gl.star1 == true:
		$"stars/1".play("yes")
	else:
		$"stars/1".play("no")
	if gl.star2 == true:
		$"stars/2".play("yes")
	else:
		$"stars/2".play("no")
	if gl.star3 == true:
		$"stars/3".play("yes")
	else:
		$"stars/3".play("no")
	$levelinfo/name.text = gl.lvlname

func reset():
	if gl.checkpointnew == true:
		position.y = (gl.checkpointxy.y - 10)
	else: 
		position.y = 0

func win():
	var winscene = load("res://winscreen.tscn")
	var wins = winscene.instantiate()
	wins.position = Vector2(-144.0,-81.0)
	add_child(wins)
	gl.pause = true
