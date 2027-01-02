extends CanvasLayer
class_name EchoHUD

signal restart_requested
signal pause_changed(paused: bool)

var status_label: Label
var help_label: Label
var ammo_label: Label
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var boss_health_bar: ProgressBar
var boss_health_label: Label
var controls: Control
var message_label: Label
var wave_notice_label: Label
var objective_label: Label
var pickup_label: Label
var pickup_message_timer := 0.0
var game_over_panel: PanelContainer
var pause_panel: PanelContainer
var settings_panel: PanelContainer
var is_paused := false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)
    status_label = Label.new()
    status_label.position = Vector2(24, 18)
    status_label.add_theme_font_size_override("font_size", 22)
    status_label.add_theme_color_override("font_color", Color(0.85, 1.0, 0.88))
    root.add_child(status_label)
    health_bar = ProgressBar.new()
    health_bar.position = Vector2(24, 55)
    health_bar.size = Vector2(230, 16)
    health_bar.max_value = 100
    health_bar.show_percentage = false
    root.add_child(health_bar)
    stamina_bar = ProgressBar.new()
    stamina_bar.position = Vector2(24, 78)
    stamina_bar.size = Vector2(230, 9)
    stamina_bar.max_value = 100
    stamina_bar.show_percentage = false
    stamina_bar.modulate = Color(0.55, 0.9, 0.72)
    root.add_child(stamina_bar)
    ammo_label = Label.new()
    ammo_label.anchor_left = 1.0
    ammo_label.anchor_right = 1.0
    ammo_label.anchor_top = 1.0
    ammo_label.anchor_bottom = 1.0
    ammo_label.position = Vector2(-220, -82)
    ammo_label.size = Vector2(190, 42)
    ammo_label.add_theme_font_size_override("font_size", 26)
    ammo_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.45))
    root.add_child(ammo_label)
    message_label = Label.new()
    message_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    message_label.position = Vector2(-180, 70)
    message_label.size = Vector2(360, 60)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.add_theme_font_size_override("font_size", 28)
    message_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.25))
    root.add_child(message_label)
    wave_notice_label = Label.new()
    wave_notice_label.anchor_left = 0.5
    wave_notice_label.anchor_right = 0.5
    wave_notice_label.position = Vector2(-200, 28)
    wave_notice_label.size = Vector2(400, 40)
    wave_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    wave_notice_label.add_theme_font_size_override("font_size", 24)
    wave_notice_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.35))
    root.add_child(wave_notice_label)
    objective_label = Label.new()
    objective_label.anchor_left = 0.5
    objective_label.anchor_right = 0.5
    objective_label.position = Vector2(-250, 70)
    objective_label.size = Vector2(500, 30)
    objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    objective_label.add_theme_font_size_override("font_size", 17)
    objective_label.add_theme_color_override("font_color", Color(0.9, 0.88, 0.72))
    root.add_child(objective_label)
    boss_health_label = Label.new()
    boss_health_label.anchor_left = 0.5
    boss_health_label.anchor_right = 0.5
    boss_health_label.position = Vector2(-180, 112)
    boss_health_label.size = Vector2(360, 26)
    boss_health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    boss_health_label.add_theme_font_size_override("font_size", 18)
    boss_health_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.32))
    boss_health_label.hide()
    root.add_child(boss_health_label)
    boss_health_bar = ProgressBar.new()
    boss_health_bar.anchor_left = 0.5
    boss_health_bar.anchor_right = 0.5
    boss_health_bar.position = Vector2(-180, 140)
    boss_health_bar.size = Vector2(360, 14)
    boss_health_bar.show_percentage = false
    boss_health_bar.hide()
    root.add_child(boss_health_bar)
    pickup_label = Label.new()
    pickup_label.anchor_left = 0.5
    pickup_label.anchor_right = 0.5
    pickup_label.anchor_top = 1.0
    pickup_label.anchor_bottom = 1.0
    pickup_label.position = Vector2(-180, -132)
    pickup_label.size = Vector2(360, 34)
    pickup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pickup_label.add_theme_font_size_override("font_size", 22)
    pickup_label.add_theme_color_override("font_color", Color(0.55, 1.0, 0.68))
    root.add_child(pickup_label)
    help_label = Label.new()
    help_label.position = Vector2(24, 96)
    help_label.text = "WASD Move | SHIFT Sprint | Mouse Aim | LMB Fire | R Reload | ESC Cursor"
    help_label.add_theme_font_size_override("font_size", 14)
    help_label.add_theme_color_override("font_color", Color(0.8, 0.84, 0.8))
    root.add_child(help_label)
    var pause_button := Button.new()
    pause_button.text = "PAUSE"
    pause_button.anchor_left = 1.0
    pause_button.anchor_right = 1.0
    pause_button.position = Vector2(-124, 22)
    pause_button.size = Vector2(100, 44)
    pause_button.add_theme_font_size_override("font_size", 18)
    root.add_child(pause_button)
    pause_button.pressed.connect(_toggle_pause)
    if DisplayServer.is_touchscreen_available() or OS.has_feature("android"):
        _create_touch_controls(root)

