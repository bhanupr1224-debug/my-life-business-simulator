
extends Node3D

func _ready():
    create_world()

func create_world():
    # Ground
    var ground = MeshInstance3D.new()
    var ground_mesh = BoxMesh.new()
    ground_mesh.size = Vector3(100, 1, 100)
    ground.mesh = ground_mesh
    ground.position.y = -0.5
    add_child(ground)

    # Lighting
    var light = DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-50, 30, 0)
    add_child(light)

    # Player
    var player = CharacterBody3D.new()
    player.name = "Player"
    add_child(player)

    var body = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    body.mesh = capsule
    player.add_child(body)

    var camera = Camera3D.new()
    camera.position = Vector3(0, 4, 7)
    camera.rotation_degrees = Vector3(-20, 0, 0)
    player.add_child(camera)
    camera.current = true
    
