extends CharacterBody3D
class_name EchoZombie

signal killed
signal boss_health_changed(current: float, maximum: float)
signal boss_enraged

@export var max_health := 100.0
@export var move_speed := 2.3
@export var attack_range := 1.65
@export var attack_damage := 10.0
@export var attack_cooldown := 1.15
@export var avoidance_distance := 2.8
@export var separation_radius := 1.35
@export var hit_stun_duration := 0.22
@export var hit_knockback_force := 1.35

var health := 100.0
@export var is_boss := false
@export_range(0, 2) var archetype := 0 # 0: walker, 1: runner, 2: brute
var attack_timer := 0.0
var attack_windup_timer := 0.0
var attack_windup_target: Node3D
var target: Node3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var anim_time := 0.0
var body_visual: MeshInstance3D
var left_arm: MeshInstance3D
var right_arm: MeshInstance3D
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D
var hit_flash := 0.0
var model_action_timer := 0.0
var model_action_name := ''
var is_dying := false
var death_cleanup_timer := 0.0
var base_material: StandardMaterial3D
var body_material: StandardMaterial3D
var flash_material: StandardMaterial3D
var steering_side := 1.0
var stuck_timer := 0.0
var last_position := Vector3.ZERO
@export var steering_refresh_interval := 0.16
var steering_refresh_timer := 0.0
var imported_model_animation: AnimationPlayer
var cached_steering := Vector3.ZERO
var hit_stun_timer := 0.0
var boss_is_enraged := false

func _ready() -> void:
    # Wave variants use the same rigged infected model but distinct combat profiles.
    if not is_boss:
        match archetype:
            1: # Runner: fast, fragile, lower damage.
                move_speed *= 1.55
                max_health *= 0.68
                attack_damage *= 0.85
                attack_cooldown *= 0.88
                scale = Vector3.ONE * 0.88
            2: # Brute: slow, durable, heavy hits.
                move_speed *= 0.72
                max_health *= 1.8
                attack_damage *= 1.3
                attack_cooldown *= 1.18
                scale = Vector3.ONE * 1.22
    health = max_health
    target = get_tree().get_first_node_in_group("player") as Node3D
    add_to_group("zombies")
    last_position = global_position
    # Spread obstacle-ray refreshes across frames instead of making every zombie
    # perform its steering queries on the same frame (helps mobile CPU spikes).
    steering_refresh_timer = randf_range(0.0, steering_refresh_interval)
    if is_boss:
        scale = Vector3.ONE * 1.45
    _build_zombie_visual()

func _build_zombie_visual() -> void:
    var model_path := "res://assets/characters/boss_brute.glb" if is_boss else "res://assets/characters/zombie_walker.glb"
    if ResourceLoader.exists(model_path):
        var model_scene := load(model_path) as PackedScene
        if model_scene != null:
            var model := model_scene.instantiate()
            model.name = "AnimatedInfected"
            add_child(model)
            if not is_boss and archetype != 0:
                _apply_archetype_tint(model)
            ($Body as MeshInstance3D).visible = false
            imported_model_animation = _find_model_animation_player(model)
            _play_model_animation("Run")
            return
    base_material = StandardMaterial3D.new()
    base_material.albedo_color = Color(0.24, 0.34, 0.23) if not is_boss else Color(0.34, 0.075, 0.045)
    base_material.roughness = 0.96
    var torn_cloth := StandardMaterial3D.new()
    torn_cloth.albedo_color = Color(0.12, 0.105, 0.09) if not is_boss else Color(0.16, 0.035, 0.025)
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
    left_leg = _add_capsule("LeftLeg", 0.14, 0.8, Vector3(-0.2, -0.52, 0), torn_cloth)
    right_leg = _add_capsule("RightLeg", 0.14, 0.8, Vector3(0.2, -0.52, 0), torn_cloth)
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

func _apply_archetype_tint(root: Node) -> void:
    # Duplicate imported materials per instance so variants never recolor one another.
    var tint := Color(0.68, 0.88, 1.18) if archetype == 1 else Color(1.18, 0.72, 0.48)
    _tint_model_meshes(root, tint)

