extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ZOMBIE_SCENE := preload("res://scenes/zombie.tscn")
const HUD_SCRIPT := preload("res://scripts/hud.gd")
const LOOT_SCRIPT := preload("res://scripts/loot.gd")

var player: EchoPlayer
var hud: EchoHUD
var wave := 1
var kills := 0
var spawn_clock := 0.0
var rng := RandomNumberGenerator.new()
var game_over := false
var intermission_reward_granted := false

var match_started := false

func _ready() -> void:
    rng.randomize()
    _build_environment()
    _build_city()
    _show_hero_select()

func _show_hero_select() -> void:
    var selector := CanvasLayer.new()
    selector.set_script(load("res://scripts/hero_select.gd"))
    add_child(selector)
    selector.hero_selected.connect(_start_game)

func _start_game(hero_id: String) -> void:
    if match_started:
        return
    match_started = true
    player = PLAYER_SCENE.instantiate() as EchoPlayer
    player.hero_id = hero_id
    add_child(player)
    player.global_position = Vector3(0, 1, 0)
    var hud_layer := CanvasLayer.new()
    hud_layer.set_script(HUD_SCRIPT)
    add_child(hud_layer)
    hud = hud_layer as EchoHUD
    player.health_changed.connect(_on_health_changed)
    player.stamina_changed.connect(_on_stamina_changed)
    player.ammo_changed.connect(_on_ammo_changed)
    player.pickup_collected.connect(_on_pickup_collected)
    player.combat_feedback.connect(_on_combat_feedback)
    player.died.connect(_on_player_died)
    hud.restart_requested.connect(_restart_game)
    hud.pause_changed.connect(_on_pause_changed)
    _spawn_loot()
    _spawn_wave()

func _process(delta: float) -> void:
    if game_over or not match_started:
        return
    var remaining_hostiles := get_tree().get_nodes_in_group("zombies").size()
    if remaining_hostiles == 0:
        if not intermission_reward_granted and is_instance_valid(player):
            # Reward each cleared wave once, during the safe intermission.
            intermission_reward_granted = true
            player.reserve_ammo += 24
            player.health = minf(player.max_health, player.health + 10.0)
            player.ammo_changed.emit(player.magazine, player.reserve_ammo)
            player.health_changed.emit(player.health)
            player.pickup_collected.emit("WAVE CLEARED: +24 AMMO, +10 HEALTH")
        if is_instance_valid(hud):
            hud.set_objective("AREA SECURED — PREPARE FOR THE NEXT WAVE")
        spawn_clock += delta
        if is_instance_valid(hud):
            hud.set_intermission(5.0 - spawn_clock)
        if spawn_clock >= 5.0:
            spawn_clock = 0.0
            wave += 1
            intermission_reward_granted = false
            _spawn_wave()
            if wave % 2 == 0:
                _spawn_loot()
    elif is_instance_valid(hud):
        hud.set_intermission(0.0)
        hud.set_objective(_get_hostile_objective(get_tree().get_nodes_in_group("zombies")))
    if is_instance_valid(hud) and is_instance_valid(player):
        hud.set_status(player.health, wave, kills, remaining_hostiles, player.max_health)
        hud.set_stamina(player.stamina, player.max_stamina)


func _get_hostile_objective(hostiles: Array) -> String:
    var boss_alive := false
    var valid_hostile_count := 0
    for hostile in hostiles:
        if not is_instance_valid(hostile):
            continue
        valid_hostile_count += 1
        if hostile.get("is_boss") == true:
            boss_alive = true
    if boss_alive:
        return "BOSS OBJECTIVE: DEFEAT THE MUTANT — %d HOSTILES REMAIN" % valid_hostile_count
    return "OBJECTIVE: ELIMINATE ALL HOSTILES — %d REMAINING" % valid_hostile_count

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.035, 0.052, 0.055)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.55, 0.62, 0.66)
    environment.ambient_light_energy = 0.72
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.tonemap_exposure = 1.05
    environment.glow_enabled = true
    environment.glow_intensity = 0.42
    environment.glow_bloom = 0.08
    environment.glow_strength = 0.85
    environment.ssao_enabled = true
    environment.ssao_radius = 1.35
    environment.ssao_intensity = 2.1
    environment.ssao_power = 1.35
    environment.ssil_enabled = true
    environment.ssil_radius = 4.0
    environment.ssil_intensity = 0.55
    environment.adjustment_enabled = true
    environment.adjustment_brightness = 1.02
    environment.adjustment_contrast = 1.12
    environment.adjustment_saturation = 0.88
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.22, 0.28, 0.27)
    environment.fog_density = 0.006
    environment.fog_sky_affect = 0.18
    environment.volumetric_fog_enabled = true
    environment.volumetric_fog_density = 0.025
    environment.volumetric_fog_albedo = Color(0.24, 0.29, 0.27)
    environment.volumetric_fog_length = 72.0
    world.environment = environment
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42, -32, 0)
    sun.light_energy = 1.45
    sun.light_angular_distance = 0.55
    sun.shadow_blur = 1.4
    sun.shadow_enabled = true
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
    add_child(sun)

