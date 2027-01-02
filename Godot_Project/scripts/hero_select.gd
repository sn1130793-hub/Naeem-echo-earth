extends CanvasLayer

signal hero_selected(hero_id: String)

const HEROES := [
    {"id":"rookie","name":"ROOKIE","role":"Balanced survivor","stats":"100 HP  |  Standard damage","model":"res://assets/characters/hero_rookie.glb"},
    {"id":"medic","name":"MEDIC","role":"Team support","stats":"125 HP  |  Lower damage","model":"res://assets/characters/hero_medic.glb"},
    {"id":"scout","name":"SCOUT","role":"Fast runner","stats":"90 HP  |  Fast movement","model":"res://assets/characters/hero_scout.glb"},
    {"id":"vanguard","name":"VANGUARD","role":"Heavy assault","stats":"145 HP  |  High damage","model":"res://assets/characters/hero_vanguard.glb"},
    {"id":"engineer","name":"ENGINEER","role":"Ammo specialist","stats":"30-round magazine  |  Extra ammo","model":"res://assets/characters/hero_engineer.glb"}
]

var selected_index := 0
var hero_buttons: Array[Button] = []
var preview_viewport: SubViewport
var preview_root: Node3D
var preview_model: Node3D
var preview_animation: AnimationPlayer
var detail_label: Label

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    var background := ColorRect.new()
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.color = Color(0.012, 0.02, 0.03)
    add_child(background)

    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.005, 0.012, 0.02, 0.58)
    add_child(shade)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(680, 520)
    panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    center.add_child(panel)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 10)
    panel.add_child(layout)

    var title := Label.new()
    title.text = "ECHO EARTH  //  CHOOSE YOUR HERO"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    layout.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "SELECT A SURVIVOR  •  PREVIEW THEIR 3D MODEL"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 14)
    layout.add_child(subtitle)

    var columns := HBoxContainer.new()
    columns.add_theme_constant_override("separation", 16)
    columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(columns)

    var preview_frame := PanelContainer.new()
    preview_frame.custom_minimum_size = Vector2(300, 420)
    preview_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
    columns.add_child(preview_frame)

    var preview_column := VBoxContainer.new()
    preview_column.add_theme_constant_override("separation", 8)
    preview_frame.add_child(preview_column)

    var preview_title := Label.new()
    preview_title.text = "SURVIVOR PREVIEW"
    preview_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    preview_title.add_theme_font_size_override("font_size", 15)
    preview_column.add_child(preview_title)

    var viewport_container := SubViewportContainer.new()
    viewport_container.custom_minimum_size = Vector2(280, 365)
    viewport_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
    viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    viewport_container.stretch = true
    preview_column.add_child(viewport_container)

    preview_viewport = SubViewport.new()
    preview_viewport.size = Vector2i(560, 730)
    preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    preview_viewport.transparent_bg = false
    viewport_container.add_child(preview_viewport)
    _build_preview_stage()

    var choices := VBoxContainer.new()
    choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    choices.size_flags_vertical = Control.SIZE_EXPAND_FILL
    choices.add_theme_constant_override("separation", 9)
    columns.add_child(choices)

    var choose_label := Label.new()
    choose_label.text = "AVAILABLE OPERATORS"
    choose_label.add_theme_font_size_override("font_size", 16)
    choices.add_child(choose_label)

    detail_label = Label.new()
    detail_label.custom_minimum_size = Vector2(300, 48)
    detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    detail_label.add_theme_color_override("font_color", Color(0.72, 0.9, 0.82))
    choices.add_child(detail_label)

    for i in range(HEROES.size()):
        var hero: Dictionary = HEROES[i]
        var button := Button.new()
        button.custom_minimum_size = Vector2(300, 58)
        button.toggle_mode = true
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.text = "%s\n%s" % [hero.name, hero.role]
        button.add_theme_font_size_override("font_size", 16)
        button.pressed.connect(_select_hero.bind(i))
        choices.add_child(button)
        hero_buttons.append(button)

    var launch := Button.new()
    launch.text = "DEPLOY SURVIVOR"
    launch.custom_minimum_size = Vector2(300, 54)
    launch.add_theme_font_size_override("font_size", 19)
    launch.add_theme_color_override("font_color", Color(0.7, 1.0, 0.78))
    launch.pressed.connect(_deploy_selected)
    choices.add_child(launch)

    _select_hero(0)

