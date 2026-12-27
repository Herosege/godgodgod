extends Node2D

var Pos

@onready var PNode = get_tree().get_first_node_in_group("player")
@onready var G1 = get_tree().get_nodes_in_group("group1")
@onready var MusicColl = [null,$Music,$Music2,$Music3,$Music4,$Music5,$Music6]  

var T = 0.0

var CPlaying = 0

var EndGame = false

func _ready():
	$Layer3.visible = false
	$BloodParticles2.emitting = true
	$BloodParticles2.visible = false
	
	if Globals.SpecialItem:
		$Stuff/GateBridge.queue_free()
	
	SignalBus.EnemyKilled.connect(OnEnemyKilled)
	Globals.CArea = 0 
	for i in G1.size():
		Pos = G1[i].position.y
	if Globals.RotCKilled:
		$Npcs/henryk2.visible = false
		$Npcs/idk3.visible = false
		UnrotCurse()
		$Npcs/npc.queue_free()
		$Npcs/idk.queue_free()
	if STEvents.EventArray[STEvents.Enums.FTTheVillage]:
		$Npcs/idk2.queue_free()

	CheckMusic()
	UpdateMusic()
	

func _process(delta):
	T+=delta/2
	if PNode.CRoomPos == Vector2(1,0) and !STEvents.EventArray[STEvents.Enums.FTFlowerFields]:
		STEvents.EventArray[STEvents.Enums.FTFlowerFields] = true
		SignalBus.ShowAreaIntro.emit("Flower fields")
	if PNode.CRoomPos == Vector2(8,-1) and !STEvents.EventArray[STEvents.Enums.FTCollapsedBridge]:
		STEvents.EventArray[STEvents.Enums.FTCollapsedBridge] = true
		SignalBus.ShowAreaIntro.emit("Collapsed bridge")
	if PrevRoom != PNode.CRoomPos:
		CheckMusic()
		if MusicColl[CPlaying]:
			if !MusicColl[CPlaying].playing:
				UpdateMusic()
		else:
			UpdateMusic()
		
	PrevRoom = PNode.CRoomPos
		
var PrevRoom : Vector2

func CheckMusic():
	if PNode.CRoomPos.x == 3 || PNode.CRoomPos == Vector2(6,1):
		CPlaying = 0
		return
	if PNode.CRoomPos.x < 3:
		CPlaying = 1
		return
	if PNode.CRoomPos.x > 3 and PNode.CRoomPos.y >= 0 and  PNode.CRoomPos.x < 6:
		CPlaying = 2
		return
	if PNode.CRoomPos.x > 3 and PNode.CRoomPos.x < 10 and PNode.CRoomPos.y < 0:
		CPlaying = 3
		return
	if PNode.CRoomPos.x >= 9 and PNode.CRoomPos.x < 13 and PNode.CRoomPos.y == 0:
		CPlaying = 4
		return
	if PNode.CRoomPos.x >= 13 and PNode.CRoomPos.y == 0 and !Globals.RotCKilled:
		CPlaying = 5
		return
	if PNode.CRoomPos.x >= 7 and PNode.CRoomPos.x <= 8 and PNode.CRoomPos.y >= 1:
		CPlaying = 6
		return
	if CPlaying:
		CPlaying = 0
		return

func UpdateMusic():
	for i in MusicColl.size():
		if MusicColl[i]:
			MusicColl[i].playing = i == CPlaying

func OnEnemyKilled(type):
	pass

#the cool ending

func _on_area_2d_body_entered(body):
	if body.is_in_group("player"):
		$CursePillar/Area2D.queue_free()
		$dadoor.position = Vector2(8304,96)
		Globals.SavedPos[0] = Vector2(8400,320)
		Globals.SavedPos[1] = 0
		SignalBus.emit_signal("Save",0)
		EndScene(Globals.SpecialItem)

func EndScene(hasSpecial):
	await get_tree().create_timer(0.4).timeout
	$EndStuff/RotPillarkill.play("Rotpillar")
	$Npcs/henryk2/AnimatedSprite2D.play("freakingout")
	#$Npcs/npc/AudioStreamPlayer.play()
	#$Npcs/henryk2/Label.text = "ALRIGHT LETS MURDER THIS\nDISGUSTING THING"
	
	#await get_tree().create_timer(3.1).timeout
	#$Npcs/npc/AudioStreamPlayer.volume_db = -1
	#$Npcs/henryk2/Label.text = "OK, I THINK IT WAS THIS SPELL"
	
	#await get_tree().create_timer(3.0).timeout
	#$Npcs/npc/AudioStreamPlayer.volume_db = 2
	#$Npcs/henryk2/Label.text = "RED 3000 DRINK ASBESTOR AGOLMATIC REDO FUN EXTEND 9920 FRIEND ULUBOMTEKA"
	
	
	#await get_tree().create_timer(2.1).timeout
	
	#await get_tree().create_timer(0.7).timeout
	#$Npcs/henryk2/Label.text = "OH WOW... THIS ACTUALLY WORKED"
	#await get_tree().create_timer(2.7).timeout
	#$Npcs/henryk2/Label.text = "ALRIGHT, BYE SEE YOU SOON :)"
	#await get_tree().create_timer(1.5).timeout
	#$Npcs/henryk2.visible = false



