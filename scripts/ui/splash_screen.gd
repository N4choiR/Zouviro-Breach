extends Control

var logo: Label
var subtitle: Label
var status_label: Label

func _ready() -> void:
    _build_interface()
    await _play_intro()

func _build_interface() -> void:
    var background := ColorRect.new()
    background.color = Color("#080D0B")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var layout := VBoxContainer.new()
    layout.alignment = BoxContainer.ALIGNMENT_CENTER
    layout.add_theme_constant_override("separation", 12)
    center.add_child(layout)

    logo = Label.new()
    logo.text = "ZOUVIRO"
    logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    logo.add_theme_font_size_override("font_size", 48)
    logo.add_theme_color_override("font_color", Color("#39FF88"))
    layout.add_child(logo)

    subtitle = Label.new()
    subtitle.text = ": B R E A C H"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 19)
    subtitle.add_theme_color_override("font_color", Color("#D7E5DC"))
    layout.add_child(subtitle)

    var tagline := Label.new()
    tagline.text = "ENTER THE DIGITAL UNDERWORLD"
    tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tagline.add_theme_font_size_override("font_size", 10)
    tagline.add_theme_color_override("font_color", Color("#668575"))
    layout.add_child(tagline)

    status_label = Label.new()
    status_label.text = "INITIALIZING SYSTEM..."
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 11)
    status_label.add_theme_color_override("font_color", Color("#39FF88"))
    layout.add_child(status_label)

    logo.modulate.a = 0.0
    subtitle.modulate.a = 0.0
    tagline.modulate.a = 0.0
    status_label.modulate.a = 0.0

func _play_intro() -> void:
    var tween := create_tween()
    tween.set_parallel(true)

    tween.tween_property(logo, "modulate:a", 1.0, 1.2)
    tween.tween_property(subtitle, "modulate:a", 1.0, 1.2).set_delay(0.4)
    tween.tween_property(get_child(1).get_child(0).get_child(2), "modulate:a", 1.0, 1.0).set_delay(0.8)
    tween.tween_property(status_label, "modulate:a", 1.0, 0.8).set_delay(1.4)

    await tween.finished
    await get_tree().create_timer(1.5).timeout

    status_label.text = "SYSTEM READY"
    await get_tree().create_timer(1.2).timeout
    get_tree().change_scene_to_file("res://scenes/ui/language_selection.tscn")

