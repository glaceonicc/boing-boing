extends CharacterBody2D

# boing boing. the protagonist. he can bounce. bounce. (boing boing)

# omg this is going to be painful

# so i need to code my own gravity is_on_floor and jumping system thing because its gonna be a topdown game
# flowerrrr

var SPEED = 600.0 # the thing to multiply the velocity things by
var MAXSPEED = 125.0
var JUMP_VELOCITY = 4.0 # like how high you jump i guess??

var elevation := 0.0 # simulates position.y kinda i think. like position.y is now z and this is the y instead.
var vel_y := 0.0 # velocity.y. but like. i made it.
var ground: int # how many ground tiles are you on
var gravity = 10 #heheha i made gravity im newton
var bounce = false # checks if you're in a bouncer
var spike: int # how many spike tiles are you on
var bufferingthing = false
var boings = 0 # for floring bounce
var groundjumpthing = true # i am going kind of insane
var coyote = false # coyote jump
var wowa = false # coyote jump 2

var flicker = true # handles the flickering of blinkblocks
var cycle = 1 # handles spike cycle

var checkpoint_x
var checkpoint_y

var active = false # if you started playing (press space to start)

@export var startpos_x = 0
@export var startpos_y = 64
@export var max_y = -10000
@export var time1 = 0 # slowest
@export var time2 = 0
@export var time3 = 0 # fastest
@export var BPM = 200

@export var levelname: String

# how many points in this level do you need to get to get the golden and chroma flowers:
@export var flowerbar1: int
@export var flowerbar2: int
@export var flowerbar3: int
@export var chromabar: int

#
@export var collectablecount: int
@export var killcount: int


func _ready() -> void:
	if gl.checkpointxy != Vector2(1000.0, 0.0):
		position = gl.checkpointxy
	else:
		position.x = startpos_x
		position.y = startpos_y
	gl.checkpointnew = false
	gl.t1 = time1
	gl.t2 = time2
	gl.t3 = time3
	gl.max_y = max_y
	gl.BPM = BPM
	gl.points = 0
	gl.combo = 0
	gl.plus_combo = 0
	
	gl.a1 = flowerbar1
	gl.a2 = flowerbar2
	gl.a3 = flowerbar3
	gl.a4 = chromabar
	
	gl.cc = collectablecount
	gl.kc = killcount
	
	if tracks.current_world_scene == "":
		gl.testing = true
	
	gl.connect("kill", die)
	gl.connect("boing", boing)
	gl.connect("high_boing", high_boing)
	
	blockflicker()
	spikecycle()
	
	$sprite.play("sprout")
	$shadow.visible = false
	$timer.paused = true
	$timer.start()
	DisplayServer.window_set_title("PRESS SPACE TO START")
	

func _physics_process(delta: float) -> void:
	if gl.pause == false:
		groundcheck()
		jumpinput()
		globalupdates()
		if gl.hitstop == false:
			if active == true:
				control(delta)
				jumping(delta)
				$timer.paused = false
				if elevation == 0 and spike >= 1:
					die()
				
				elevation = floor(elevation + vel_y)
				$sprite.position.y = - elevation
				
				if ground >= 1 and elevation >= 0 or bounce == true and elevation >= 0 or spike >= 1 and elevation >= 0:
					$shadow.visible = true
				else:
					$shadow.visible = false
				
				if elevation >= 0:
					$dot.visible = true
					z_index = 6
				else:
					$dot.visible = false
					z_index = -10
				if elevation <= -300:
					die()
				
				move_and_slide()
			
			else:
				$timer.paused = true
				z_index = 6
				$shadow.visible = false
				$dot.visible = false
				if gl.can_jump == true:
					$sprite.play("down")
					$dot.visible = true
					$shadow.visible = true
					DisplayServer.window_set_title(levelname)
					move_and_slide()
					vel_y = 1.0
					active = true
		
	if gl.hitstop == true:
		$flickertimer.paused = true
		$spiketimer.paused = true
		$inputbuffering.paused = true
	else:
		$flickertimer.paused = false
		$spiketimer.paused = false
		$inputbuffering.paused = false
	if active == false:
		$flickertimer.paused = true
		$spiketimer.paused = true
	else:
		$flickertimer.paused = false
		$spiketimer.paused = false
	
# so maybe it'll be easier to understand my own code it i split it into functions like this

func control(delta):
	if Input.is_action_pressed("left"):
		velocity.x = move_toward(velocity.x, -MAXSPEED, SPEED * delta)
	elif Input.is_action_pressed("right"):
		velocity.x = move_toward(velocity.x, MAXSPEED, SPEED * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, 1.5 * SPEED * delta)
	
	if Input.is_action_pressed("up"):
		velocity.y = move_toward(velocity.y, -MAXSPEED, SPEED * delta)
	elif Input.is_action_pressed("down"):
		velocity.y = move_toward(velocity.y, MAXSPEED, SPEED * delta)
	else:
		velocity.y = move_toward(velocity.y, 0, 1.5 * SPEED * delta)

func jumping(delta):
	if gl.can_jump == true and groundjumpthing == true and elevation == 0 or gl.can_bounce == true and coyote == true:
		vel_y = JUMP_VELOCITY
		coyote = false
	elif (-4 <= elevation and 0 >= elevation) and bounce == true:
		vel_y = 4.0
	elif (0 <= elevation and elevation <= 12) and boings >= 1 and gl.can_jump == true:
		vel_y = 4.0
	elif elevation >= 0 and elevation < 12 and boings >= 1:
		vel_y = 2.5
	elif ground >= 1 and elevation <= 0 and elevation > -4 and vel_y <= 0.0:
		vel_y = 0.0
		elevation = 0.0
		gl.combo = 0
		gl.plus_combo = 0
		wowa = false
	else:
		vel_y -= gravity * delta
			

