extends CharacterBody2D


@onready var camera: Camera2D = $Camera
@onready var shotgun: Node2D = $Shotgun
@onready var nozzle_position: Node2D = $Shotgun/NozzlePosition
@onready var circle_charge: TextureProgressBar = $CircleCharge

const bullet = preload("res://assets/images/bullet.png")

const SPEED = 300.0
const JUMP_VELOCITY = -250.0
const SLOW_MOTION_SPEED = 0.25
const AIM_ZOOM = 1.15
const ZOOM_SPEED = 12.0
const TOTAL_CHARGE_TIME = 0.8
const CHARGE_CIRCLE_GAP = 4.0
const MIN_RECOIL = 400.0
const MAX_RECOIL = 600.0

var charge_time: float = 0.0
var is_aiming: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		is_aiming = true
		Engine.time_scale = SLOW_MOTION_SPEED
		charge_time = 0.0
	if event.is_action_released("shoot"):
		is_aiming = false
		Engine.time_scale = 1.0
		_shoot(clampf(charge_time / TOTAL_CHARGE_TIME, 0.0, 1.0))
		charge_time = 0.0

func _process(delta: float) -> void:
	var target := Vector2.ONE * (AIM_ZOOM if Engine.time_scale < 1.0 else 1.0)
	var real_delta := delta / Engine.time_scale
	if is_aiming:
		charge_time = minf(charge_time + real_delta, TOTAL_CHARGE_TIME)
	camera.zoom = camera.zoom.lerp(target, 1.0 - exp(-ZOOM_SPEED * real_delta))

func _physics_process(delta: float) -> void:
	_update_charge_circle()
	_aim_gun()
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_just_pressed("up") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	var direction := Input.get_axis("left", "right")
	velocity.x = move_toward(velocity.x, direction * SPEED, 1200.0 * delta)
	
	move_and_slide()

func _shoot(charge: float) -> void:
	_aim_gun()
	var direction := shotgun.global_position.direction_to(get_global_mouse_position())
	if direction == Vector2.ZERO:
		return
	
	var push := -direction
	var strength := lerpf(MIN_RECOIL, MAX_RECOIL, charge)
	
	var against := velocity.dot(push)
	if against < 0.0:
		velocity -= push * against
	velocity = velocity + push * strength

func _aim_gun() -> void:
	shotgun.look_at(get_global_mouse_position())

func _update_charge_circle() -> void:
	circle_charge.visible = Engine.time_scale < 1.0
	if not circle_charge.visible:
		return
	circle_charge.value = charge_time / TOTAL_CHARGE_TIME
	var forward := Vector2.RIGHT.rotated(shotgun.global_rotation)
	var center := nozzle_position.global_position + forward * CHARGE_CIRCLE_GAP
	circle_charge.global_position = center - circle_charge.size / 2.0
