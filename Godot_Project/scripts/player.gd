extends CharacterBody3D
class_name EchoPlayer

signal health_changed(value: float)
signal ammo_changed(magazine: int, reserve: int)
signal died
signal stamina_changed(value: float, maximum: float)
signal pickup_collected(message: String)
signal combat_feedback(message: String)

@export var walk_speed := 5.0
@export var sprint_speed := 8.0
@export var max_stamina := 100.0
@export var stamina_drain_per_second := 28.0
@export var stamina_regen_per_second := 19.0
@export var max_health := 100.0
@export var shot_damage := 42.0
@export var fire_rate := 0.18
@export var magazine_size := 24
@export var starting_reserve := 120
@export var reload_seconds := 1.45
@export var mouse_sensitivity := 0.0025

var health := 100.0
var magazine := 24
var reserve_ammo := 120
var stamina := 100.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var fire_timer := 0.0
var reload_timer := 0.0
var camera_pitch := -0.12
var is_reloading := false
var is_dead := false
var visual_time := 0.0
var muzzle_flash_time := 0.0
var arm_pivot: Node3D
var muzzle_light: OmniLight3D

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

@export_enum("rookie", "medic", "scout", "vanguard", "engineer") var hero_id := "rookie"

func _ready() -> void:
    _apply_hero_profile()
    health = max_health
    magazine = magazine_size
    reserve_ammo = starting_reserve
    stamina = max_stamina
    add_to_group("player")
    _setup_inputs()
    _build_survivor_visual()
    ammo_changed.emit(magazine, reserve_ammo)
    health_changed.emit(health)
    stamina_changed.emit(stamina, max_stamina)
    if not OS.has_feature("android"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _apply_hero_profile() -> void:
    match hero_id:
        "medic":
            max_health = 125.0
            walk_speed = 4.8
            shot_damage = 38.0
        "scout":
            max_health = 90.0
            walk_speed = 6.2
            sprint_speed = 9.2
            shot_damage = 40.0
        "vanguard":
            max_health = 145.0
            walk_speed = 4.5
            sprint_speed = 7.2
            shot_damage = 48.0
        "engineer":
            max_health = 105.0
            magazine_size = 30
            starting_reserve = 150
            shot_damage = 40.0
        _:
            max_health = 100.0
            shot_damage = 42.0

func _setup_inputs() -> void:
    _add_key_action("move_forward", KEY_W)
    _add_key_action("move_back", KEY_S)
    _add_key_action("move_left", KEY_A)
    _add_key_action("move_right", KEY_D)
    _add_key_action("sprint", KEY_SHIFT)
    _add_key_action("reload", KEY_R)
    _add_key_action("interact", KEY_E)
    _add_mouse_action("fire", MOUSE_BUTTON_LEFT)

func _add_key_action(action: String, key: int) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventKey.new()
    event.physical_keycode = key
    var found := false
    for existing in InputMap.action_get_events(action):
        if existing is InputEventKey and existing.physical_keycode == key:
            found = true
            break
    if not found:
        InputMap.action_add_event(action, event)

func _add_mouse_action(action: String, button: int) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventMouseButton.new()
    event.button_index = button
    if InputMap.action_get_events(action).is_empty():
        InputMap.action_add_event(action, event)

func _build_survivor_visual() -> void:
    var jacket_color := Color(0.16, 0.22, 0.19)
    match hero_id:
        "medic":
            jacket_color = Color(0.12, 0.34, 0.29)
        "scout":
            jacket_color = Color(0.35, 0.28, 0.14)
        "vanguard":
            jacket_color = Color(0.30, 0.12, 0.11)
        "engineer":
            jacket_color = Color(0.12, 0.23, 0.38)
    var jacket := _material(jacket_color, 0.88)
    var trousers := _material(Color(0.12, 0.15, 0.14), 0.92)
    var skin := _material(Color(0.58, 0.39, 0.27), 0.8)
    var gear := _material(Color(0.055, 0.07, 0.065), 0.55, 0.35)
    var body_mesh := $Body as MeshInstance3D
    body_mesh.material_override = jacket
    _add_capsule_visual("Head", 0.19, 0.38, Vector3(0, 1.02, 0), skin)
    _add_capsule_visual("LeftLeg", 0.13, 0.82, Vector3(-0.19, -0.52, 0), trousers)
    _add_capsule_visual("RightLeg", 0.13, 0.82, Vector3(0.19, -0.52, 0), trousers)
    _add_capsule_visual("LeftArm", 0.105, 0.72, Vector3(-0.49, 0.23, -0.04), jacket)
    arm_pivot = Node3D.new()
    arm_pivot.position = Vector3(0.34, 0.43, -0.18)
    add_child(arm_pivot)
    _add_capsule_to(arm_pivot, "RightArm", 0.105, 0.72, Vector3(0.08, -0.12, -0.1), jacket)
    var pack := MeshInstance3D.new()
    var pack_mesh := BoxMesh.new()
    pack_mesh.size = Vector3(0.48, 0.62, 0.22)
    pack.mesh = pack_mesh
    pack.position = Vector3(0, 0.05, 0.32)
    pack.material_override = gear
    add_child(pack)
    var rifle := MeshInstance3D.new()
    var rifle_mesh := BoxMesh.new()
    rifle_mesh.size = Vector3(0.13, 0.13, 0.95)
    rifle.mesh = rifle_mesh
    rifle.position = Vector3(0.08, -0.13, -0.62)
    rifle.material_override = gear
    arm_pivot.add_child(rifle)
    var barrel := MeshInstance3D.new()
    var barrel_mesh := CylinderMesh.new()
    barrel_mesh.top_radius = 0.035
    barrel_mesh.bottom_radius = 0.035
    barrel_mesh.height = 0.32
    barrel.mesh = barrel_mesh
    barrel.rotation.x = PI / 2.0
    barrel.position = Vector3(0.08, -0.13, -1.2)
    barrel.material_override = gear
    arm_pivot.add_child(barrel)
    muzzle_light = OmniLight3D.new()
    muzzle_light.light_color = Color(1.0, 0.58, 0.18)
    muzzle_light.light_energy = 0.0
    muzzle_light.omni_range = 4.0
    muzzle_light.position = Vector3(0.08, -0.13, -1.28)
    arm_pivot.add_child(muzzle_light)

func _material(color: Color, roughness: float, metallic := 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    material.metallic = metallic
    return material

func _add_capsule_visual(node_name: String, radius: float, height: float, at: Vector3, material: Material) -> void:
    _add_capsule_to(self, node_name, radius, height, at, material)

func _add_capsule_to(parent: Node3D, node_name: String, radius: float, height: float, at: Vector3, material: Material) -> void:
    var mesh_node := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh_node.mesh = mesh
    mesh_node.name = node_name
    mesh_node.position = at
    mesh_node.material_override = material
    parent.add_child(mesh_node)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_camera(event.relative)
    elif event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.38:
        _rotate_camera(event.relative)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _rotate_camera(relative: Vector2) -> void:
    rotate_y(-relative.x * mouse_sensitivity)
    camera_pitch = clampf(camera_pitch - relative.y * mouse_sensitivity, -0.85, 0.55)
    camera_pivot.rotation.x = camera_pitch

func _process(delta: float) -> void:
    visual_time += delta
    muzzle_flash_time = maxf(0.0, muzzle_flash_time - delta)
    if is_instance_valid(muzzle_light):
        muzzle_light.light_energy = 3.5 if muzzle_flash_time > 0.0 else 0.0
    if is_instance_valid(arm_pivot) and not is_reloading:
        arm_pivot.rotation.x = lerpf(arm_pivot.rotation.x, 0.0, delta * 8.0)

func _physics_process(delta: float) -> void:
    if is_dead:
        return
    fire_timer = maxf(0.0, fire_timer - delta)
    if is_reloading:
        reload_timer -= delta
        if reload_timer <= 0.0:
            _finish_reload()
    if Input.is_action_just_pressed("reload"):
        reload_weapon()
    var input_dir := Input.get_vector("move_left", "move_right", "move_back", "move_forward")
    var direction := (global_transform.basis * Vector3(input_dir.x, 0, -input_dir.y)).normalized()
    if direction.length() > 0.05:
        var target_yaw := atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, 9.0 * delta)
    var sprinting := Input.is_action_pressed("sprint") and direction.length() > 0.05 and stamina > 0.0
    if sprinting:
        stamina = maxf(0.0, stamina - stamina_drain_per_second * delta)
    else:
        stamina = minf(max_stamina, stamina + stamina_regen_per_second * delta)
    stamina_changed.emit(stamina, max_stamina)
    var speed := sprint_speed if sprinting else walk_speed
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = -0.5
    move_and_slide()
    if is_instance_valid(arm_pivot) and direction.length() > 0.05:
        arm_pivot.rotation.x = sin(visual_time * (12.0 if speed == sprint_speed else 8.0)) * 0.035
    if Input.is_action_pressed("fire") and fire_timer <= 0.0 and not is_reloading:
        shoot()

func shoot() -> void:
    if magazine <= 0:
        if reserve_ammo > 0:
            reload_weapon()
        else:
            combat_feedback.emit("OUT OF AMMO")
            fire_timer = 0.5
        return
    fire_timer = fire_rate
    magazine -= 1
    muzzle_flash_time = 0.055
    if is_instance_valid(arm_pivot):
        arm_pivot.rotation.x = -0.045
    ammo_changed.emit(magazine, reserve_ammo)
    var origin := camera.global_position
    var target := origin + -camera.global_transform.basis.z * 100.0
    var query := PhysicsRayQueryParameters3D.create(origin, target)
    query.exclude = [get_rid()]
    query.collide_with_areas = false
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty():
        var object: Object = hit.collider
        if object.has_method("take_damage"):
            object.take_damage(shot_damage, hit.position)

func reload_weapon() -> void:
    if is_reloading or magazine >= magazine_size or is_dead:
        return
    if reserve_ammo <= 0:
        combat_feedback.emit("NO AMMO")
        return
    is_reloading = true
    reload_timer = reload_seconds
    combat_feedback.emit("RELOADING...")
    if is_instance_valid(arm_pivot):
        arm_pivot.rotation.x = -0.65

func _finish_reload() -> void:
    var needed := magazine_size - magazine
    var loaded := mini(needed, reserve_ammo)
    magazine += loaded
    reserve_ammo -= loaded
    is_reloading = false
    if is_instance_valid(arm_pivot):
        arm_pivot.rotation.x = 0.0
    ammo_changed.emit(magazine, reserve_ammo)
    combat_feedback.emit("RELOAD COMPLETE")

func add_ammo(amount: int) -> void:
    if amount <= 0:
        return
    reserve_ammo += amount
    ammo_changed.emit(magazine, reserve_ammo)
    pickup_collected.emit("+%d AMMO" % amount)

func heal(amount: float) -> void:
    if amount <= 0.0 or health >= max_health:
        return
    var previous_health := health
    health = minf(max_health, health + amount)
    health_changed.emit(health)
    var recovered := roundi(health - previous_health)
    if recovered > 0:
        pickup_collected.emit("+%d HEALTH" % recovered)

func apply_damage(amount: float) -> void:
    if is_dead:
        return
    health = maxf(0.0, health - amount)
    health_changed.emit(health)
    if health <= 0.0:
        is_dead = true
        died.emit()
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