#bufferingthing -> jump input buffer
#can_jump ITS A LIE (its the if pressing space thing) (it should be called should_jump)

func jumpinput():
	if gl.hitstop == false:
		if Input.is_action_just_pressed("jump"):
			bufferingthing = true
			$inputbuffering.start()
		if Input.is_action_pressed("jump"):
			bufferingthing = true
			$inputbuffering.start()
		if bufferingthing == true:
			if groundjumpthing == true:
				gl.can_jump = true
				gl.can_bounce = false
			else:
				gl.can_bounce = true
				gl.can_jump = false
		else:
			gl.can_bounce = false
			gl.can_jump = false
		
	else:
		if Input.is_action_just_pressed("jump"):
			gl.hitstopjump = true

func groundcheck():
	if ground >= 1:
		groundjumpthing = true
	else:
		groundjumpthing = false
		if coyote == false and wowa == false:
			coyote = true
			wowa = true
			$coyote.start()
	if elevation > 0:
		coyote = false


func globalupdates():
	gl.play_x = position.x
	gl.play_y = position.y
	gl.play_pos = position
	gl.aim = position
	gl.play_elevation = elevation
	gl.colorflicker = flicker
	gl.spikecycle = cycle
	gl.active = active
	gl.lvlname = levelname #wtf
	gl.points = gl.cpoints + gl.bcpoints + gl.epoints + gl.bepoints + gl.spoints



# if you're touching at least one ground tile that means you are standing on the ground!
func _on_g_area_entered(area: Area2D) -> void:
	if area.is_in_group("ground"):
		ground += 1
	if area.is_in_group("bouncer"):
		bounce = true
	if area.is_in_group("win"):
		$timer.stop()
		gl.emit_signal("win")


func _on_g_area_exited(area: Area2D) -> void:
	if area.is_in_group("ground"):
		ground -= 1
	if area.is_in_group("bouncer"):
		bounce = false


func _on_timer_timeout() -> void:
	gl.time += 1

func _on_death_area_entered(area: Area2D) -> void:
	if area.is_in_group("spike"):
		spike += 1
	if area.is_in_group("kill"):
		die()
	if area.is_in_group("boing"):
		boings += 1


func _on_death_area_exited(area: Area2D) -> void:
	if area.is_in_group("spike"):
		spike -= 1
	if area.is_in_group("boing"):
		boings -= 1

func die():
	if gl.pause == false:
		gl.hitstop = false
		gl.deathcount += 1
		gl.snakykilled.clear()
		gl.snakyopen.clear()
		for ids in gl.enemylockkills:
			gl.enemylockkills.get(ids)["enemykilled"] = 0
		get_tree().reload_current_scene()
		respawn()

func respawn():
	if gl.checkpointnew == false: # respawning without a checkpoint
		position.x = startpos_x
		position.y = startpos_y
		gl.star1 = false
		gl.star2 = false
		gl.star3 = false
		gl.epoints = 0
		gl.bepoints = 0 
		gl.cpoints = 0 
		gl.bcpoints = 0 
		gl.spoints = 0
		gl.ccc = 0
		gl.kcc = 0
	else: # respawning from checkpoint
		position = gl.checkpointxy
		
		gl.epoints = gl.Cepoints
		gl.bepoints = gl.Cbepoints
		gl.cpoints = gl.Ccpoints
		gl.bcpoints = gl.Cbcpoints 
		gl.spoints = gl.Cspoints
		
		gl.ccc = gl.Cccc
		gl.kcc = gl.Ckcc
		
		gl.star1 = gl.Cstar1
		gl.star2 = gl.Cstar2
		gl.star3 = gl.Cstar3
	gl.emit_signal("die")
	active = false
	elevation = 0
	$sprite.position.y = 0
	$sprite.visible = true
	$sprite.play("sprout")
	vel_y = 0
	velocity = Vector2(0,0)

func blockflicker():
	var t = float(BPM) / 4
	t = 60 / float(t)
	$flickertimer.wait_time = t
	$flickertimer.start()

func spikecycle():
	var s = float(BPM) / 5
	s = 30 / float(s)
	$spiketimer.wait_time = s
	$spiketimer.start()

func _on_flickertimer_timeout() -> void:
	if flicker == true:
		flicker = false
	else:
		flicker = true

func _on_spiketimer_timeout() -> void:
	if cycle < 4:
		cycle += 1
	else:
		cycle = 1

func boing(idk): #the bounce you get when killing an enemy
	vel_y = 2.5
	gl.combo += 1
	if idk == true:
		if gl.combo >= 2:
			gl.plus_combo += 1
			gl.bepoints += gl.plus_combo * 200

func high_boing(idk): #the bounce you get when jumping and killing an enemy at the same time
	vel_y = 4.0
	gl.combo += 1
	if idk == true:
		if gl.combo >= 2:
			gl.plus_combo += 1
			gl.bepoints += gl.plus_combo * 200

func _on_inputbuffering_timeout() -> void:
	bufferingthing = false


func _on_coyote_timeout() -> void:
	coyote = false