func _build_city() -> void:
    var ground := StaticBody3D.new()
    ground.name = "Ground"
    ground.position.y = -0.55
    ground.collision_layer = 1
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
    ground_mat.albedo_color = Color(0.12, 0.15, 0.15)
    ground_mat.roughness = 0.96
    ground_mesh.material_override = ground_mat
    ground.add_child(ground_mesh)
    add_child(ground)
    _add_road_markings()
    _add_street_lights()
    _add_wrecked_vehicles()
    _add_city_dressing()
    _add_generated_city_props()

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


func _add_generated_city_props() -> void:
    var asset_path := "res://assets/environment/echo_city_props.glb"
    if not ResourceLoader.exists(asset_path):
        return
    var props_scene := load(asset_path) as PackedScene
    if props_scene == null:
        return
    var props := props_scene.instantiate()
    props.name = "GeneratedCityProps"
    add_child(props)

func _add_road_markings() -> void:
    for lane in range(-4, 5):
        var stripe := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(0.12, 0.025, 180)
        stripe.mesh = mesh
        stripe.position = Vector3(lane * 8.0, -0.035, 0)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.52, 0.48, 0.32, 0.55)
        mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        stripe.material_override = mat
        add_child(stripe)


func _add_street_lights() -> void:
    var pole_material := StandardMaterial3D.new()
    pole_material.albedo_color = Color(0.075, 0.085, 0.08)
    pole_material.metallic = 0.72
    pole_material.roughness = 0.48
    var lamp_material := StandardMaterial3D.new()
    lamp_material.albedo_color = Color(1.0, 0.72, 0.38)
    lamp_material.emission_enabled = true
    lamp_material.emission = Color(1.0, 0.42, 0.12)
    lamp_material.emission_energy_multiplier = 1.8

    for side in [-1.0, 1.0]:
        for z in [-45.0, -15.0, 15.0, 45.0]:
            var pole := MeshInstance3D.new()
            var pole_mesh := CylinderMesh.new()
            pole_mesh.top_radius = 0.075
            pole_mesh.bottom_radius = 0.12
            pole_mesh.height = 5.2
            pole.mesh = pole_mesh
            pole.position = Vector3(side * 13.0, 2.55, z)
            pole.material_override = pole_material
            add_child(pole)

            var arm := MeshInstance3D.new()
            var arm_mesh := BoxMesh.new()
            arm_mesh.size = Vector3(1.35, 0.09, 0.1)
            arm.mesh = arm_mesh
            arm.position = Vector3(side * 12.35, 5.05, z)
            arm.material_override = pole_material
            add_child(arm)

            var lamp := MeshInstance3D.new()
            var lamp_mesh := BoxMesh.new()
            lamp_mesh.size = Vector3(0.62, 0.14, 0.34)
            lamp.mesh = lamp_mesh
            lamp.position = Vector3(side * 11.85, 4.98, z)
            lamp.material_override = lamp_material
            add_child(lamp)

            var light := OmniLight3D.new()
            light.light_color = Color(1.0, 0.62, 0.34)
            light.light_energy = 1.25
            light.omni_range = 12.0
            light.shadow_enabled = false
            light.position = Vector3(side * 11.85, 4.8, z)
            add_child(light)

