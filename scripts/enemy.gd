extends RigidBody2D
 # enemy

var sight = false
var base
var go_vector
var ground = 0
var inside = false
var killed = false
var move = false
var resets = false
var deatahs = false

var vel_y = 0
var gravity = 10
var elevation = 0

@export var speed: int #
@export var points: int
@export var hitstoptime = 0.1

@export var flying: bool # if falls off ground
@export var bounce: bool # if you can bounce from it
@export var killable: bool # killable
@export var kill: bool # if kills you
@export var lockID: int # assigning it to enemy lock!

@export var movement: String # chase, avoid, none
@export var bullet: String # yorb, sen thing, xog
@export var enemycode: String #sen, xos, xor 
@export var aims: bool #if aims (for yorb/xog)
@export var rotation_range = 2.0 # sen's range
@export var rotation_speed = 2.5 #sen bullet rotation speed
@export var rotation_direction = 1 # right -1 left (sen)
@export var bullet_count = 3



func _ready() -> void:
	if lockID != 0:
		gl.enemylockkills.get(lockID)["enemycount"] += 1
	$sprite.play("idle")
	gl.connect("die", reset)
	base = position

func _process(delta: float) -> void:
	if gl.active == true: # if game is playing
		if killed == false: # if alive
			resets = false
			if inside == true: # if touching player
				if killable == true: # script for killable
					if gl.play_elevation > 5 and gl.play_elevation < 12 and gl.hitstop == false:
						death(true)
				elif bounce == true: # bounce
					if gl.play_elevation > 5 and gl.play_elevation < 12 and gl.hitstop == false:
						death(false)
						if gl.can_bounce == true or gl.hitstopjump == true:
							
							gl.emit_signal("high_boing", killable)
							gl.hitstopjump = false
						else:
							gl.emit_signal("boing", killable)
							
				if 0 <= gl.play_elevation and gl.play_elevation < 5 and kill == true and elevation > -1:
					gl.emit_signal("kill")
					inside = false
				# end of if inside == true
			
			if flying == false and ground < 1:
				vel_y -= gravity * delta
			
			
			if sight == true:
				if flying == false and ground >= 1:
					move = true
				elif flying == true:
					move = true
				else:
					move = false
			else:
				move = false
			
			if move == true and gl.hitstop == false:
				if movement == "chase":
					go_vector = gl.play_pos - position
					linear_velocity = go_vector.normalized() * speed * delta
				if movement == "avoid":
					go_vector = gl.play_pos - position
					linear_velocity = - go_vector.normalized() * speed * delta
			else:
				linear_velocity = Vector2(0, 0)
			
			if sight == true:
				$sprite.play("walking")
			else:
				$sprite.play("idle")
			
			elevation = floor(elevation + vel_y)
			if elevation >= 0:
				z_index = 5
			else:
				z_index = -10
			
			if elevation < -300:
				if killed == false and gl.active == true:
					visible = false
					gl.epoints += points
					gl.kcc += 1
					killed = true
					go_vector = base
					linear_velocity = Vector2(0, 0)
					position = base
					vel_y = 0
					elevation = 0
				
		else: # if killed == true
			vel_y = 0
			elevation = 0
			linear_velocity = Vector2(0, 0)
			
		$sprite.position.y = - elevation
		
	else: # if gl.active == false
		move = false
		$sprite.play("idle")
		vel_y = 0
		z_index = 5
		linear_velocity = Vector2(0, 0)
		elevation = 0


func _on_sight_area_entered(area: Area2D) -> void:
	if area.is_in_group("collect"):
		sight = true

func _on_sight_area_exited(area: Area2D) -> void:
	if area.is_in_group("collect"):
		sight = false

func reset():
	resets = true
	$animate.stop()
	go_vector = base
	linear_velocity = Vector2(0, 0)
	position = base
	vel_y = 0
	elevation = 0
	z_index = 5
	killed = false
	deatahs = false
	$animate.play("appear")
	visible = true

func _on_kill_area_entered(area: Area2D) -> void:
	if area.is_in_group("ground"):
		ground += 1
	if area.is_in_group("collect"):
		inside = true

func _on_kill_area_exited(area: Area2D) -> void:
	if area.is_in_group("ground"):
		ground -= 1
	if area.is_in_group("collect"):
		inside = false

func death(yes):
	deatahs = true
	gl.hitstop = true
	if lockID != 0:
		gl.enemylockkills.get(lockID)["enemykilled"] += 1
	var a = $sprite.get_modulate()
	$sprite.set_modulate(Color(100.0, 100.0, 100.0))
	$sprite.play("die")
	
	await get_tree().create_timer(hitstoptime).timeout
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
		killed = true
		$sprite.play("die")
		$animate.play("dissapear")
		await $animate.animation_finished
		if killed == true:
			visible = false
		$animate.play("RESET")
	
