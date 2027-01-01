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
var left_arm_pivot: Node3D
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var muzzle_light: OmniLight3D
var animation_phase := 0.0
var move_blend := 0.0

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
    # Five distinct, lightweight 3D survivor silhouettes inspired by the supplied team image.
    var jacket_color := Color(0.08, 0.20, 0.42) # Rookie: blue tactical gear
    var accent_color := Color(0.05, 0.62, 1.0)
    var has_mask := true
    var has_scarf := false
    match hero_id:
        "medic":
            jacket_color = Color(0.48, 0.055, 0.075) # red jacket
            accent_color = Color(1.0, 0.18, 0.22)
            has_mask = false
        "scout":
            jacket_color = Color(0.13, 0.14, 0.16) # black and yellow
            accent_color = Color(1.0, 0.72, 0.04)
            has_mask = false
        "vanguard":
            jacket_color = Color(0.24, 0.055, 0.34) # purple tech suit
            accent_color = Color(0.72, 0.16, 1.0)
            has_mask = false
        "engineer":
            jacket_color = Color(0.12, 0.22, 0.12) # olive and green
            accent_color = Color(0.36, 0.82, 0.12)
            has_scarf = true
            has_mask = false
    var jacket := _material(jacket_color, 0.82)
    var trousers := _material(Color(0.075, 0.085, 0.09), 0.92)
    var skin := _material(Color(0.58, 0.39, 0.27), 0.8)
    var gear := _material(Color(0.035, 0.045, 0.055), 0.55, 0.35)
    var accent := _material(accent_color, 0.48, 0.22)
    ($Body as MeshInstance3D).material_override = jacket

    _add_capsule_visual("Head", 0.19, 0.38, Vector3(0, 1.02, 0), skin)
    left_leg_pivot = Node3D.new()
    left_leg_pivot.position = Vector3(-0.19, -0.12, 0)
    add_child(left_leg_pivot)
    _add_capsule_to(left_leg_pivot, "LeftLeg", 0.13, 0.82, Vector3(0, -0.40, 0), trousers)
    right_leg_pivot = Node3D.new()
    right_leg_pivot.position = Vector3(0.19, -0.12, 0)
    add_child(right_leg_pivot)
    _add_capsule_to(right_leg_pivot, "RightLeg", 0.13, 0.82, Vector3(0, -0.40, 0), trousers)

    left_arm_pivot = Node3D.new()
    left_arm_pivot.position = Vector3(-0.49, 0.48, -0.04)
    add_child(left_arm_pivot)
    _add_capsule_to(left_arm_pivot, "LeftArm", 0.105, 0.72, Vector3(0, -0.25, 0), jacket)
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

    # Hero-specific visual signature: shoulder plates, chest insignia and face gear.
    var chest_mark := MeshInstance3D.new()
    var mark_mesh := BoxMesh.new()
    mark_mesh.size = Vector3(0.22, 0.12, 0.035)
    chest_mark.mesh = mark_mesh
    chest_mark.position = Vector3(0.0, 0.48, -0.265)
    chest_mark.material_override = accent
    add_child(chest_mark)
    for side in [-1.0, 1.0]:
        var shoulder := MeshInstance3D.new()
        var shoulder_mesh := BoxMesh.new()
        shoulder_mesh.size = Vector3(0.24, 0.16, 0.28)
        shoulder.mesh = shoulder_mesh
        shoulder.position = Vector3(side * 0.48, 0.48, 0.0)
        shoulder.material_override = accent if hero_id == "vanguard" else gear
        add_child(shoulder)

    if has_mask:
        _add_capsule_visual("FaceMask", 0.145, 0.17, Vector3(0, 0.91, -0.13), gear)
    if has_scarf:
        var scarf := MeshInstance3D.new()
        var scarf_mesh := BoxMesh.new()
        scarf_mesh.size = Vector3(0.48, 0.16, 0.18)
        scarf.mesh = scarf_mesh
        scarf.position = Vector3(0, 0.78, -0.02)
        scarf.material_override = accent
        add_child(scarf)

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

# Lightweight procedural locomotion for the five placeholder survivor meshes.
# This is a gameplay animation pass, not a replacement for a rigged animation set.
func _process(delta: float) -> void:
    if is_dead:
        return
    var planar_speed := Vector2(velocity.x, velocity.z).length()
    var target_blend := clampf(planar_speed / maxf(sprint_speed, 0.1), 0.0, 1.0)
    move_blend = move_toward(move_blend, target_blend, delta * 7.0)
    animation_phase += delta * lerpf(2.0, 10.0, move_blend)
    var stride := sin(animation_phase) * 0.62 * move_blend
    var counter_stride := -stride
    if is_instance_valid(left_leg_pivot):
        left_leg_pivot.rotation.x = stride
    if is_instance_valid(right_leg_pivot):
        right_leg_pivot.rotation.x = counter_stride
    if is_instance_valid(left_arm_pivot):
        left_arm_pivot.rotation.x = -stride * 0.42
    if is_instance_valid(arm_pivot):
        arm_pivot.rotation.x = -0.12 + counter_stride * 0.12
