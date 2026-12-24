extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var run_speed: float = 7.5
@export var jump_velocity: float = 5.0
@export var rotation_speed: float = 10.0

var gravity: float = 9.8
var move_direction := Vector3.ZERO

var mobile_controls: Control

@onready var camera_pivot = get_node_or_null("CameraPivot")

@onready var camera = get_node_or_null(
    "CameraPivot/Camera3D"
)

@onready var animation_player = find_child(
    "AnimationPlayer", true, false
)


func _ready():

    gravity = float(
        ProjectSettings.get_setting(
            "physics/3d/default_gravity"
        )
    )

    mobile_controls = get_node_or_null(
        "../MobileControlsLayer/MobileControls"
    )


func _physics_process(delta):

    # Gravity
    if not is_on_floor():
        velocity.y -= gravity * delta

    # Keyboard movement
    var input_vector = Input.get_vector(
        "ui_left",
        "ui_right",
        "ui_up",
        "ui_down"
    )

    # Mobile joystick movement
    if mobile_controls != null:

        var mobile_input = mobile_controls.get_movement()

        if mobile_input.length() > 0.05:
            input_vector = mobile_input

        # Camera movement
        var camera_input = (
            mobile_controls.consume_camera_input()
        )

        if camera_pivot != null:

            camera_pivot.rotation.y -= camera_input.x

            camera_pivot.rotation.x = clamp(
                camera_pivot.rotation.x + camera_input.y,
                deg_to_rad(-35),
                deg_to_rad(55)
            )

    move_direction = Vector3.ZERO

    if input_vector.length() > 0.05:

        input_vector = input_vector.normalized()

        if camera != null:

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
                input_vector.x,
                0,
                input_vector.y
            ).normalized()

    # Run
    var running = Input.is_action_pressed("run")

    if mobile_controls != null:
        running = running or mobile_controls.is_running()

    var speed = walk_speed

    if running:
        speed = run_speed

    velocity.x = move_direction.x * speed
    velocity.z = move_direction.z * speed

    # Jump
    var jump = Input.is_action_just_pressed("jump")

    if mobile_controls != null:
        jump = jump or mobile_controls.consume_jump_pressed()

    if jump and is_on_floor():
        velocity.y = jump_velocity

    # Player rotation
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

        var running = Input.is_action_pressed("run")

        if mobile_controls != null:
            running = running or mobile_controls.is_running()

        if running:
            animation_name = "run"
        else:
            animation_name = "walk"

    if animation_player.has_animation(animation_name):

        if animation_player.current_animation != animation_name:

            animation_player.play(animation_name)