func _build_preview_stage() -> void:
    preview_root = Node3D.new()
    preview_root.name = "HeroPreviewStage"
    preview_viewport.add_child(preview_root)

    var environment_node := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.018, 0.035, 0.04)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.62, 0.72, 0.78)
    environment.ambient_light_energy = 0.85
    environment_node.environment = environment
    preview_root.add_child(environment_node)

    var key_light := DirectionalLight3D.new()
    key_light.rotation_degrees = Vector3(-28, -32, 0)
    key_light.light_energy = 1.8
    key_light.shadow_enabled = true
    preview_root.add_child(key_light)

    var fill_light := OmniLight3D.new()
    fill_light.position = Vector3(-2.0, 2.0, 2.0)
    fill_light.light_color = Color(0.35, 0.65, 0.9)
    fill_light.light_energy = 1.1
    fill_light.omni_range = 7.0
    preview_root.add_child(fill_light)

    var plinth := MeshInstance3D.new()
    var plinth_mesh := CylinderMesh.new()
    plinth_mesh.top_radius = 0.82
    plinth_mesh.bottom_radius = 0.9
    plinth_mesh.height = 0.12
    plinth.mesh = plinth_mesh
    plinth.position.y = -0.08
    var plinth_material := StandardMaterial3D.new()
    plinth_material.albedo_color = Color(0.12, 0.2, 0.22)
    plinth_material.metallic = 0.55
    plinth_material.roughness = 0.42
    plinth.material_override = plinth_material
    preview_root.add_child(plinth)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 1.05, 4.5)
    camera.current = true
    camera.fov = 36.0
    preview_root.add_child(camera)
    camera.look_at(Vector3(0, 0.95, 0), Vector3.UP)

func _process(delta: float) -> void:
    if is_instance_valid(preview_model):
        preview_model.rotate_y(delta * 0.42)

func _select_hero(index: int) -> void:
    selected_index = clampi(index, 0, HEROES.size() - 1)
    var hero: Dictionary = HEROES[selected_index]
    detail_label.text = "%s  •  %s\n%s" % [hero.name, hero.role, hero.stats]

    for i in range(hero_buttons.size()):
        hero_buttons[i].button_pressed = i == selected_index
        hero_buttons[i].modulate = Color(0.68, 0.76, 0.78) if i != selected_index else Color(0.72, 1.0, 0.82)

    if is_instance_valid(preview_model):
        preview_model.queue_free()
        preview_model = null
        preview_animation = null

    var model_path := String(hero.model)
    if ResourceLoader.exists(model_path):
        var model_scene := load(model_path) as PackedScene
        if model_scene != null:
            preview_model = model_scene.instantiate() as Node3D
            if is_instance_valid(preview_model):
                preview_model.name = "SelectedHeroModel"
                preview_model.position = Vector3(0, 0, 0)
                preview_root.add_child(preview_model)
                preview_animation = _find_animation_player(preview_model)
                _play_idle_preview()
    else:
        detail_label.text += "\n3D model not found — using in-game survivor."

func _find_animation_player(root: Node) -> AnimationPlayer:
    if root is AnimationPlayer:
        return root as AnimationPlayer
    for child in root.get_children():
        var found := _find_animation_player(child)
        if is_instance_valid(found):
            return found
    return null

func _play_idle_preview() -> void:
    if not is_instance_valid(preview_animation):
        return
    for animation_name in preview_animation.get_animation_list():
        var normalized := animation_name.to_lower()
        if normalized == "idle" or normalized.ends_with("/idle") or normalized.ends_with("_idle"):
            preview_animation.play(animation_name)
            return

func _deploy_selected() -> void:
    _choose_hero(String(HEROES[selected_index].id))

func _choose_hero(hero_id: String) -> void:
    hero_selected.emit(hero_id)
    queue_free()
