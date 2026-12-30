extends CanvasLayer
class_name EchoHUD

var status_label: Label
var help_label: Label
var controls: Control

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)
    status_label = Label.new()
    status_label.position = Vector2(24, 18)
    status_label.add_theme_font_size_override("font_size", 22)
    status_label.add_theme_color_override("font_color", Color(0.85, 1.0, 0.88))
    root.add_child(status_label)
    help_label = Label.new()
    help_label.position = Vector2(24, 54)
    help_label.text = "WASD Move  |  SHIFT Sprint  |  Mouse Aim  |  LMB Fire  |  ESC Release Mouse"
    help_label.add_theme_font_size_override("font_size", 14)
    help_label.add_theme_color_override("font_color", Color(0.8, 0.84, 0.8))
    root.add_child(help_label)
    if DisplayServer.is_touchscreen_available() or OS.has_feature("android"):
        _create_touch_controls(root)

func set_status(health: float, wave: int, kills: int) -> void:
    if is_instance_valid(status_label):
        status_label.text = "ECHO EARTH     HEALTH: %d     WAVE: %d     ELIMINATIONS: %d" % [roundi(health), wave, kills]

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

func _add_action_button(caption: String, action: String, offset: Vector2, button_size: Vector2, right_side := false) -> void:
    var button := Button.new()
    button.text = caption
    button.size = button_size
    button.add_theme_font_size_override("font_size", 18)
    button.modulate = Color(1, 1, 1, 0.82)
    if right_side:
        button.anchor_left = 1.0
        button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset
    controls.add_child(button)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
