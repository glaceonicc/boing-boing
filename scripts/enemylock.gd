extends StaticBody2D

@export var ID: int

func _ready() -> void:
	$sprite.play("lock")
	addID()

func _process(delta: float) -> void:
	if gl.active == true and gl.hitstop == false:
		if gl.enemylockkills.get(ID).get("enemycount") > 0:
			if gl.enemylockkills.get(ID)["enemycount"] == gl.enemylockkills.get(ID)["enemykilled"]:
				$hitbox.set_deferred("disabled", true)
				$sprite.play("unlock")
				await $sprite.animation_finished
				visible = false
				
			else:
				$sprite.play("lock")
				visible = true
				$hitbox.set_deferred("disabled", false)

func addID():
	if ! gl.enemylockkills.has(ID):
		print("wow")
		gl.enemylockkills[ID] = {"enemycount" = 0, "enemykilled" = 0}
