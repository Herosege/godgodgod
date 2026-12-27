extends Node2D

@onready var PNode = get_tree().get_first_node_in_group("player")

const MACHINES := 40


var MiseryCreated := false

func _ready():
	pass

func _process(delta):
	if PNode.position.y <= -4000.0 and not MiseryCreated:
		CreateMisery()
		MiseryCreated = true

func CreateMisery():
	for i in MACHINES:
		var MisMach = $MiseryMachine.duplicate()
		
		MisMach.RollStats()
		
		
		add_child(MisMach)
