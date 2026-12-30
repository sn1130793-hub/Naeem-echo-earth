extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ZOMBIE_SCENE := preload("res://scenes/zombie.tscn")
const HUD_SCRIPT := preload("res://scripts/hud.gd")

var player: EchoPlayer
var hud: EchoHUD
var wave := 1
var kills := 0
var spawn_clock := 0.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.randomize()
    _build_environment()
    _build_city()
    player = PLAYER_SCENE.instantiate() as EchoPlayer
    add_child(player)
    player.global_position = Vector3(0, 1, 0)
    var hud_layer := CanvasLayer.new()
    hud_layer.set_script(HUD_SCRIPT)
    add_child(hud_layer)
    hud = hud_layer as EchoHUD
    player.health_changed.connect(_on_health_changed)
    _spawn_wave()

func _process(delta: float) -> void:
    if get_tree().get_nodes_in_group("zombies").is_empty():
        spawn_clock += delta
        if spawn_clock >= 4.0:
            spawn_clock = 0.0
            wave += 1
            _spawn_wave()
    if is_instance_valid(hud) and is_instance_valid(player):
        hud.set_status(player.health, wave, kills)

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.045, 0.065, 0.06)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.55, 0.62, 0.58)
    environment.ambient_light_energy = 0.65
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world.environment = environment
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)

func _build_city() -> void:
    var ground := StaticBody3D.new()
    ground.name = "Ground"
    ground.position.y = -0.55
    var ground_shape := CollisionShape3D.new()
    var floor_box := BoxShape3D.new()
    floor_box.size = Vector3(180, 1, 180)
    ground_shape.shape = floor_box
    ground.add_child(ground_shape)
    var ground_mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(180, 180)
    ground_mesh.mesh = plane
    var ground_mat := StandardMaterial3D.new()
    ground_mat.albedo_color = Color(0.15, 0.19, 0.16)
    ground_mat.roughness = 0.96
    ground_mesh.material_override = ground_mat
    ground.add_child(ground_mesh)
    add_child(ground)

    for x in range(-4, 5):
        for z in range(-4, 5):
            if abs(x) < 2 and abs(z) < 2:
                continue
            if rng.randf() < 0.28:
                continue
            var height := rng.randf_range(5.0, 17.0)
            var width := rng.randf_range(5.0, 9.0)
            var depth := rng.randf_range(5.0, 9.0)
            _add_building(Vector3(x * 18.0, height * 0.5, z * 18.0), Vector3(width, height, depth))

func _add_building(at: Vector3, dimensions: Vector3) -> void:
    var building := StaticBody3D.new()
    building.position = at
    var shape_node := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = dimensions
    shape_node.shape = shape
    building.add_child(shape_node)
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    mesh_node.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(rng.randf_range(0.16, 0.3), rng.randf_range(0.18, 0.29), rng.randf_range(0.17, 0.25))
    material.roughness = 0.9
    mesh_node.material_override = material
    building.add_child(mesh_node)
    add_child(building)

func _spawn_wave() -> void:
    var amount := 5 + (wave - 1) * 2
    for i in range(amount):
        var zombie := ZOMBIE_SCENE.instantiate() as EchoZombie
        add_child(zombie)
        var angle := rng.randf_range(0.0, TAU)
        var distance := rng.randf_range(18.0, 34.0)
        zombie.global_position = Vector3(cos(angle) * distance, 1.0, sin(angle) * distance)
        zombie.killed.connect(_on_zombie_killed)

func _on_zombie_killed() -> void:
    kills += 1

func _on_health_changed(_value: float) -> void:
    if is_instance_valid(hud):
        hud.set_status(player.health, wave, kills)
