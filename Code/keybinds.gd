extends Control

@onready var Cont = $Panel/MarginContainer/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer

var HBoxes = []

var Remapping = false

func _ready():
	
	await get_tree().process_frame
	for i in Cont.get_children():
		if i is HBoxContainer and not i.is_in_group("Buttons"):
			HBoxes.append(i)
	#if Globals.KeybindList:
		#GenActions()
	#else:
		#GenActionsFT()
	
	GenActionsFT()
	
	for i in HBoxes.size():
		var Btn = HBoxes[i].get_node("Button")
		Btn.pressed.connect(OnPressed.bind(Btn))

func GenActionsFT():
	for i in Globals.InputArr.size():
		if not Globals.KeybindList.has(Globals.InputArr[i]):
			var Action = InputMap.action_get_events(Globals.InputArr[i])
			var TextTS = Action[0].as_text_physical_keycode()
			HBoxes[i].get_node("Label2").text = TextTS
			Globals.KeybindList[Globals.InputArr[i]] = []
			Globals.KeybindList[Globals.InputArr[i]].append(Action[0].physical_keycode)
			Globals.KeybindList[Globals.InputArr[i]].append(Action[0].as_text_physical_keycode())
		else:
			var Action = Globals.KeybindList[Globals.InputArr[i]][1]
			var TextTS = Action
			HBoxes[i].get_node("Label2").text = TextTS

#func GenActions():
	#for i in InputArr.size():
		#var Action = Globals.KeybindList[InputArr[i]][1]
		#var TextTS = Action
		#HBoxes[i].get_node("Label2").text = TextTS

var ActionRemapped
var HBoxRem

func OnPressed(button):
	if !Remapping:
		Remapping = true
		var ID = HBoxes.find(button.get_parent())
		ActionRemapped = Globals.InputArr[ID]
		HBoxRem = HBoxes[ID]
		HBoxRem.get_node("Label2").text = "Press a key to bind..."

func _input(event):
	if Remapping and (event is InputEventKey and event.is_pressed()):
		InputMap.action_erase_events(ActionRemapped)
		InputMap.action_add_event(ActionRemapped,event)
		UpdateActions(HBoxRem,event)

func UpdateActions(HBox,event):
	HBox.get_node("Label2").text = event.as_text()
	Globals.KeybindList[Globals.InputArr[HBoxes.find(HBox)]][0] = event.physical_keycode
	Globals.KeybindList[Globals.InputArr[HBoxes.find(HBox)]][1] = event.as_text()
	Remapping = false
	SignalBus.emit_signal("SettingChanged")

func _on_exit_btn_pressed():
	visible = false

func _on_rtd_pressed():
	Remapping = false
	Globals.KeybindList.clear()
	Globals.KeybindList = Globals.DefaultKeybindList.duplicate_deep()
	
	#print(Globals.KeybindList,"\n\n",Globals.DefaultKeybindList)
	
	GenActionsFT()
	await get_tree().process_frame
	Globals.LoadKeybinds()
	SignalBus.emit_signal("SettingChanged")
