extends Node3D

@onready var PNode = get_tree().get_first_node_in_group("player3d")

@onready var Cam3dPA = $CamPivotAnim
@onready var Cam3dPNA = $CamPivotAnim/CamPivotNoAnim
@onready var Cam3d = $CamPivotAnim/CamPivotNoAnim/Camera3D

var CamActive := false

var Cam3DRotation_y := 0.0

func _ready():
	global_position.y = PNode.position.y
	Cam3DRotation_y = rotation.y
	Cam3dPNA.rotation.y = PI/2

func _process(delta):
	if CamActive:
		global_position.x = PNode.position.x
		global_position.z = PNode.position.z
		
		
		var RotDir = Input.get_axis("RotLeft","RotRight")
		if RotDir:
			rotation.y += -RotDir * delta * 3.0
			rotation.y = wrapf(rotation.y,0.0,PI*2)
			Cam3DRotation_y = rotation.y
