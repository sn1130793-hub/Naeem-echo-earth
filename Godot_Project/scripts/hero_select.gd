extends CanvasLayer
signal hero_selected(hero_id: String)

const HEROES := [
    {"id":"rookie","name":"ROOKIE","role":"Balanced survivor","stats":"100 HP  |  Standard damage","color":Color(0.16,0.22,0.19)},
    {"id":"medic","name":"MEDIC","role":"Team support","stats":"125 HP  |  Lower damage","color":Color(0.12,0.34,0.29)},
    {"id":"scout","name":"SCOUT","role":"Fast runner","stats":"90 HP  |  Fast movement","color":Color(0.35,0.28,0.14)},
    {"id":"vanguard","name":"VANGUARD","role":"Heavy assault","stats":"145 HP  |  High damage","color":Color(0.30,0.12,0.11)},
    {"id":"engineer","name":"ENGINEER","role":"Ammo specialist","stats":"30-round magazine  |  Extra ammo","color":Color(0.12,0.23,0.38)}
]

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    var background := ColorRect.new()
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.color = Color(0.015, 0.025, 0.028, 0.96)
    add_child(background)
    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(560, 500)
    center.add_child(panel)
    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 12)
    panel.add_child(layout)
    var title := Label.new()
    title.text = "ECHO EARTH  //  CHOOSE YOUR HERO"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    layout.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "Select one survivor before entering the outbreak"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(subtitle)
    for hero in HEROES:
        var button := Button.new()
        button.custom_minimum_size = Vector2(500, 64)
        button.text = "%s   —   %s\n%s" % [hero.name, hero.role, hero.stats]
        button.add_theme_font_size_override("font_size", 17)
        button.pressed.connect(_choose_hero.bind(hero.id))
        layout.add_child(button)

func _choose_hero(hero_id: String) -> void:
    hero_selected.emit(hero_id)
    queue_free()
