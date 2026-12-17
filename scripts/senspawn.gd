extends Node2D

var rotating_range #measured in tiles, radius of the sen circle
var object #the things that rotate on the circle. putting world0 or something wouldnt be a good idea.
var count #how many object are there
var speed
var direction #set it to -1 to make it spin the other way

var cynober = false

var r = load("res://elements/rotator.tscn")

func _ready() -> void:
	rotating_range = $"..".rotation_range
	object = $"..".bullet
	count = $"..".bullet_count
	speed = $"..".rotation_speed
	direction = $"..".rotation_speed
	object = load(object)
	gl.connect("die", reset)
	spawn_objects()

func _process(float) -> void:
	if $"..".deatahs == true and cynober == false:
		cynober = true
		for i in get_children():
			remove_child(i)
			i.queue_free()

func spawn_objects():
	cynober = false
	var rah = 0.0
	for i in count:
		var ro = r.instantiate()
		rah += 2 * PI / count
		ro.rotation = rah
		ro.speed = float(speed)
		ro.direction = direction
		var obj = object.instantiate()
		obj.position.x += rotating_range * 16
		#obj.movement = "none"
		add_child(ro)
		ro.add_child(obj)

func reset():
	for i in get_children():
		remove_child(i)
		i.queue_free()
	spawn_objects()