func _tint_model_meshes(node: Node, tint: Color) -> void:
    if node is MeshInstance3D:
        var mesh_instance := node as MeshInstance3D
        if mesh_instance.mesh != null:
            for surface_index in range(mesh_instance.mesh.get_surface_count()):
                var source_material := mesh_instance.get_active_material(surface_index)
                if source_material is StandardMaterial3D:
                    var variant_material := (source_material as StandardMaterial3D).duplicate() as StandardMaterial3D
                    variant_material.albedo_color = variant_material.albedo_color * tint
                    mesh_instance.set_surface_override_material(surface_index, variant_material)
    for child in node.get_children():
        _tint_model_meshes(child, tint)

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
    if is_dying:
        death_cleanup_timer = maxf(0.0, death_cleanup_timer - delta)
        if death_cleanup_timer <= 0.0:
            queue_free()
        return
    if model_action_timer > 0.0:
        model_action_timer = maxf(0.0, model_action_timer - delta)
        if model_action_timer <= 0.0:
            model_action_name = ""
    if is_instance_valid(imported_model_animation):
        var desired_animation := model_action_name
        if desired_animation.is_empty():
            desired_animation = "Run" if Vector2(velocity.x, velocity.z).length() > 0.12 else "Idle"
        _play_model_animation(desired_animation)
    hit_flash = maxf(0.0, hit_flash - delta)
    if is_instance_valid(body_visual):
        body_visual.position.y = sin(anim_time * 7.0) * 0.025
        body_visual.material_override = flash_material if hit_flash > 0.0 else body_material
    if is_instance_valid(left_arm) and is_instance_valid(right_arm):
        var attack_pose := 0.45 if is_instance_valid(target) and global_position.distance_to(target.global_position) < attack_range + 0.4 else 0.0
        left_arm.rotation.x = sin(anim_time * 6.0) * 0.12 - attack_pose
        right_arm.rotation.x = -sin(anim_time * 6.0) * 0.12 - attack_pose
    var movement_blend := clampf(Vector2(velocity.x, velocity.z).length() / maxf(move_speed, 0.01), 0.0, 1.0)
    var gait := sin(anim_time * 8.0) * 0.48 * movement_blend
    if is_instance_valid(left_leg) and is_instance_valid(right_leg):
        left_leg.rotation.x = gait
        right_leg.rotation.x = -gait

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

func _model_animation_length(requested: String, fallback: float) -> float:
    var animation_name := _find_model_animation_name(requested)
    if animation_name.is_empty():
        return fallback
    var clip: Animation = imported_model_animation.get_animation(animation_name)
    return maxf(clip.length, fallback)

func _play_model_animation(requested: String) -> void:
    var animation_name := _find_model_animation_name(requested)
    if animation_name.is_empty():
        return
    if imported_model_animation.current_animation != animation_name:
        imported_model_animation.play(animation_name, 0.18)

func _physics_process(delta: float) -> void:
    if is_dying:
        velocity = Vector3.ZERO
        return
    attack_timer = maxf(0.0, attack_timer - delta)
    if not is_instance_valid(target):
        target = get_tree().get_first_node_in_group("player") as Node3D
        return

    if hit_stun_timer > 0.0:
        hit_stun_timer = maxf(0.0, hit_stun_timer - delta)
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 2.5 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 2.5 * delta)
        if not is_on_floor():
            velocity.y -= gravity * delta
        else:
            velocity.y = -0.4
        move_and_slide()
        return

    var offset := target.global_position - global_position
    offset.y = 0.0
    var distance := offset.length()
    if distance > attack_range:
        var desired := offset.normalized()
        if steering_refresh_timer <= 0.0:
            cached_steering = _avoid_obstacles(desired) + _separation_force() * 0.85
            steering_refresh_timer = steering_refresh_interval
        else:
            steering_refresh_timer = maxf(0.0, steering_refresh_timer - delta)
        var steer := cached_steering
        steer.y = 0.0
        if steer.length_squared() < 0.01:
            steer = desired
        steer = steer.normalized()
        velocity.x = move_toward(velocity.x, steer.x * move_speed, move_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, steer.z * move_speed, move_speed * 5.0 * delta)
        if steer.length() > 0.1:
            look_at(global_position + steer, Vector3.UP)
    else:
        steering_refresh_timer = 0.0
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
        if attack_windup_timer > 0.0:
            attack_windup_timer = maxf(0.0, attack_windup_timer - delta)
            if attack_windup_timer <= 0.0:
                # Resolve the hit at the end of the attack wind-up, not when
                # the animation starts, so players get a readable dodge window.
                if is_instance_valid(attack_windup_target) and attack_windup_target == target and global_position.distance_to(target.global_position) <= attack_range + 0.25 and target.has_method("apply_damage"):
                    target.apply_damage(attack_damage)
                attack_windup_target = null
        elif attack_timer <= 0.0 and target.has_method("apply_damage"):
            attack_timer = attack_cooldown
            attack_windup_timer = 0.30 if not is_boss else 0.42
            attack_windup_target = target
            model_action_name = "Attack"
            model_action_timer = _model_animation_length("Attack", 0.58)

    if global_position.distance_to(last_position) < 0.035 and distance > attack_range + 0.5:
        stuck_timer += delta
        if stuck_timer > 0.7:
            steering_side *= -1.0
            stuck_timer = 0.0
    else:
        stuck_timer = 0.0
    last_position = global_position

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = -0.4
    move_and_slide()

