extends RigidBody2D
 # snaky! pew pew...

var inside = false
var resets = false
var deatahs = false
var sight = false
var aiming = false
var shooting = false
var stage = 0 #animationes
# 1 - rumble
# 2 - popping
# 3 - hiding
# 4 - aiming
# 5 - shoot
var aimpoint: Vector2
var collided = false

var state = "closed"
# closed - not active.
# open - killable, kill, laser and that stuff

@export var points: int
@export var hitstoptime = 0.1

@export var bounce := true
@export var killable := false # killable
@export var kill := false # if kills you
@export var spikes := false # if you can kill it

@export var lockID: int

@export var ID := 0

func _ready() -> void:
	gl.connect("die", reset)
	if lockID != 0:
		if ID not in gl.snakysinlock:
			gl.snakysinlock.append(ID)
			gl.enemylockkills.get(lockID)["enemycount"] += 1
	$sprite.play("closed")
	$shoot/aimer.visible = false
	$shoot/laserer.visible = false
	

func killed():
	if ID not in gl.snakykilled:
		return false
	else:
		return true
	

func _process(delta: float) -> void:
	if gl.active == true: # if game is playing
		if !killed(): # if alive
			resets = false
			spriteupdate()
			if $shoot/killlaser.is_colliding() == true:
				print("wowa")
			if sight == true and ID not in gl.snakyopen:
				gl.snakyopen.append(ID)
				popout()
			if state == "open":
				idle()
			if aiming == true:
				$shoot/laser.look_at(gl.play_pos)
			
			if inside == true: # if touching player
				if killable == true: # script for killable
					if gl.play_elevation > 5 and gl.play_elevation < 12 and gl.hitstop == false and spikes == false:
						death(true)
						if gl.can_bounce == true or gl.hitstopjump == true:
							gl.emit_signal("high_boing", killable)
							gl.hitstopjump = false
						else:
							gl.emit_signal("boing", killable)
					if gl.play_elevation > 5 and gl.play_elevation < 12 and gl.hitstop == false and spikes == true:
						gl.emit_signal("kill")
						inside = false
				if 0 <= gl.play_elevation and gl.play_elevation < 5 and kill == true:
					gl.emit_signal("kill")
					inside = false
				# end of if inside == true
		else: # if killed == true
			pass
	else: # if gl.active == false
		z_index = 5

func popout():
	stage = 1
	await get_tree().create_timer(1.75).timeout
	stage = 2
	await get_tree().create_timer(0.15).timeout
	if inside == true and (gl.play_elevation >= 0 and gl.play_elevation < 6):
		gl.emit_signal("high_boing", false)
	await get_tree().create_timer(0.15).timeout
	if inside == true and (gl.play_elevation >= 0 and gl.play_elevation < 6):
		gl.emit_signal("high_boing", false)
	stage = 0
	killable = true
	kill = true
	state = "open"

func hideback():
	stage = 3
	await get_tree().create_timer(0.15).timeout
	stage = 0
	killable = false
	kill = false
	state = "closed"
	gl.snakyopen.erase(ID)

func idle():
	if !killed() and gl.active == true:
		state = "idle"
		await get_tree().create_timer(0.5).timeout
		if !killed() and gl.active == true:
			if sight == false:
				hideback()
			elif killed() == false and sight == true:
				aim()
		else:
			reset()
	else:
		reset()

func aim():
	if !killed() and gl.active == true and state == "idle":
		aiming = true
		stage = 4
		await get_tree().create_timer(1.0).timeout
		aiming = false
		if $shoot/laser.is_colliding():
			aimpoint = to_local($shoot/laser.get_collision_point()) + Vector2(0.0, 7.0)
			$shoot/killlaser.rotation = 0
			collided = true
		else:
			aimpoint = gl.play_pos
			collided = false
		await get_tree().create_timer(0.5).timeout
		if !killed() and gl.active == true:
			stage = 5
			shoot()
		else:
			reset()
	else:
		reset()

