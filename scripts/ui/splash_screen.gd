extends Control

var logo: Label
var subtitle: Label
var tagline: Label
var status_label: Label
var accent_line: ColorRect

func _ready() -> void:
    if LanguageManager.is_rtl():
        layout_direction = Control.LAYOUT_DIRECTION_RTL
    else:
        layout_direction = Control.LAYOUT_DIRECTION_LTR

    _build_interface()
    await _play_intro()

func _build_interface() -> void:
    var background := ColorRect.new()
    background.color = Color("#080D0B")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(background)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var layout := VBoxContainer.new()
    layout.alignment = BoxContainer.ALIGNMENT_CENTER
    layout.add_theme_constant_override("separation", 18)
    center.add_child(layout)

    logo = Label.new()
    logo.text = "ZOUVIRO"
    logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    logo.add_theme_font_size_override("font_size", 82)
    logo.add_theme_color_override("font_color", Color("#39FF88"))
    logo.add_theme_color_override("font_outline_color", Color("#123D27"))
    logo.add_theme_constant_override("outline_size", 2)
    layout.add_child(logo)

    subtitle = Label.new()
    subtitle.text = ": B R E A C H"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 28)
    subtitle.add_theme_color_override("font_color", Color("#D7E5DC"))
    layout.add_child(subtitle)

    accent_line = ColorRect.new()
    accent_line.color = Color("#39FF88")
    accent_line.custom_minimum_size = Vector2(130, 3)
    accent_line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    layout.add_child(accent_line)

    tagline = Label.new()
    tagline.text = LanguageManager.translate("splash.tagline")
    tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tagline.add_theme_font_size_override("font_size", 18)
    tagline.add_theme_color_override("font_color", Color("#91A69A"))
    tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layout.add_child(tagline)

    status_label = Label.new()
    status_label.text = LanguageManager.translate("splash.initializing")
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 17)
    status_label.add_theme_color_override("font_color", Color("#39FF88"))
    layout.add_child(status_label)

    logo.modulate.a = 0.0
    subtitle.modulate.a = 0.0
    accent_line.modulate.a = 0.0
    tagline.modulate.a = 0.0
    status_label.modulate.a = 0.0

func _play_intro() -> void:
    var tween := create_tween()
    tween.set_parallel(true)

    tween.tween_property(logo, "modulate:a", 1.0, 1.2)
    tween.tween_property(subtitle, "modulate:a", 1.0, 1.0).set_delay(0.3)
    tween.tween_property(accent_line, "modulate:a", 1.0, 0.8).set_delay(0.6)
    tween.tween_property(tagline, "modulate:a", 1.0, 1.0).set_delay(0.8)
    tween.tween_property(status_label, "modulate:a", 1.0, 0.8).set_delay(1.2)

    await tween.finished
    await get_tree().create_timer(1.5).timeout

    status_label.text = LanguageManager.translate("splash.ready")
    await get_tree().create_timer(1.2).timeout

    var player_config := ConfigFile.new()
    if player_config.load("user://player.cfg") == OK:
        var saved_name := str(player_config.get_value("player", "name", "")).strip_edges()
        if not saved_name.is_empty():
            get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
            return

    get_tree().change_scene_to_file("res://scenes/ui/language_selection.tscn")