func _on_rot_pillarkill_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Rotpillar":
		Globals.RotCKilled = true
		UnrotCurse()
		$EndStuff/RotPillarkill.play("Rotkilled_normal")
	if anim_name == "Rotkilled_normal" or anim_name == "Rotkill_axe":
		$Npcs/henryk2.visible = false

func UnrotCurse():
	$Music4.pitch_scale = 0.2
	
	$Layer2.collision_enabled = false
	$Layer3.collision_enabled = true
	
	$dadoor.position = Vector2(8304,96)
	$Npcs/henryk2/Label.text = ""
	$Npcs/henryk2/AnimatedSprite2D.stop()
	$Npcs/npc/AudioStreamPlayer.stop()
	$EndStuff/AudioStreamPlayer.stop()
	$Music5.stop()
	$EndStuff/TextureRect.visible = false
	$CursePillar.queue_free()
	$EndStuff/TileMapLayer2.queue_free()
	$EndStuff/TileMapLayer3.position = Vector2.ZERO
	$Layer2.visible = false
	$Layer3.visible = true
	$EndStuff/TextureRectG.visible = true
	$dadoor/TileMapLayer.modulate = Color.hex(0x3d3d3dff)
	
	$Saves/Save7.queue_free()
	$Saves/Save8.queue_free()
	$Saves/Save9.queue_free()
	
	$Background/Bridge/TextureRect16.modulate = Color.hex(0x636363ff)
	$Background/Bridge/TextureRect19.modulate = Color.hex(0x636363ff)
	$Background/Bridge/TextureRect20.modulate = Color.hex(0x636363ff)
	$Background/Bridge/TextureRect21.modulate = Color.hex(0x636363ff)
	$Background/Bridge/TextureRect22.modulate = Color.hex(0x636363ff)
	$Spikes.modulate = Color.hex(0x636363ff)
	$Spikes2.modulate = Color.hex(0x636363ff)
	$SpikeR80.modulate = Color.hex(0x636363ff)
	$SpikeR81.modulate = Color.hex(0x636363ff)
	
	if $Stuff/Romb4:
		$Stuff/Romb4.position.y = 80
	
	var FromToEnems = 0
	
	for i in range(0,FromToEnems):
		$Enemies.get_child(i).modulate = Color.hex(0x636363ff)
		$Enemies.get_child(i).get_node("AnimatedSprite2D").speed_scale = 0.25
	
	$Enemies/Enemy13.position = Vector2(8270,430)
	
	
	for i in range(FromToEnems,$Enemies.get_children().size()):
		$Enemies.get_child(i).queue_free()
	$Visual/stuff/Sprite2D.modulate = Color.BLACK
	$Visual/stuff/Sprite2D2.modulate = Color.BLACK
	$Background/Bridge/TextureRect15.modulate = Color.BLACK
	#$SpikeAreas/Area2D/CollisionShape2D6.set_deferred("position",Vector2(6166,0))

func _on_bgtimer_timeout():
	$CanvasLayer/ColorRect.color = Color.AQUA
	$FunnyStuff/CanvasLayer/img1.visible = false

func _on_village_pass_body_entered(body):
	if body.is_in_group("player"):
		Globals.PosSetTravel = Vector2(60,400)
		Globals.LoadScene("res://Scenes/village_1.tscn")

func _on_bog_door_body_entered(body):
	if body.is_in_group("player"):
		Globals.PosSetTravel = Vector2(120,-32)
		Globals.LoadScene("res://Scenes/Bog/bog.tscn")


func _on_idk_body_entered(body):
	if body.is_in_group("player"):
		SignalBus.emit_signal("SetHudMessage","???",0)

func _on_idk_body_exited(body):
	if body.is_in_group("player"):
		SignalBus.emit_signal("SetHudMessage","",0)


func RESET():
	$Hazards/SpikesMoving/AnimationPlayer.play("RESET")
	$Hazards/SpikesMoving/AnimationPlayer.play("SpikesMove")
	CheckMusic()

var PillarHealth := 10

func _on_rot_kill_coll_area_entered(area: Area2D) -> void:
	if area.is_in_group("damage"):
		PillarHealth -= 1
		if PillarHealth <= 0:
			$EndStuff/RotPillarkill.play("Rotkill_axe")
			UnrotCurse()
			Globals.RotCKilled = true


func _on_idk_3_area_body_entered(body):
	if body.is_in_group("player"):
		$Npcs/idk3/Label.visible = true

func _on_idk_3_area_body_exited(body):
	if body.is_in_group("player"):
		$Npcs/idk3/Label.visible = false
