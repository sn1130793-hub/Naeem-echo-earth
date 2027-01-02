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
var imported_model_animation: AnimationPlayer
var model_action_timer := 0.0
var model_action_name := ""
var camera_home_position := Vector3.ZERO
var camera_home_fov := 75.0
var camera_bob_time := 0.0
var camera_kick := 0.0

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
    camera_home_position = camera_pivot.position
    camera_home_fov = camera.fov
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
    var model_path := "res://assets/characters/hero_%s.glb" % hero_id
    if ResourceLoader.exists(model_path):
        var model_scene := load(model_path) as PackedScene
        if model_scene != null:
            var model := model_scene.instantiate()
            model.name = "AnimatedSurvivor"
            add_child(model)
            ($Body as MeshInstance3D).visible = false
            imported_model_animation = _find_model_animation_player(model)
            _play_model_animation("Idle")
            return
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

func _find_model_animation_player(root: Node) -> AnimationPlayer:
    if root is AnimationPlayer:
        return root as AnimationPlayer
    for child in root.get_children():
        var found := _find_model_animation_player(child)
        if is_instance_valid(found):
            return found
    return null

func _find_model_animation_name(requested: String) -> String:
    if not is_instance_valid(imported_model_animation):
        return ""
    for animation_name in imported_model_animation.get_animation_list():
        var normalized := animation_name.to_lower()
        if normalized == requested.to_lower() or normalized.ends_with("/" + requested.to_lower()) or normalized.ends_with("_" + requested.to_lower()):
            return animation_name
    return ""

func _play_model_animation(requested: String) -> void:
    var animation_name := _find_model_animation_name(requested)
    if animation_name.is_empty():
        return
    if imported_model_animation.current_animation != animation_name:
        imported_model_animation.play(animation_name, 0.12)

func _trigger_model_action(requested: String) -> void:
    var animation_name := _find_model_animation_name(requested)
    if animation_name.is_empty():
        return
    # Automatic fire can call this every 0.18s. Do not restart an action
    # that is already playing, otherwise long authored attack clips never finish.
    if model_action_name == requested and imported_model_animation.is_playing() and imported_model_animation.current_animation == animation_name:
        return
    var clip: Animation = imported_model_animation.get_animation(animation_name)
    model_action_name = requested
    model_action_timer = maxf(clip.length, 0.25)
    imported_model_animation.play(animation_name, 0.06)

# Lightweight procedural locomotion for the five placeholder survivor meshes.
# This is a gameplay animation pass, not a replacement for a rigged animation set.
func _process(delta: float) -> void:
    if is_dead:
        return
    _update_cinematic_motion(delta)
    muzzle_flash_time = maxf(0.0, muzzle_flash_time - delta)
    if is_instance_valid(muzzle_light):
        muzzle_light.light_energy = 4.5 if muzzle_flash_time > 0.0 else 0.0
    if is_instance_valid(imported_model_animation):
        model_action_timer = maxf(0.0, model_action_timer - delta)
        if model_action_timer <= 0.0:
            model_action_name = ""
        var model_speed := Vector2(velocity.x, velocity.z).length()
        var desired_animation := "Reload" if is_reloading else "Idle"
        if not is_reloading and not model_action_name.is_empty():
            desired_animation = model_action_name
        elif not is_reloading and model_speed > 0.2:
            desired_animation = "Run" if model_speed > walk_speed + 0.8 else "Walk"
        _play_model_animation(desired_animation)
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

func _update_cinematic_motion(delta: float) -> void:
    var planar_speed := Vector2(velocity.x, velocity.z).length()
    var moving := planar_speed > 0.18 and is_on_floor()
    var sprinting := Input.is_action_pressed("sprint") and moving and stamina > 0.0
    var target_fov := camera_home_fov + (5.5 if sprinting else 0.0)
    camera.fov = lerpf(camera.fov, target_fov, clampf(delta * 5.0, 0.0, 1.0))
    camera_bob_time += delta * (13.0 if sprinting else 9.0)
    var bob_strength := (0.052 if sprinting else 0.028) if moving else 0.0
    var bob := sin(camera_bob_time) * bob_strength
    camera_pivot.position.y = lerpf(camera_pivot.position.y, camera_home_position.y + bob, clampf(delta * 10.0, 0.0, 1.0))
    camera_kick = move_toward(camera_kick, 0.0, delta * 2.8)
    camera.rotation.x = lerpf(camera.rotation.x, camera_kick, clampf(delta * 16.0, 0.0, 1.0))

# Shared procedural mesh helpers used by the five survivor profiles.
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
    var direction := (global_transform.basis * Vector3(input_dir.x, 0.0, -input_dir.y)).normalized()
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
    _trigger_model_action("Attack")
    muzzle_flash_time = 0.055
    camera_kick = -0.045
    if is_instance_valid(arm_pivot):
        arm_pivot.rotation.x = -0.045
    ammo_changed.emit(magazine, reserve_ammo)
    var origin := camera.global_position
    var target_point := origin + -camera.global_transform.basis.z * 100.0
    var query := PhysicsRayQueryParameters3D.create(origin, target_point)
    query.exclude = [get_rid()]
    query.collide_with_areas = false
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    var tracer_end: Vector3 = hit.position if not hit.is_empty() else target_point
    _spawn_bullet_tracer(origin, tracer_end)
    if not hit.is_empty():
        var object: Object = hit.collider
        if object.has_method("take_damage"):
            var is_headshot: bool = hit.position.y - (object as Node3D).global_position.y >= 0.82 if object is Node3D else false
            object.take_damage(shot_damage, hit.position)
            combat_feedback.emit("HEADSHOT!" if is_headshot else "HIT")
    else:
        combat_feedback.emit("")

func _spawn_bullet_tracer(origin: Vector3, endpoint: Vector3) -> void:
    var tracer := MeshInstance3D.new()
    tracer.name = "ShotTracer"
    var line_mesh := ImmediateMesh.new()
    line_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
    line_mesh.surface_add_vertex(Vector3.ZERO)
    line_mesh.surface_add_vertex(endpoint - origin)
    line_mesh.surface_end()
    var tracer_material := StandardMaterial3D.new()
    tracer_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    tracer_material.albedo_color = Color(1.0, 0.68, 0.28, 0.92)
    tracer_material.emission_enabled = true
    tracer_material.emission = Color(1.0, 0.34, 0.08)
    tracer_material.emission_energy_multiplier = 3.0
    tracer_material.no_depth_test = true
    line_mesh.surface_set_material(0, tracer_material)
    tracer.mesh = line_mesh
    add_child(tracer)
    tracer.global_position = origin
    get_tree().create_timer(0.055).timeout.connect(tracer.queue_free)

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
    if is_dead or amount <= 0.0:
        return
    health = maxf(0.0, health - amount)
    health_changed.emit(health)
    if health <= 0.0:
        is_dead = true
        _play_model_animation("Death")
        died.emit()
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    else:
        _trigger_model_action("Hit")
