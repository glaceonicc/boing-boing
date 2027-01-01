extends Node2D

var a = 0

func deathmultiplier(): # i dont know how to math this so i'll just make ifs c:
	if gl.deathcount == 0:
		return 1.5 # <- i learnt this cool trick from c++
	if gl.deathcount == 1:
		return 1.45
	if gl.deathcount == 2:
		return 1.4
	if gl.deathcount == 3:
		return 1.35
	if gl.deathcount == 4:
		return 1.3
	if gl.deathcount == 5:
		return 1.25
	if gl.deathcount == 6:
		return 1.2
	if gl.deathcount == 7:
		return 1.15
	if gl.deathcount == 8:
		return 1.1
	if gl.deathcount == 9:
		return 1.05
	if gl.deathcount > 9:
		return 1.0

func timemultiplier():
	if gl.time < gl.t3:
		return 1.3
	elif gl.time < gl.t2:
		return 1.2
	elif gl.time < gl.t3:
		return 1.1
	else:
		return 1.0

func _ready() -> void:
	$star1.play("no")
	$star2.play("no")
	$star3.play("no")
	$bar1/gflower1.play("no")
	$bar2/gflower2.play("no")
	$bar3/gflower3.play("no")
	$gflower4.play("no")
	
	$bar1.position.y = 137 - (float(gl.a1) / gl.a4 * 102)
	$bar2.position.y = 137 - (float(gl.a2) / gl.a4 * 102)
	$bar3.position.y = 137 - (float(gl.a3) / gl.a4 * 102)
	
	
	var tween = get_tree().create_tween()
	tween.parallel().tween_property($bg, "position", Vector2(144.0,81.0), 3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await tween.finished
	$complete.visible = true
	
	$levelname.text = gl.lvlname
	
	$c.text = "collectables: "+str(gl.ccc)+"/"+str(gl.cc)+" "+str(gl.cpoints)
	$cbonus.text ="bonus: "+str(gl.bcpoints)
	$e.text = "enemies defeated: "+str(gl.kcc)+"/"+str(gl.kc)+" "+str(gl.epoints)
	$ebonus.text = "combo bonus: "+str(gl.bepoints)
	
	var tmultiply = timemultiplier()
	$tbonus.text = "time: "+str(gl.time)+"s"
	$tmult.text = "point multiplier x"+str(tmultiply)
	
	var dmultiply = deathmultiplier()
	$dbonus.text = "deaths: "+str(gl.deathcount)
	$dmult.text = "point mutlitpier x"+str(dmultiply)
	
	gl.points *= tmultiply
	gl.points *= dmultiply
	
	if gl.star1 == true:
		$star1.play("yes")
	else:
		$star1.play("no")
	if gl.star2 == true:
		$star2.play("yes")
	else:
		$star2.play("no")
	if gl.star3 == true:
		$star3.play("yes")
	else:
		$star3.play("no")
	$star.text = "+" + str(gl.spoints)
	
	$total.text = "total score: "+str(gl.points)
	
	$bar1/gpoints1.text = str(gl.a1)
	$bar2/gpoints2.text = str(gl.a2)
	$bar3/gpoints3.text = str(gl.a3)
	$cpoints.text = str(gl.a4)
	
	$progress.max_value = gl.a4
	
	var tween2 = get_tree().create_tween()
	tween2.parallel().tween_property($progress, "value", gl.points, 1).set_trans(Tween.TRANS_SINE)
	var tween4 = get_tree().create_tween()
	print((float(gl.points) / gl.a4 * 102))
	tween4.parallel().tween_property(self, "a", gl.points, 1).set_trans(Tween.TRANS_SINE)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		tracks.get(tracks.current_world).get(tracks.current_point).get("locked").clear()
		gl.pause = false
		
		if "gold1" + gl.lvlname in gl.goldenflowerlist:
			pass
		else:
			gl.goldenflowerlist.append("gold1" + gl.lvlname)
		if "gold2" + gl.lvlname in gl.goldenflowerlist:
			pass
		else:
			gl.goldenflowerlist.append("gold2" + gl.lvlname)
		if "gold3" + gl.lvlname in gl.goldenflowerlist:
			pass
		else:
			gl.goldenflowerlist.append("gold3" + gl.lvlname)
		
		if "chroma" + gl.lvlname in gl.chromaflowerlist:
			pass
		else:
			gl.chromaflowerlist.append("chroma" + gl.lvlname)
		print(gl.goldenflowerlist)
		gl.goldenflowers = gl.goldenflowerlist.size()
		print(gl.goldenflowers)
		print(gl.chromaflowerlist)
		gl.chromaflowers = gl.chromaflowerlist.size()
		print(gl.chromaflowers)
		thegreatreset()
		get_tree().change_scene_to_file(tracks.current_world_scene)
	$pbar.position.y = 137 -  (float($progress.value) / gl.a4 * 102)
	$pbar/pointsbar.text = str(a)
	if a >= gl.a1:
		$bar1/gflower1.play("yes")
	else:
		$bar1/gflower1.play("no")
	if a >= gl.a2:
		$bar2/gflower2.play("yes")
	else:
		$bar2/gflower2.play("no")
	if a >= gl.a3:
		$bar3/gflower3.play("yes")
	else:
		$bar3/gflower3.play("no")
	if a >= gl.a4:
		$gflower4.play("yes")
	else:
		$gflower4.play("no")

func thegreatreset():
	gl.checkpointxy = Vector2(1000.0, 0.0)
	gl.a1 = 0
	gl.a2 = 0
	gl.a3 = 0
	gl.a4 = 0
	gl.bcpoints = 0
	gl.begone.clear()
	gl.bepoints = 0
	gl.BPM = 0
	gl.Cbcpoints = 0
	gl.Cbepoints = 0
	gl.Cbegone.clear()
	gl.cc = 0
	gl.ccc = 0
	gl.Cccc = 0
	gl.Ccpoints = 0
	gl.Cepoints = 0
	gl.checkpointnew = false
	gl.checkpointxy = Vector2(0,0)
	gl.Ckcc = 0
	gl.combo = 0
	gl.cpoints = 0
	gl.Cspoints = 0
	gl.Cstar1 = false
	gl.Cstar2 = false
	gl.Cstar3 = false
	gl.epoints = 0
	gl.kc = 0
	gl.kcc = 0
	gl.plus_combo = 0
	gl.points = 0
	gl.spoints = 0
	gl.star1 = false
	gl.star2 = false
	gl.star3 = false
	gl.time = 0
	gl.t1 = 0
	gl.t2 = 0
	gl.t3 = 0
	gl.tpoints = 0
	gl.deathcount = 0
	gl.snakykilled.clear()
	gl.snakyopen.clear()
	gl.enemylockkills.clear()
	gl.snakysinlock.clear()
	
