extends CanvasLayer
signal hero_selected(hero_id: String)

const POSTER_PATH := "res://assets/characters/echo_earth_team_poster.jpg"
const HEROES := [
    {"id":"rookie","name":"ROOKIE","role":"Balanced survivor","stats":"100 HP  |  Standard damage"},
    {"id":"medic","name":"MEDIC","role":"Team support","stats":"125 HP  |  Lower damage"},
    {"id":"scout","name":"SCOUT","role":"Fast runner","stats":"90 HP  |  Fast movement"},
    {"id":"vanguard","name":"VANGUARD","role":"Heavy assault","stats":"145 HP  |  High damage"},
    {"id":"engineer","name":"ENGINEER","role":"Ammo specialist","stats":"30-round magazine  |  Extra ammo"}
]

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    var background := ColorRect.new()
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.color = Color(0.012, 0.02, 0.03)
    add_child(background)

    # Optional cinematic team poster, loaded when the image is added to the project.
    if ResourceLoader.exists(POSTER_PATH):
        var poster := TextureRect.new()
        poster.texture = load(POSTER_PATH)
        poster.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        poster.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        poster.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
        poster.modulate = Color(0.72, 0.78, 0.86, 1.0)
        add_child(poster)

    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.005, 0.012, 0.02, 0.58)
    add_child(shade)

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
    subtitle.text = "BUILD YOUR SQUAD • SELECT A SURVIVOR"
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
