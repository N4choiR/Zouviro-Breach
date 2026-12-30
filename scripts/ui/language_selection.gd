extends Control

var title_label: Label
var description_label: Label
var status_label: Label
var persian_button: Button
var english_button: Button

func _ready() -> void:
    if LanguageManager.is_rtl():
        layout_direction = Control.LAYOUT_DIRECTION_RTL
    else:
        layout_direction = Control.LAYOUT_DIRECTION_LTR

    _build_interface()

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
    layout.add_theme_constant_override("separation", 28)
    layout.custom_minimum_size.x = 560
    center.add_child(layout)

    title_label = Label.new()
    title_label.text = LanguageManager.translate("language.title")
    title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_label.add_theme_font_size_override("font_size", 38)
    title_label.add_theme_color_override("font_color", Color("#39FF88"))
    layout.add_child(title_label)

    description_label = Label.new()
    description_label.text = LanguageManager.translate("language.description")
    description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    description_label.add_theme_font_size_override("font_size", 23)
    description_label.add_theme_color_override("font_color", Color("#91A69A"))
    layout.add_child(description_label)

    persian_button = _create_language_button(
        LanguageManager.translate("language.persian")
    )
    persian_button.pressed.connect(_select_language.bind("fa"))
    layout.add_child(persian_button)

    english_button = _create_language_button(
        LanguageManager.translate("language.english")
    )
    english_button.pressed.connect(_select_language.bind("en"))
    layout.add_child(english_button)

    status_label = Label.new()
    status_label.text = LanguageManager.translate("language.status")
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 17)
    status_label.add_theme_color_override("font_color", Color("#668575"))
    layout.add_child(status_label)

func _create_language_button(button_text: String) -> Button:
    var button := Button.new()
    button.text = button_text
    button.custom_minimum_size = Vector2(520, 90)
    button.add_theme_font_size_override("font_size", 27)
    button.add_theme_color_override("font_color", Color("#D7E5DC"))

    var normal_style := StyleBoxFlat.new()
    normal_style.bg_color = Color("#111C16")
    normal_style.border_color = Color("#286B46")
    normal_style.set_border_width_all(2)
    normal_style.set_corner_radius_all(12)

    var hover_style := normal_style.duplicate()
    hover_style.bg_color = Color("#193324")
    hover_style.border_color = Color("#39FF88")

    button.add_theme_stylebox_override("normal", normal_style)
    button.add_theme_stylebox_override("hover", hover_style)
    button.add_theme_stylebox_override("pressed", hover_style)

    return button

func _select_language(language_code: String) -> void:
    status_label.text = LanguageManager.translate("language.saving")

    if not LanguageManager.set_language(language_code):
        status_label.text = LanguageManager.translate("language.save_error")
        return

    if LanguageManager.is_rtl():
        layout_direction = Control.LAYOUT_DIRECTION_RTL
    else:
        layout_direction = Control.LAYOUT_DIRECTION_LTR

    var player_config := ConfigFile.new()
    if player_config.load("user://player.cfg") == OK:
        var saved_name := str(player_config.get_value("player", "name", "")).strip_edges()
        if not saved_name.is_empty():
            get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
            return

    get_tree().change_scene_to_file("res://scenes/ui/player_profile.tscn")