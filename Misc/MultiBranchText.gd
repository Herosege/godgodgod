extends Resource
class_name MultiBranchText

@export var BranchArr : Array[TextRes]

func get_at(index:int):
	return BranchArr[index]

func set_at(index:int,value):
	BranchArr[index] = value