func _add_building(at: Vector3, dimensions: Vector3) -> void:
    var building := StaticBody3D.new()
    building.position = at
    building.collision_layer = 1
    building.add_to_group("city_buildings")
    building.set_meta("dimensions", dimensions)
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
    material.albedo_color = Color(rng.randf_range(0.12, 0.24), rng.randf_range(0.15, 0.23), rng.randf_range(0.16, 0.22))
    material.roughness = 0.86
    material.metallic = 0.08
    mesh_node.material_override = material
    building.add_child(mesh_node)
    for floor_index in range(1, int(dimensions.y / 3.0)):
        var window_band := MeshInstance3D.new()
        var window_mesh := BoxMesh.new()
        window_mesh.size = Vector3(dimensions.x * 0.72, 0.55, 0.035)
        window_band.mesh = window_mesh
        window_band.position = Vector3(0, -dimensions.y * 0.5 + floor_index * 3.0, -dimensions.z * 0.5 - 0.025)
        var glass := StandardMaterial3D.new()
        glass.albedo_color = Color(0.08, 0.19, 0.22)
        glass.metallic = 0.45
        glass.roughness = 0.22
        window_band.material_override = glass
        building.add_child(window_band)

        var rear_window := MeshInstance3D.new()
        rear_window.mesh = window_mesh
        rear_window.position = Vector3(0, window_band.position.y, dimensions.z * 0.5 + 0.025)
        rear_window.material_override = glass
        building.add_child(rear_window)

        var side_window_mesh := BoxMesh.new()
        side_window_mesh.size = Vector3(0.035, 0.55, dimensions.z * 0.72)
        for side in [-1.0, 1.0]:
            var side_window := MeshInstance3D.new()
            side_window.mesh = side_window_mesh
            side_window.position = Vector3(side * (dimensions.x * 0.5 + 0.025), window_band.position.y, 0)
            side_window.material_override = glass
            building.add_child(side_window)
    add_child(building)


func _add_wrecked_vehicles() -> void:
    var body_materials: Array[StandardMaterial3D] = []
    for color in [Color(0.16, 0.19, 0.18), Color(0.22, 0.14, 0.10), Color(0.12, 0.16, 0.19)]:
        var paint := StandardMaterial3D.new()
        paint.albedo_color = color
        paint.roughness = 0.82
        paint.metallic = 0.28
        body_materials.append(paint)

    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.055, 0.095, 0.10, 0.72)
    glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    glass.roughness = 0.18
    glass.metallic = 0.35

    var rubber := StandardMaterial3D.new()
    rubber.albedo_color = Color(0.025, 0.028, 0.027)
    rubber.roughness = 0.98

    var locations: Array[Vector3] = [
        Vector3(-10.0, 0.0, -27.0),
        Vector3(10.0, 0.0, 27.0),
        Vector3(-27.0, 0.0, 11.0),
        Vector3(27.0, 0.0, -14.0),
        Vector3(-11.0, 0.0, 45.0)
    ]

    for index in range(locations.size()):
        var vehicle := Node3D.new()
        vehicle.name = "AbandonedVehicle_%02d" % (index + 1)
        vehicle.position = locations[index]
        vehicle.rotation.y = [0.12, 2.85, -1.42, 1.68, -0.22][index]

        var vehicle_collision := StaticBody3D.new()
        vehicle_collision.name = "VehicleCollision"
        vehicle_collision.collision_layer = 1
        vehicle_collision.collision_mask = 1
        var vehicle_shape := CollisionShape3D.new()
        var vehicle_box := BoxShape3D.new()
        vehicle_box.size = Vector3(2.05, 1.75, 4.3)
        vehicle_shape.shape = vehicle_box
        vehicle_shape.position = Vector3(0.0, 0.88, 0.0)
        vehicle_collision.add_child(vehicle_shape)
        vehicle.add_child(vehicle_collision)

        var body := MeshInstance3D.new()
        var body_mesh := BoxMesh.new()
        body_mesh.size = Vector3(2.0, 0.68, 4.25)
        body.mesh = body_mesh
        body.position = Vector3(0.0, 0.78, 0.0)
        body.material_override = body_materials[index % body_materials.size()]
        vehicle.add_child(body)

        var cabin := MeshInstance3D.new()
        var cabin_mesh := BoxMesh.new()
        cabin_mesh.size = Vector3(1.72, 0.78, 2.15)
        cabin.mesh = cabin_mesh
        cabin.position = Vector3(0.0, 1.48, -0.12)
        cabin.material_override = body_materials[index % body_materials.size()]
        vehicle.add_child(cabin)

        var windshield := MeshInstance3D.new()
        var windshield_mesh := BoxMesh.new()
        windshield_mesh.size = Vector3(1.56, 0.55, 0.035)
        windshield.mesh = windshield_mesh
        windshield.position = Vector3(0.0, 1.48, -1.22)
        windshield.rotation.x = -0.12
        windshield.material_override = glass
        vehicle.add_child(windshield)

        var rear_glass := MeshInstance3D.new()
        rear_glass.mesh = windshield_mesh
        rear_glass.position = Vector3(0.0, 1.48, 0.98)
        rear_glass.rotation.x = 0.12
        rear_glass.material_override = glass
        vehicle.add_child(rear_glass)

        for side in [-1.0, 1.0]:
            var side_glass := MeshInstance3D.new()
            var side_mesh := BoxMesh.new()
            side_mesh.size = Vector3(0.035, 0.48, 1.65)
            side_glass.mesh = side_mesh
            side_glass.position = Vector3(side * 0.87, 1.5, -0.12)
            side_glass.material_override = glass
            vehicle.add_child(side_glass)

            for axle_z in [-1.32, 1.32]:
                var wheel := MeshInstance3D.new()
                var wheel_mesh := CylinderMesh.new()
                wheel_mesh.top_radius = 0.39
                wheel_mesh.bottom_radius = 0.39
                wheel_mesh.height = 0.24
                wheel.mesh = wheel_mesh
                wheel.rotation.z = PI * 0.5
                wheel.position = Vector3(side * 1.02, 0.48, axle_z)
                wheel.material_override = rubber
                vehicle.add_child(wheel)

        var bumper := MeshInstance3D.new()
        var bumper_mesh := BoxMesh.new()
        bumper_mesh.size = Vector3(2.05, 0.16, 0.18)
        bumper.mesh = bumper_mesh
        bumper.position = Vector3(0.0, 0.48, -2.12)
        bumper.material_override = rubber
        vehicle.add_child(bumper)

        add_child(vehicle)


