extends Node3D

@onready var PNode = get_tree().get_first_node_in_group("player3d")

@onready var CamP = get_tree().get_first_node_in_group("CamPivot3d")

var Position_Cam3d : float


var MovementSpeedMult := 20.08

const PNODE_ZERO_POSITION := 464.997
const PNODE_POS_OFFSET := 0.8

const SPEED_ANIM_FT := 0.8
const SPEED_ANIM := 1.0

const SECTOR_SIZE := Vector2(5000,5000)

var CSector := Vector2.ZERO

var SectionDict = {}

func _ready():
	Globals.stoptime = true
	Globals.InHouse = true
	
	SignalBus.SettingChanged.connect(OnSettingsChanged)
	
	if not STEvents.GlobalEventArray[STEvents.GlobalEnums.FTHall]:
		$AnimationPlayer.speed_scale = SPEED_ANIM
	else:
		$AnimationPlayer.speed_scale = SPEED_ANIM_FT * 30
	
	OnSettingsChanged()
	

func _physics_process(delta):
	HallGeneration()
	#Shade.global_position.x = PNode.global_position.x
	
	

func HallGeneration():
	CSector = Vector2(PNode.global_position.x / SECTOR_SIZE.x,PNode.global_position.z / SECTOR_SIZE.y)
	#print(round(CSector.x)," ",round(CSector.y))

func _on_animation_player_animation_finished(anim_name):
	CamP.CamActive = true
	$HintTimer.start()
	STEvents.GlobalEventArray[STEvents.GlobalEnums.FTHall] = true

var HintMessage := "Press Up or Down to move\nPress a or d to\nrotate your perspective"

func _on_hint_timer_timeout():
	SignalBus.SetHudMessage.emit(HintMessage,1,5.0)

func OnSettingsChanged():
	HintMessage = "Press {0} or {1} to move\nPress {2} or {3} to\nrotate your perspective".format([Globals.KeybindList["Up"][1],Globals.KeybindList["Down"][1],Globals.KeybindList["RotLeft"][1],Globals.KeybindList["RotRight"][1]])
	
