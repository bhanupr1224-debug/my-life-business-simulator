
extends CanvasLayer

var move_input := Vector2.ZERO
var camera_input := Vector2.ZERO

var joystick_radius := 65.0
var left_touch := -1
var right_touch := -1
var left_origin := Vector2.ZERO
var right_origin := Vector2.ZERO

var run_pressed := false

func _ready():
    set_process_input(true)
    queue_redraw()

func _input(event):
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < get_viewport().size.x * 0.5:
                if left_touch == -1:
                    left_touch = event.index
                    left_origin = event.position
            else:
                if right_touch == -1:
                    right_touch = event.index
                    right_origin = event.position
        else:
            if event.index == left_touch:
                left_touch = -1
                move_input = Vector2.ZERO
                queue_redraw()

            if event.index == right_touch:
                right_touch = -1
                camera_input = Vector2.ZERO

    elif event is InputEventScreenDrag:
        if event.index == left_touch:
            move_input = (
                event.position - left_origin
            ) / joystick_radius
            move_input = move_input.limit_length(1.0)
            queue_redraw()

        elif event.index == right_touch:
            camera_input = event.relative * 0.008

func _draw():
    var screen = get_viewport().size

    var base = Vector2(110, screen.y - 120)

    draw_circle(
        base, joystick_radius,
        Color(0.2, 0.2, 0.2, 0.35)
    )

    draw_circle(
        base + move_input * joystick_radius,
        25,
        Color(0.8, 0.8, 0.8, 0.8)
    )

    draw_circle(
        Vector2(screen.x - 90, screen.y - 120),
        38,
        Color(0.1, 0.5, 0.9, 0.7)
    )

func get_movement():
    return move_input

func get_camera_input():
    return camera_input
    
