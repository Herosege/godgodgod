extends Area3D


@export var ShowTextHint := true

@export var DialBranches : MultiBranchText

var Text

var Activar = false
var CanDial = true

var CDialIndex = 0

var Coll 

func _ready():
	body_entered.connect(_on_area_body_entered)
	body_exited.connect(_on_area_body_exited)
	if DialBranches:
		Text = DialBranches.get_at(0).ConvertToString()

func _process(delta):
	if Input.is_action_just_pressed("Confirm") and Activar and CanDial and !Globals.InDialogue:
		EventActivate()

func EventActivate():
	SignalBus.emit_signal("GetInDial",true,self,false)
	TextSend()

func TextSend():
	if !Text:
		return
	var PNode = get_tree().get_first_node_in_group("player")
	var OnBottom := true
	if PNode:
		var pos = int(PNode.global_position.y) % 480
		if pos >= 0:
			OnBottom = pos < (PNode.VPort.y / 2)
		else:
			OnBottom = pos > (PNode.VPort.y / 2)
	SignalBus.emit_signal("ShowDialogue",Text[CDialIndex],self,OnBottom)
	if ShowTextHint:
		SignalBus.emit_signal("SetHudMessage","",0)
	CanDial = false

func OnDialFinish(Early):
	if !Early and ShowTextHint:
		SignalBus.emit_signal("SetHudMessage","Press space to interact",0)
	await get_tree().create_timer(0.1).timeout
	SignalBus.emit_signal("GetInDial",false,self,Early)
	CanDial = true
	if !Early and CDialIndex+1 < Text.size():
		CDialIndex += 1

func _on_area_body_entered(body):
	if body.is_in_group("player3d"):
		if ShowTextHint:
			SignalBus.emit_signal("SetHudMessage","Press space to interact",0)
		Activar = true

func _on_area_body_exited(body):
	if body.is_in_group("player3d"):
		Activar = false
		if ShowTextHint:
			SignalBus.emit_signal("SetHudMessage","",0)
		if Globals.InDialogue:
			SignalBus.emit_signal("DialStop",true)