func _spawn_loot() -> void:
    for i in range(5):
        var pickup := Area3D.new()
        pickup.set_script(LOOT_SCRIPT)
        pickup.loot_type = EchoLoot.LootType.AMMO if i % 2 == 0 else EchoLoot.LootType.MEDKIT
        pickup.amount = 36 if i % 2 == 0 else 25
        add_child(pickup)
        var spawn_point := _find_open_spawn(7.0, 22.0)
        pickup.global_position = Vector3(spawn_point.x, 0.25, spawn_point.z)

func _spawn_wave() -> void:
    var amount := mini(40, 5 + (wave - 1) * 2)
    for i in range(amount):
        _spawn_zombie(false)
    if is_instance_valid(player):
        player.pickup_collected.emit("WAVE %d INCOMING — %d HOSTILES" % [wave, amount])
    if wave % 5 == 0:
        _spawn_zombie(true)
        if is_instance_valid(player):
            player.pickup_collected.emit("BOSS INCOMING — ELIMINATE THE MUTANT")

func _spawn_zombie(is_boss: bool) -> void:
    var zombie := ZOMBIE_SCENE.instantiate() as EchoZombie
    if not is_boss:
        # Introduce specialist infected gradually so early waves remain readable.
        var variant_roll := rng.randf()
        if wave >= 3 and variant_roll < 0.28:
            zombie.archetype = 1 # Runner
        elif wave >= 4 and variant_roll > 0.78:
            zombie.archetype = 2 # Brute
    zombie.move_speed = minf(3.4, 2.15 + wave * 0.045)
    zombie.max_health = 90.0 + wave * 8.0
    zombie.attack_damage = 8.0 + wave * 0.7
    if is_boss:
        zombie.is_boss = true
        zombie.max_health = 650.0 + wave * 35.0
        zombie.move_speed = 1.8
        zombie.attack_damage = 24.0 + wave
        zombie.attack_range = 2.2
    add_child(zombie)
    var spawn_point := _find_open_spawn(22.0, 38.0)
    zombie.global_position = Vector3(spawn_point.x, 1.0, spawn_point.z)
    zombie.killed.connect(_on_zombie_killed)
    if is_boss and is_instance_valid(hud):
        hud.set_boss_health(zombie.health, zombie.max_health)
        zombie.boss_health_changed.connect(hud.set_boss_health)
        zombie.boss_enraged.connect(func():
            if is_instance_valid(hud):
                hud.show_combat_feedback("MUTANT ENRAGED — STAY ALERT")
        )
        zombie.killed.connect(hud.hide_boss_health)

