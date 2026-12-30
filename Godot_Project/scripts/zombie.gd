extends CharacterBody3D
class_name EchoZombie

signal killed

@export var max_health := 100.0
@export var move_speed := 2.3
@export var attack_range := 1.65
@export var attack_damage := 10.0
@export var attack_cooldown := 1.15

var health := 100.0
var attack_timer := 0.0
var target: Node3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var anim_time := 0.0
var body_visual: MeshInstance3D
var left_arm: MeshInstance3D
var right_arm: MeshInstance3D
var hit_flash := 0.0
var base_material: StandardMaterial3D
var body_material: StandardMaterial3D
var flash_material: StandardMaterial3D

func _ready() -> void:
    health = max_health
    target = get_tree().get_first_node_in_group("player") as Node3D
    add_to_group("zombies")
    _build_zombie_visual()

func _build_zombie_visual() -> void:
    base_material = StandardMaterial3D.new()
    base_material.albedo_color = Color(0.24, 0.34, 0.23)
    base_material.roughness = 0.96
    var torn_cloth := StandardMaterial3D.new()
    torn_cloth.albedo_color = Color(0.12, 0.105, 0.09)
    torn_cloth.roughness = 0.98
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.38, 0.46, 0.29)
    skin.roughness = 0.9
    var body := $Body as MeshInstance3D
    body.material_override = torn_cloth
    body_material = torn_cloth
    flash_material = StandardMaterial3D.new()
    flash_material.albedo_color = Color(0.9, 0.8, 0.72)
    flash_material.roughness = 0.8
    body_visual = body
    _add_capsule("Head", 0.2, 0.38, Vector3(0, 1.03, 0), skin)
    left_arm = _add_capsule("LeftArm", 0.11, 0.72, Vector3(-0.5, 0.28, -0.08), base_material)
    right_arm = _add_capsule("RightArm", 0.11, 0.72, Vector3(0.5, 0.28, -0.08), base_material)
    _add_capsule("LeftLeg", 0.14, 0.8, Vector3(-0.2, -0.52, 0), torn_cloth)
    _add_capsule("RightLeg", 0.14, 0.8, Vector3(0.2, -0.52, 0), torn_cloth)
    var eye_material := StandardMaterial3D.new()
    eye_material.albedo_color = Color(0.9, 0.08, 0.025)
    eye_material.emission_enabled = true
    eye_material.emission = Color(0.8, 0.025, 0.005)
    for eye_x in [-0.075, 0.075]:
        var eye := MeshInstance3D.new()
        var eye_mesh := SphereMesh.new()
        eye_mesh.radius = 0.035
        eye_mesh.height = 0.07
        eye.mesh = eye_mesh
        eye.position = Vector3(eye_x, 1.08, -0.185)
        eye.material_override = eye_material
        add_child(eye)

func _add_capsule(node_name: String, radius: float, height: float, at: Vector3, material: Material) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = node_name
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    node.mesh = mesh
    node.position = at
    node.material_override = material
    add_child(node)
    return node

func _process(delta: float) -> void:
    anim_time += delta
    hit_flash = maxf(0.0, hit_flash - delta)
    if is_instance_valid(body_visual):
        body_visual.position.y = sin(anim_time * 7.0) * 0.025
        body_visual.material_override = flash_material if hit_flash > 0.0 else body_material
    if is_instance_valid(left_arm) and is_instance_valid(right_arm):
        var attack_pose := 0.45 if is_instance_valid(target) and global_position.distance_to(target.global_position) < attack_range + 0.4 else 0.0
        left_arm.rotation.x = sin(anim_time * 6.0) * 0.12 - attack_pose
        right_arm.rotation.x = -sin(anim_time * 6.0) * 0.12 - attack_pose

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    if not is_instance_valid(target):
        target = get_tree().get_first_node_in_group("player") as Node3D
        return
    var offset := target.global_position - global_position
    offset.y = 0
    var distance := offset.length()
    if distance > attack_range:
        var direction := offset.normalized()
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
        if direction.length() > 0.1:
            look_at(global_position + direction, Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
        if attack_timer <= 0.0 and target.has_method("apply_damage"):
            target.apply_damage(attack_damage)
            attack_timer = attack_cooldown
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = -0.4
    move_and_slide()

func take_damage(amount: float) -> void:
    health -= amount
    hit_flash = 0.12
    if health <= 0.0:
        killed.emit()
        queue_free()