func _avoid_obstacles(desired: Vector3) -> Vector3:
    var space := get_world_3d().direct_space_state
    var side := Vector3(desired.z, 0.0, -desired.x).normalized()
    var directions: Array[Vector3] = [
        desired,
        (desired + side * 0.65).normalized(),
        (desired - side * 0.65).normalized(),
        (desired + side * 1.25).normalized(),
        (desired - side * 1.25).normalized()
    ]
    var best_direction := desired
    var best_score := -INF
    for i in range(directions.size()):
        var direction: Vector3 = directions[i]
        var clearance := avoidance_distance
        for height in [0.45, 1.15]:
            var origin: Vector3 = global_position + Vector3.UP * height
            var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * avoidance_distance)
            query.exclude = [get_rid()]
            query.collision_mask = 1
            var hit := space.intersect_ray(query)
            if not hit.is_empty():
                clearance = minf(clearance, origin.distance_to(hit.position))
        var alignment := direction.dot(desired)
        var side_preference := direction.dot(side) * steering_side
        var score := clearance / avoidance_distance * 2.4 + alignment * 1.25 + side_preference * 0.08
        if score > best_score:
            best_score = score
            best_direction = direction
    return best_direction

func _separation_force() -> Vector3:
    var force := Vector3.ZERO
    for other in get_tree().get_nodes_in_group("zombies"):
        if other == self or not is_instance_valid(other):
            continue
        var away: Vector3 = global_position - other.global_position
        away.y = 0.0
        var distance_squared := away.length_squared()
        if distance_squared > 0.0001 and distance_squared < separation_radius * separation_radius:
            var distance := sqrt(distance_squared)
            force += away / distance * (1.0 - distance / separation_radius)
    return force

func _spawn_damage_number(amount: float, hit_position: Vector3, is_headshot: bool) -> void:
    if hit_position == Vector3.ZERO:
        return
    var number := Label3D.new()
    number.text = "%d%s" % [roundi(amount), "  HEADSHOT" if is_headshot else ""]
    number.font_size = 42 if is_headshot else 32
    number.pixel_size = 0.008
    number.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    number.no_depth_test = true
    number.outline_size = 9
    number.outline_modulate = Color(0.025, 0.018, 0.012, 0.95)
    number.modulate = Color(1.0, 0.78, 0.22) if is_headshot else Color(1.0, 0.96, 0.88)
    add_child(number)
    number.global_position = hit_position + Vector3(0.0, 0.18, 0.0)
    var tween := create_tween().set_parallel(true)
    tween.tween_property(number, "global_position", number.global_position + Vector3(0.0, 0.95, 0.0), 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    tween.tween_property(number, "modulate:a", 0.0, 0.72).set_delay(0.18)
    tween.chain().tween_callback(number.queue_free)

func take_damage(amount: float, hit_position: Vector3 = Vector3.ZERO) -> void:
    if amount <= 0.0 or is_dying:
        return
    # Reward accurate upper-body/head shots without changing the base weapon balance.
    var is_headshot := hit_position != Vector3.ZERO and hit_position.y - global_position.y >= 0.82
    var final_damage := amount * (2.25 if is_headshot else 1.0)
    _spawn_damage_number(final_damage, hit_position, is_headshot)
    health -= final_damage
    if is_boss:
        if not boss_is_enraged and health <= max_health * 0.5:
            boss_is_enraged = true
            move_speed *= 1.35
            attack_damage *= 1.25
            attack_cooldown = maxf(0.62, attack_cooldown * 0.72)
            hit_stun_duration *= 0.8
            boss_enraged.emit()
        boss_health_changed.emit(maxf(0.0, health), max_health)
    hit_flash = 0.12
    if is_instance_valid(target):
        var knockback_direction := global_position - target.global_position
        knockback_direction.y = 0.0
        if knockback_direction.length_squared() > 0.001:
            velocity += knockback_direction.normalized() * hit_knockback_force * (0.7 if is_boss else 1.0)
            velocity.y = maxf(velocity.y, 0.18)
    hit_stun_timer = maxf(hit_stun_timer, hit_stun_duration * (1.25 if is_boss else 1.0))
    # A clean hit interrupts a wind-up and prevents a delayed strike after stun.
    attack_windup_timer = 0.0
    attack_windup_target = null
    if is_instance_valid(imported_model_animation):
        model_action_name = "Hit"
        model_action_timer = _model_animation_length("Hit", 0.32)
    if health <= 0.0 and not is_dying:
        is_dying = true
        model_action_name = "Death"
        model_action_timer = _model_animation_length("Death", 1.0)
        death_cleanup_timer = maxf(death_cleanup_timer, model_action_timer + 0.2)
        if is_instance_valid(imported_model_animation):
            _play_model_animation("Death")
        killed.emit()
        death_cleanup_timer = 1.35
