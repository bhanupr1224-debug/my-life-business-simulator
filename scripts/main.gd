
extends Node3D


func _ready():

    setup_controls()
    create_world()


func setup_controls():

    add_key("ui_up", KEY_W)
    add_key("ui_down", KEY_S)
    add_key("ui_left", KEY_A)
    add_key("ui_right", KEY_D)

    add_key("run", KEY_SHIFT)
    add_key("jump", KEY_SPACE)


func add_key(action_name: String, key_code: Key):

    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)

    var event = InputEventKey.new()
    event.physical_keycode = key_code

    InputMap.action_add_event(
        action_name,
        event
    )


func create_world():

    # Ground
    var ground_body = StaticBody3D.new()
    ground_body.name = "Ground"

    add_child(ground_body)

    var ground_mesh = MeshInstance3D.new()

    var box = BoxMesh.new()
    box.size = Vector3(100, 1, 100)

    ground_mesh.mesh = box
    ground_mesh.position.y = -0.5

    ground_body.add_child(ground_mesh)

    var ground_collision = CollisionShape3D.new()

    var ground_shape = BoxShape3D.new()
    ground_shape.size = Vector3(100, 1, 100)

    ground_collision.shape = ground_shape
    ground_collision.position.y = -0.5

    ground_body.add_child(ground_collision)

    # Lighting
    var light = DirectionalLight3D.new()

    light.rotation_degrees = Vector3(-50, 30, 0)
    light.shadow_enabled = true

    add_child(light)

    # Player
    var player = CharacterBody3D.new()

    player.name = "Player"
    player.position = Vector3(0, 0.1, 0)

    player.set_script(
        load("res://scripts/player.gd")
    )

    add_child(player)

    # Player Collision
    var collision = CollisionShape3D.new()

    var capsule_shape = CapsuleShape3D.new()
    capsule_shape.radius = 0.4
    capsule_shape.height = 2.0

    collision.shape = capsule_shape
    collision.position.y = 1.0

    player.add_child(collision)

    # Temporary Player Body
    var body = MeshInstance3D.new()

    var capsule = CapsuleMesh.new()
    capsule.radius = 0.4
    capsule.height = 2.0

    body.mesh = capsule
    body.position.y = 1.0

    player.add_child(body)

    # Camera Pivot
    var pivot = Node3D.new()

    pivot.name = "CameraPivot"
    pivot.position = Vector3(0, 1.5, 0)

    player.add_child(pivot)

    # Third Person Camera
    var camera = Camera3D.new()

    camera.name = "Camera3D"
    camera.position = Vector3(0, 1, 6)

    pivot.add_child(camera)

    camera.look_at(
        Vector3(0, 1.5, 0)
    )

    camera.current = true

    # Mobile Controls Layer
    var mobile_layer = CanvasLayer.new()

    mobile_layer.name = "MobileControlsLayer"

    add_child(mobile_layer)

    # Mobile Controls
    var controls = Control.new()

    controls.name = "MobileControls"

    controls.set_script(
        load("res://scripts/mobile_controls.gd")
    )

    mobile_layer.add_child(controls)

    controls.set_anchors_and_offsets_preset(
        Control.PRESET_FULL_RECT
    )