func _process(delta: float) -> void:
    if pickup_message_timer > 0.0:
        pickup_message_timer = maxf(0.0, pickup_message_timer - delta)
        if pickup_message_timer <= 0.0 and is_instance_valid(pickup_label):
            pickup_label.text = ""

func _toggle_pause() -> void:
    if is_paused:
        _set_paused(false)
        return
    if is_instance_valid(game_over_panel):
        return
    _set_paused(true)

func _set_paused(value: bool) -> void:
    is_paused = value
    if value:
        # Clear held movement/fire inputs before pausing so touch or keyboard
        # buttons cannot remain logically pressed when gameplay resumes.
        for action in ["move_forward", "move_back", "move_left", "move_right", "sprint", "fire", "reload"]:
            if InputMap.has_action(action):
                Input.action_release(action)
        if not is_instance_valid(pause_panel):
            pause_panel = PanelContainer.new()
            pause_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
            pause_panel.position = Vector2(-170, -105)
            pause_panel.size = Vector2(340, 260)
            pause_panel.custom_minimum_size = Vector2(340, 260)
            add_child(pause_panel)
            var layout := VBoxContainer.new()
            layout.alignment = BoxContainer.ALIGNMENT_CENTER
            layout.add_theme_constant_override("separation", 14)
            pause_panel.add_child(layout)
            var title := Label.new()
            title.text = "GAME PAUSED"
            title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
            title.add_theme_font_size_override("font_size", 26)
            layout.add_child(title)
            var resume := Button.new()
            resume.text = "RESUME"
            resume.custom_minimum_size = Vector2(220, 48)
            resume.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
            resume.pressed.connect(func(): _set_paused(false))
            layout.add_child(resume)
            var settings := Button.new()
            settings.text = "SETTINGS"
            settings.custom_minimum_size = Vector2(220, 44)
            settings.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
            settings.pressed.connect(_toggle_settings)
            layout.add_child(settings)
            var restart := Button.new()
            restart.text = "RESTART"
            restart.custom_minimum_size = Vector2(220, 44)
            restart.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
            restart.pressed.connect(func(): restart_requested.emit())
            layout.add_child(restart)
        pause_panel.show()
    elif is_instance_valid(pause_panel):
        pause_panel.hide()
    pause_changed.emit(is_paused)

func set_status(health: float, wave: int, kills: int, zombies_remaining: int = 0, health_maximum: float = 100.0) -> void:
    if is_instance_valid(status_label):
        status_label.text = "ECHO EARTH     WAVE: %d     ELIMINATIONS: %d     HOSTILES: %d" % [wave, kills, zombies_remaining]
    if is_instance_valid(health_bar):
        health_bar.max_value = maxf(1.0, health_maximum)
        health_bar.value = clampf(health, 0.0, health_bar.max_value)

func set_boss_health(current: float, maximum: float) -> void:
    if not is_instance_valid(boss_health_bar) or not is_instance_valid(boss_health_label):
        return
    var safe_maximum := maxf(1.0, maximum)
    var safe_current := clampf(current, 0.0, safe_maximum)
    boss_health_bar.max_value = safe_maximum
    boss_health_bar.value = safe_current
    boss_health_label.text = "MUTANT BOSS  %d / %d" % [ceili(safe_current), ceili(safe_maximum)]
    boss_health_bar.show()
    boss_health_label.show()

func hide_boss_health() -> void:
    if is_instance_valid(boss_health_bar):
        boss_health_bar.hide()
    if is_instance_valid(boss_health_label):
        boss_health_label.hide()

func show_pickup(text: String) -> void:
    if is_instance_valid(pickup_label):
        pickup_label.text = text
        pickup_label.add_theme_color_override("font_color", Color(0.55, 1.0, 0.68))
        pickup_message_timer = 2.2

func show_combat_feedback(text: String) -> void:
    if is_instance_valid(pickup_label):
        pickup_label.text = text
        pickup_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.38))
        pickup_message_timer = 1.6

func set_objective(text: String) -> void:
    if is_instance_valid(objective_label):
        objective_label.text = text

func set_intermission(seconds: float) -> void:
    if is_instance_valid(wave_notice_label):
        wave_notice_label.text = "NEXT WAVE IN: %d" % ceili(seconds) if seconds > 0.0 else ""

func set_stamina(value: float, maximum: float) -> void:
    if is_instance_valid(stamina_bar):
        stamina_bar.max_value = maximum
        stamina_bar.value = value

func set_ammo(magazine: int, reserve: int) -> void:
    if is_instance_valid(ammo_label):
        ammo_label.text = "%02d  /  %03d" % [magazine, reserve]

