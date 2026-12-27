extends CharacterBody3D

var MoveSpeed = 2000.0
const JUMP_VELOCITY = 4.5

@onready var CoyTimer = get_node("Timers/CoyoteTimer")
@onready var BufTimer = get_node("Timers/BufferTimer")
@onready var RedGravTimer = get_node("Timers/ReduceGravityTimer")

@onready var Cam3dP = get_tree().get_first_node_in_group("CamPivot3d")
@onready var Cam3dPA = Cam3dP.get_node("CamPivotAnim")
@onready var Cam3dPNA = Cam3dP.get_node("CamPivotAnim/CamPivotNoAnim")
@onready var Cam3d = Cam3dP.get_node("CamPivotAnim/CamPivotNoAnim/Camera3D")

@onready var PSprite = $PSprite

@export var TimePeak : float = 0.25
@export var TimeFall : float = 0.25
@export var JumpStr : float = 4.0
@onready var JVel = -(2.0 * JumpStr) / TimePeak
@onready var JGrav = -(-2.0 * JumpStr) / pow(TimePeak,2)
@onready var FGrav = -(-2.0 * JumpStr) / pow(TimeFall,2)

var CanBufferJump = false
var CanCoyote = false
var JumpAmount = 1

var ReduceGravity := false

var CRoomPos := Vector3.ZERO

var LastDir := 1
var Cam3DRotation_y : float


func _ready():
	pass

func _physics_process(delta):
	if not is_on_floor():
		velocity.y -= GetGravity() * delta
	PlayerControl(delta)
	JumpHandle(delta)

	move_and_slide()

func GetGravity():
	return JGrav if velocity.y < 0 else FGrav 

func PlayerControl(delta):
	var input_dir = Input.get_vector("LeftInp","RightInp","Up","Down")
	var Dir = (Cam3d.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	PSprite.flip_h = false if sign(LastDir) > 0 else true
	
	if Dir:
		PSprite.play("walking")
	else:
		PSprite.play("default")
	
	#if PSprite.position.y > 2.0:
		#Shade.mesh.material.albedo_color.a = (200.0/(255 * PSprite.position.y*0.7))
	
	if Dir:
		velocity.x = Dir.x * MoveSpeed * delta
		velocity.z = Dir.z * MoveSpeed * delta
		LastDir = round(input_dir.x)
	if is_on_floor():
		velocity.x = lerp(velocity.x, 0.0, 0.54)
		velocity.z = lerp(velocity.z, 0.0, 0.54)
	else:
		velocity.x = lerp(velocity.x, 0.0, 0.49)
		velocity.z = lerp(velocity.z, 0.0, 0.49)
	
	
	

func JumpHandle(delta):
	if is_on_floor():
		JumpAmount = 2
		CanCoyote = true
	
	if !is_on_floor() and CanCoyote:
		CoyTimer.start() 
		CanCoyote = false
	
	if Input.is_action_just_pressed("JumpInp") and !is_on_floor():
		if BufTimer.is_stopped():
			CanBufferJump = true
			BufTimer.start()
	
	if (Input.is_action_just_pressed("JumpInp") and JumpAmount != 0) or (CanBufferJump and is_on_floor()):
		Jump()
	
	if Input.is_action_just_released("JumpInp") and velocity.y > 0.0:
		velocity.y /= 3

func Jump():
	velocity.y = -JVel
	JumpAmount -= 1
	$JumpSE.play()
	if !Input.is_action_pressed("JumpInp") and velocity.y > 0.0: 
		velocity.y /= 3
	CanBufferJump = false


func _on_coyote_timer_timeout():
	JumpAmount = 1

func _on_buffer_timer_timeout():
	CanBufferJump = false


func _on_reduce_gravity_timer_timeout():
	ReduceGravity = false
