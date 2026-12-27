extends Sprite2D

const SPAWN_X := 500.0
const MAX_LENGTH_VARIANCE := 400.0
const MAX_DISTANCE := 3000.0
const MAX_DEPTH := 1620.0

var MaxDistanceVar :=  MAX_DISTANCE

const STANDARD_SPEED := 3
var Speed := 100.0

var Moving := false

func _physics_process(delta):
	if Moving:
		position.x -= Speed * delta * 60.0
		if position.x < -MaxDistanceVar:
			position.x += MaxDistanceVar
			RollStats()

func RollStats():
	var RandVal : float = (randf()*1.5)+0.3
	scale = Vector2(RandVal,RandVal)
	if randf() > 0.99:
		scale *= 6
	
	RandVal = (randf()*2.0)+0.15
	Speed = STANDARD_SPEED * RandVal
	position = Vector2(SPAWN_X*(randf()-0.5)*2,randf()*MAX_DEPTH)
	#MaxDistanceVar += MAX_LENGTH_VARIANCE*(randf()-0.5)*2
	Moving = true
	