func show_game_over() -> void:
    if is_instance_valid(message_label):
        message_label.text = "YOU DIED"
    if is_instance_valid(game_over_panel):
        return
    game_over_panel = PanelContainer.new()
    game_over_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    game_over_panel.position = Vector2(-170, -35)
    game_over_panel.size = Vector2(340, 170)
    game_over_panel.custom_minimum_size = Vector2(340, 170)
    add_child(game_over_panel)
    var layout := VBoxContainer.new()
    layout.alignment = BoxContainer.ALIGNMENT_CENTER
    layout.add_theme_constant_override("separation", 16)
    game_over_panel.add_child(layout)
    var title := Label.new()
    title.text = "SURVIVOR DOWN"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 25)
    layout.add_child(title)
    var restart := Button.new()
    restart.text = "RESTART"
    restart.custom_minimum_size = Vector2(220, 54)
    restart.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    restart.add_theme_font_size_override("font_size", 22)
    restart.pressed.connect(func(): restart_requested.emit())
    layout.add_child(restart)

func _toggle_settings() -> void:
    if is_instance_valid(settings_panel):
        settings_panel.visible = not settings_panel.visible
        return
    settings_panel = PanelContainer.new()
    settings_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    settings_panel.position = Vector2(-190, -145)
    settings_panel.size = Vector2(380, 290)
    settings_panel.custom_minimum_size = Vector2(380, 290)
    add_child(settings_panel)
    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 12)
    settings_panel.add_child(layout)

    var title := Label.new()
    title.text = "GAME SETTINGS"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 24)
    layout.add_child(title)

    var audio_bus := AudioServer.get_bus_index("Master")
    var volume_label := Label.new()
    volume_label.text = "MASTER VOLUME"
    layout.add_child(volume_label)
    var volume := HSlider.new()
    volume.min_value = 0.0
    volume.max_value = 1.0
    volume.step = 0.05
    volume.value = db_to_linear(AudioServer.get_bus_volume_db(audio_bus)) if audio_bus >= 0 else 0.8
    volume.custom_minimum_size = Vector2(300, 28)
    volume.value_changed.connect(func(value: float):
        if audio_bus >= 0:
            AudioServer.set_bus_volume_db(audio_bus, linear_to_db(maxf(value, 0.001)))
            AudioServer.set_bus_mute(audio_bus, value <= 0.001)
    )
    layout.add_child(volume)

    var fullscreen := CheckButton.new()
    fullscreen.text = "FULLSCREEN"
    fullscreen.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
    fullscreen.toggled.connect(func(enabled: bool):
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)
    )
    layout.add_child(fullscreen)

    var controls_help := Label.new()
    controls_help.text = "WASD / TOUCH: MOVE    •    SHIFT: SPRINT\nMOUSE / RIGHT TOUCH: AIM    •    FIRE: SHOOT\nR: RELOAD    •    ESC: RELEASE CURSOR"
    controls_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    controls_help.custom_minimum_size = Vector2(330, 72)
    controls_help.add_theme_font_size_override("font_size", 13)
    layout.add_child(controls_help)

    var close := Button.new()
    close.text = "BACK"
    close.custom_minimum_size = Vector2(180, 42)
    close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    close.pressed.connect(func(): settings_panel.hide())
    layout.add_child(close)


func _create_touch_controls(root: Control) -> void:
    controls = Control.new()
    controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_child(controls)
    _add_action_button("◀", "move_left", Vector2(28, -145), Vector2(80, 70))
    _add_action_button("▶", "move_right", Vector2(198, -145), Vector2(80, 70))
    _add_action_button("▲", "move_forward", Vector2(113, -220), Vector2(80, 70))
    _add_action_button("▼", "move_back", Vector2(113, -70), Vector2(80, 70))
    _add_action_button("SPRINT", "sprint", Vector2(-190, -145), Vector2(100, 70), true)
    _add_action_button("FIRE", "fire", Vector2(-105, -235), Vector2(100, 100), true)
    _add_action_button("RELOAD", "reload", Vector2(-220, -75), Vector2(100, 60), true)

func _add_action_button(caption: String, action: String, offset: Vector2, button_size: Vector2, right_side := false) -> void:
    var viewport_size := get_viewport().get_visible_rect().size
    var ui_scale := clampf(minf(viewport_size.x / 1280.0, viewport_size.y / 720.0), 0.72, 1.0)
    var button := Button.new()
    button.text = caption
    button.size = button_size * ui_scale
    button.custom_minimum_size = Vector2(52, 48)
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size", maxi(14, roundi(18.0 * ui_scale)))
    button.modulate = Color(1, 1, 1, 0.82)
    if right_side:
        button.anchor_left = 1.0
        button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset * ui_scale
    controls.add_child(button)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
