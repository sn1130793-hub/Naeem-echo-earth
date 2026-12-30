extends CharacterBody3D
class_name EchoPlayer

signal health_changed(value: float)
signal ammo_changed(magazine: int, reserve: int)
signal died

@export var walk_speed := 5.0
@export var sprint_speed := 8.0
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
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var fire_timer := 0.0
var reload_timer := 0.0
var camera_pitch := -0.12
var is_reloading := false
var is_dead := false

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

func _ready() -> void:
    health = max_health
    magazine = magazine_size
    reserve_ammo = starting_reserve
    add_to_group("player")
    _setup_inputs()
    ammo_changed.emit(magazine, reserve_ammo)
    health_changed.emit(health)
    if not OS.has_feature("android"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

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
    var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = -0.5
    move_and_slide()
    if Input.is_action_pressed("fire") and fire_timer <= 0.0 and not is_reloading:
        shoot()

func shoot() -> void:
    if magazine <= 0:
        reload_weapon()
        return
    fire_timer = fire_rate
    magazine -= 1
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
            object.take_damage(shot_damage)

func reload_weapon() -> void:
    if is_reloading or magazine >= magazine_size or reserve_ammo <= 0 or is_dead:
        return
    is_reloading = true
    reload_timer = reload_seconds

func _finish_reload() -> void:
    var needed := magazine_size - magazine
    var loaded := mini(needed, reserve_ammo)
    magazine += loaded
    reserve_ammo -= loaded
    is_reloading = false
    ammo_changed.emit(magazine, reserve_ammo)

func add_ammo(amount: int) -> void:
    reserve_ammo += amount
    ammo_changed.emit(magazine, reserve_ammo)

func heal(amount: float) -> void:
    health = minf(max_health, health + amount)
    health_changed.emit(health)

func apply_damage(amount: float) -> void:
    if is_dead:
        return
    health = maxf(0.0, health - amount)
    health_changed.emit(health)
    if health <= 0.0:
        is_dead = true
        died.emit()
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
