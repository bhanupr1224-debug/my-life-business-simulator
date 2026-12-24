
extends Control

var move_input := Vector2.ZERO
var camera_input := Vector2.ZERO

var joystick_radius := 65.0
var left_touch := -1
var right_touch := -1
var run_touch := -1
var jump_touch := -1

var jump_pressed := false

var camera_sensitivity := 0.008

func _ready():
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    queue_redraw()

func joystick_center() -> Vector2:
    return Vector2(110, size.y - 120)

func run_center() -> Vector2:
    return Vector2(size.x - 180, size.y - 105)

func jump_center() -> Vector2:
    return Vector2(size.x - 85, size.y - 185)

func _input(event):

    if event is InputEventScreenTouch:

        if event.pressed:

            if event.position.x < size.x * 0.5:
                if left_touch == -1:
                    left_touch = event.index
                    update_movement(event.position)

            else:
                if event.position.distance_to(run_center()) < 55:
                    if run_touch == -1:
                        run_touch = event.index

                elif event.position.distance_to(jump_center()) < 55:
                    if jump_touch == -1:
                        jump_touch = event.index
                        jump_pressed = true

                elif right_touch == -1:
                    right_touch = event.index

        else:

            if event.index == left_touch:
                left_touch = -1
                move_input = Vector2.ZERO

            if event.index == right_touch:
                right_touch = -1

            if event.index == run_touch:
                run_touch = -1

            if event.index == jump_touch:
                jump_touch = -1

        queue_redraw()

    elif event is InputEventScreenDrag:

        if event.index == left_touch:
            update_movement(event.position)

        elif event.index == right_touch:
            camera_input += event.relative * camera_sensitivity


func update_movement(position: Vector2):

    move_input = (
        position - joystick_center()
    ) / joystick_radius

    move_input = move_input.limit_length(1.0)

    queue_redraw()


func get_movement() -> Vector2:
    return move_input


func consume_camera_input() -> Vector2:

    var result = camera_input
    camera_input = Vector2.ZERO

    return result


func is_running() -> bool:
    return run_touch != -1


func consume_jump_pressed() -> bool:

    var result = jump_pressed
    jump_pressed = false

    return result


func _draw():

    var base = joystick_center()

    # Joystick base
    draw_circle(
        base,
        joystick_radius,
        Color(0.2, 0.2, 0.2, 0.45)
    )

    # Joystick knob
    draw_circle(
        base + move_input * joystick_radius,
        25,
        Color(0.85, 0.85, 0.85, 0.9)
    )

    # Run button
    draw_circle(
        run_center(),
        45,
        Color(0.1, 0.7, 0.2, 0.75)
    )

    # Jump button
    draw_circle(
        jump_center(),
        45,
        Color(0.1, 0.5, 0.95, 0.8)
    )
