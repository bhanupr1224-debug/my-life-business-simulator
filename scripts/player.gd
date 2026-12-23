extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var run_speed: float = 7.5
@export var jump_velocity: float = 5.0
@export var rotation_speed: float = 10.0

var gravity: float = 9.8
var move_direction := Vector3.ZERO

@onready var camera = get_node_or_null("Camera3D")
@onready var animation_player = find_child("AnimationPlayer", true, false)

func _ready():
    gravity = float(ProjectSettings.get_setting(
        "physics/3d/default_gravity"
    ))

func _physics_process(delta):
    if not is_on_floor():
        velocity.y -= gravity * delta

    var input_x = Input.get_axis("ui_left", "ui_right")
    var input_z = Input.get_axis("ui_up", "ui_down")

    var input_vector = Vector2(input_x, input_z)

    move_direction = Vector3.ZERO

    if input_vector.length() > 0.1:
        input_vector = input_vector.normalized()

        if camera:
            var forward = -camera.global_basis.z
            var right = camera.global_basis.x

            forward.y = 0
            right.y = 0

            move_direction = (
                right.normalized() * input_vector.x
                + forward.normalized() * -input_vector.y
            ).normalized()
        else:
            move_direction = Vector3(
                input_vector.x, 0, input_vector.y
            ).normalized()

    var speed = walk_speed

    if Input.is_action_pressed("run"):
        speed = run_speed

    velocity.x = move_direction.x * speed
    velocity.z = move_direction.z * speed

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity

    if move_direction.length() > 0.1:
        var target_angle = atan2(
            move_direction.x,
            move_direction.z
        )
        rotation.y = lerp_angle(
            rotation.y,
            target_angle,
            rotation_speed * delta
        )

    move_and_slide()
    update_animation()

func update_animation():
    if animation_player == null:
        return

    var animation_name = "idle"

    if not is_on_floor():
        animation_name = "jump"
    elif move_direction.length() > 0.1:
        if Input.is_action_pressed("run"):
            animation_name = "run"
        else:
            animation_name = "walk"

    if animation_player.has_animation(animation_name):
        if animation_player.current_animation != animation_name:
            animation_player.play(animation_name)
            