func _find_open_spawn(min_distance: float, max_distance: float) -> Vector3:
    for attempt in range(48):
        var angle := rng.randf_range(0.0, TAU)
        var distance := rng.randf_range(min_distance, max_distance)
        var candidate := Vector3(cos(angle) * distance, 0.0, sin(angle) * distance)
        var blocked := false
        for building in get_tree().get_nodes_in_group("city_buildings"):
            var dimensions: Vector3 = building.get_meta("dimensions")
            var half_width := dimensions.x * 0.5 + 1.6
            var half_depth := dimensions.z * 0.5 + 1.6
            if absf(candidate.x - building.global_position.x) < half_width and absf(candidate.z - building.global_position.z) < half_depth:
                blocked = true
                break
        if not blocked:
            # Avoid spawning zombies inside vehicles, roadblocks, drums or other
            # collision props; the building AABB check above alone misses them.
            var spawn_shape := SphereShape3D.new()
            spawn_shape.radius = 0.85
            var spawn_query := PhysicsShapeQueryParameters3D.new()
            spawn_query.shape = spawn_shape
            spawn_query.transform = Transform3D(Basis.IDENTITY, candidate + Vector3.UP)
            spawn_query.collision_mask = 1
            var overlaps := get_world_3d().direct_space_state.intersect_shape(spawn_query, 8)
            if overlaps.is_empty():
                return candidate
    var fallback_angle := rng.randf_range(0.0, TAU)
    var fallback_distance := max_distance
    return Vector3(cos(fallback_angle) * fallback_distance, 0.0, sin(fallback_angle) * fallback_distance)

func _on_zombie_killed() -> void:
    kills += 1

func _on_health_changed(value: float) -> void:
    if is_instance_valid(hud):
        hud.set_status(value, wave, kills, get_tree().get_nodes_in_group("zombies").size())

func _on_stamina_changed(value: float, maximum: float) -> void:
    if is_instance_valid(hud):
        hud.set_stamina(value, maximum)

func _on_ammo_changed(magazine: int, reserve: int) -> void:
    if is_instance_valid(hud):
        hud.set_ammo(magazine, reserve)

func _on_pickup_collected(message: String) -> void:
    if is_instance_valid(hud):
        hud.show_pickup(message)

func _on_combat_feedback(message: String) -> void:
    if is_instance_valid(hud):
        hud.show_combat_feedback(message)

func _on_player_died() -> void:
    game_over = true
    if is_instance_valid(hud):
        hud.show_game_over()

