extends Node2D

@onready var PNode = get_tree().get_first_node_in_group("player")

@onready var MusicColl = [null,$AmbientHouse]

@onready var HMGate = $Stuff/GateHardmode
@onready var HMGateSprites = $Stuff/GateHardmode/Gate

@onready var HGate = $Stuff/GateHall
@onready var HGateSprites = $Stuff/GateHall/Gate

var AchCompleted := 0

const HARDMODE_ACH_REQ := 3

var CPlaying : int = 0

var PrevRoom : Vector2 

func _ready():
	Globals.stoptime = true
	SetSignText()
	
	Globals.InHouse = true
	
	#var Achs = $Achievements.get_children()
	#for i in Achs:
		#var AchID = i.Achiev_res.ID
		#if randf() > 0.0:
			#STEvents.Achievements[AchID].Achieved = true
			#i.UpdateVisual()
	
	SignalBus.GetInHouse.emit(true)
	PNode.global_position = Vector2(560,550)
	for i in STEvents.Achievements:
		if i.Achieved:
			AchCompleted += 1
	
	DoorSetStuff(HMGate,HMGateSprites)
	DoorSetStuff(HGate,HGateSprites)
	
	
	for i in STEvents.RombsGotten.size():
		if not $Stuff/Rombs.get_child(i):
			break
		
		$Stuff/Rombs.get_child(i).get_node("Sprite2D").visible = not STEvents.RombsGotten[i]
		$Stuff/Rombs.get_child(i).get_node("AnimatedSprite2D").visible = STEvents.RombsGotten[i]
	
	STEvents.UpdateAchievements()

func DoorSetStuff(Gate:Node,GateSprites:Node):
	for i in range(0,clamp(AchCompleted,0,GateSprites.get_children().size()-1)):
		GateSprites.get_node(str(i+1)).modulate = Color.RED
	if AchCompleted >= GateSprites.get_children().size():
		Gate.queue_free()

func _process(delta):
	if PrevRoom != PNode.CRoomPos:
		
		CheckMusic()
		if MusicColl[CPlaying]:
			if !MusicColl[CPlaying].playing:
				UpdateMusic()
		else:
			UpdateMusic()
	PrevRoom = PNode.CRoomPos

func UpdateMusic():
	for i in MusicColl.size():
		if MusicColl[i]:
			MusicColl[i].playing = i == CPlaying

func CheckMusic():
	if PNode.CRoomPos.x >= -1:
		CPlaying = 1
		return
	if CPlaying:
		CPlaying = 0
		return


func SetSignText():
	$Stuff/SignRombs.Text = "Rombs collected: {0}/{1}
	".format([STEvents.GetRombCAmnt(),STEvents.ROMBS_TOTAL_AMOUNT])

func _on_hard_mode_travel_to_body_entered(body):
	if body.is_in_group("player"):
		Globals.TravelBack()
		Globals.LoadScene("res://Scenes/traveling_intro.tscn")


func _on_gate_hall_body_entered(body):
	if body.is_in_group("player"):
		Globals.LoadScene("res://Scenes/void/thehall.tscn")
