extends CharacterBody2D


@onready var camera: Camera2D = $Camera
@onready var shotgun: Node2D = $Shotgun
@onready var nozzle_position: Node2D = $Shotgun/NozzlePosition
@onready var circle_charge: TextureProgressBar = $CircleCharge

const bullet = preload("res://assets/images/bullet.png")

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const SLOW_MOTION_SPEED = 0.25
const AIM_ZOOM = 1.15
const ZOOM_SPEED = 12.0

var charge_time: float = 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		Engine.time_scale = SLOW_MOTION_SPEED
		charge_time = 0.0
	if event.is_action_released("shoot"):
		Engine.time_scale = 1.0

func _process(delta: float) -> void:
	var target := Vector2.ONE * (AIM_ZOOM if Engine.time_scale < 1.0 else 1.0)
	var real_delta := delta / Engine.time_scale
	if Engine.time_scale < 1.0:
		charge_time += real_delta
	camera.zoom = camera.zoom.lerp(target, 1.0 - exp(-ZOOM_SPEED * real_delta))

func _physics_process(delta: float) -> void:
	_aim_gun()
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if Input.is_action_just_pressed("up") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	move_and_slide()

func _shoot(charge: float) -> void:
	pass

func _aim_gun() -> void:
	shotgun.look_at(get_global_mouse_position())