func _on_pause_changed(paused: bool) -> void:
    get_tree().paused = paused
    if paused:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif not OS.has_feature("android"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _restart_game() -> void:
    get_tree().paused = false
    get_tree().reload_current_scene()


# Original procedural street dressing: barricades, warning drums and rubble.
# These lightweight meshes add readable survival-world detail without external assets.
func _add_city_dressing() -> void:
    var concrete := StandardMaterial3D.new()
    concrete.albedo_color = Color(0.22, 0.24, 0.22)
    concrete.roughness = 0.96
    var rust := StandardMaterial3D.new()
    rust.albedo_color = Color(0.28, 0.12, 0.065)
    rust.metallic = 0.42
    rust.roughness = 0.78
    var hazard := StandardMaterial3D.new()
    hazard.albedo_color = Color(0.92, 0.48, 0.08)
    hazard.emission_enabled = true
    hazard.emission = Color(0.42, 0.12, 0.015)
    hazard.emission_energy_multiplier = 0.55

    # Broken concrete roadblocks frame the playable district without closing the centre.
    var barricade_spots: Array[Vector3] = [
        Vector3(-31.0, 0.0, -8.0), Vector3(31.0, 0.0, 8.0),
        Vector3(-8.0, 0.0, 55.0), Vector3(8.0, 0.0, -55.0),
        Vector3(-55.0, 0.0, 22.0), Vector3(55.0, 0.0, -22.0)
    ]
    for index in range(barricade_spots.size()):
        var barrier := StaticBody3D.new()
        barrier.name = "Roadblock_%02d" % (index + 1)
        barrier.position = barricade_spots[index] + Vector3(0.0, 0.45, 0.0)
        barrier.rotation.y = [0.12, -0.18, 0.35, -0.35, 1.2, -1.2][index]
        var barrier_shape := CollisionShape3D.new()
        var barrier_box := BoxShape3D.new()
        barrier_box.size = Vector3(4.2, 0.9, 0.72)
        barrier_shape.shape = barrier_box
        barrier.add_child(barrier_shape)
        var barrier_mesh_node := MeshInstance3D.new()
        var barrier_mesh := BoxMesh.new()
        barrier_mesh.size = barrier_box.size
        barrier_mesh_node.mesh = barrier_mesh
        barrier_mesh_node.material_override = concrete
        barrier.add_child(barrier_mesh_node)
        add_child(barrier)
        for stripe_index in range(3):
            var stripe := MeshInstance3D.new()
            var stripe_mesh := BoxMesh.new()
            stripe_mesh.size = Vector3(0.72, 0.94, 0.035)
            stripe.mesh = stripe_mesh
            stripe.position = Vector3(-1.35 + stripe_index * 1.35, 0.0, -0.38)
            stripe.material_override = hazard
            barrier.add_child(stripe)

    # Scattered rubble gives the empty road edges a lived-in, abandoned-city silhouette.
    var rubble_spots: Array[Vector3] = [
        Vector3(-7.0, 0.0, -34.0), Vector3(8.0, 0.0, 36.0),
        Vector3(-36.0, 0.0, 5.0), Vector3(37.0, 0.0, -8.0),
        Vector3(-24.0, 0.0, 43.0), Vector3(24.0, 0.0, -43.0),
        Vector3(-48.0, 0.0, -34.0), Vector3(48.0, 0.0, 34.0)
    ]
    for index in range(rubble_spots.size()):
        var pile := Node3D.new()
        pile.name = "StreetRubble_%02d" % (index + 1)
        pile.position = rubble_spots[index]
        for piece_index in range(5):
            var chunk := MeshInstance3D.new()
            var chunk_mesh := BoxMesh.new()
            chunk_mesh.size = Vector3(
                rng.randf_range(0.35, 1.15),
                rng.randf_range(0.18, 0.62),
                rng.randf_range(0.3, 0.95)
            )
            chunk.mesh = chunk_mesh
            chunk.position = Vector3(
                rng.randf_range(-1.1, 1.1),
                chunk_mesh.size.y * 0.5,
                rng.randf_range(-0.9, 0.9)
            )
            chunk.rotation = Vector3(
                rng.randf_range(-0.18, 0.18),
                rng.randf_range(-PI, PI),
                rng.randf_range(-0.18, 0.18)
            )
            chunk.material_override = concrete if piece_index % 2 == 0 else rust
            pile.add_child(chunk)
        add_child(pile)

    # Toxic-orange warning drums provide colour contrast and navigational landmarks.
    var drum_spots: Array[Vector3] = [
        Vector3(-14.0, 0.0, -39.0), Vector3(14.0, 0.0, 39.0),
        Vector3(-43.0, 0.0, 15.0), Vector3(43.0, 0.0, -15.0)
    ]
    for index in range(drum_spots.size()):
        var drum := StaticBody3D.new()
        drum.name = "HazardDrum_%02d" % (index + 1)
        drum.position = drum_spots[index]
        var drum_shape := CollisionShape3D.new()
        var drum_cylinder := CylinderShape3D.new()
        drum_cylinder.radius = 0.46
        drum_cylinder.height = 1.05
        drum_shape.shape = drum_cylinder
        drum_shape.position.y = 0.53
        drum.add_child(drum_shape)
        var body := MeshInstance3D.new()
        var body_mesh := CylinderMesh.new()
        body_mesh.top_radius = 0.42
        body_mesh.bottom_radius = 0.46
        body_mesh.height = 1.05
        body.mesh = body_mesh
        body.position.y = 0.53
        body.material_override = rust
        drum.add_child(body)
        var band := MeshInstance3D.new()
        var band_mesh := CylinderMesh.new()
        band_mesh.top_radius = 0.435
        band_mesh.bottom_radius = 0.455
        band_mesh.height = 0.16
        band.mesh = band_mesh
        band.position.y = 0.68
        band.material_override = hazard
        drum.add_child(band)
        add_child(drum)