func shoot():
	if !killed() and gl.active == true and state == "idle":
		if collided == true:
			$shoot/killlaser.target_position = aimpoint
		else:
			$shoot/killlaser.target_position = Vector2(150.0, 0.0)
			$shoot/killlaser.look_at(aimpoint)
		shooting = true
		$shoot/killlaser.enabled = true
		$shoot/killlaser.force_raycast_update()
		await get_tree().create_timer(0.5).timeout
		$shoot/killlaser.enabled = false
		shooting = false
		$shoot/killlaser.force_raycast_update()
		idle()
	else:
		reset()

func reset():
	resets = true
	aiming = false
	collided = false
	deatahs = false
	state = "closed"
	stage = 0
	resetthelaserbro()
	sight = false
	kill = false
	killable = false

func _on_kill_area_entered(area: Area2D) -> void:
	if area.is_in_group("collect"):
		inside = true
func _on_kill_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		inside = false
func _on_sight_area_entered(area: Area2D) -> void:
	if area.is_in_group("collect"):
		sight = true
func _on_sight_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		sight = false

func death(yes):
	deatahs = true
	gl.hitstop = true
	resetthelaserbro()
	if lockID != 0:
		gl.enemylockkills.get(lockID)["enemykilled"] += 1
	state = "closed"
	var a = $sprite.get_modulate()
	$sprite.set_modulate(Color(100.0, 100.0, 100.0))
	$sprite.play("die")
	
	await get_tree().create_timer(hitstoptime).timeout
	resetthelaserbro()
	if resets == true:
		$sprite.set_modulate(a)
		resets = false
		deatahs = false
		return
	
	$sprite.set_modulate(a)
	
	gl.hitstop = false
	if gl.can_bounce == true or gl.can_jump == true or gl.hitstopjump == true:
		gl.emit_signal("high_boing", killable)
	else:
		gl.emit_signal("boing", killable)
	
	gl.hitstopjump = false
	deatahs = false
	if yes == true:
		gl.epoints+= points
		gl.kcc += 1
		gl.snakykilled.append(ID)
		$sprite.play("die")
		resetthelaserbro()
		await get_tree().create_timer(0.5).timeout
		resetthelaserbro()
		$sprite.play("closed")
		$animate.play("RESET")

func spriteupdate():
	if !killed():
		if stage == 1:
			$sprite.play("rumble")
		elif stage == 2:
			$sprite.play("popping")
		elif stage == 3:
			$sprite.play("hiding")
		elif stage == 4:
			$sprite.play("aiming")
			$shoot/aimer.visible = true
			$shoot/laserer.visible = false
		elif stage == 5:
			$sprite.play("shoot")
			$shoot/aimer.visible = false
			$shoot/laserer.visible = true
		else:
			if state == "closed":
				$sprite.play("closed")
				$shoot/aimer.visible = false
				$shoot/laserer.visible = false
			elif state == "idle":
				$sprite.play("idle")
				$shoot/laserer.visible = false
		if aiming == true:
			if $shoot/laser.is_colliding() == true:
				$shoot/aimer.rotation = 0
				$shoot/aimer.set_point_position(1, to_local($shoot/laser.get_collision_point()))
			else:
				$shoot/aimer.set_point_position(1, Vector2(150.0, 0.0))
				$shoot/aimer.look_at(gl.play_pos)
		if shooting == true:
			if collided == true:
				$shoot/laserer.rotation = 0
				$shoot/laserer.set_point_position(1, aimpoint)
			else:
				$shoot/laserer.set_point_position(1, Vector2(150.0, 0.0))
				$shoot/laserer.look_at(aimpoint)
	else:
		$sprite.play("closed")
		$shoot/aimer.visible = false
		$shoot/laserer.visible = false

func resetthelaserbro():
	$shoot/aimer.visible = false
	$shoot/laserer.visible = false
	$shoot/killlaser.enabled = false
	$shoot/killlaser.force_raycast_update()
