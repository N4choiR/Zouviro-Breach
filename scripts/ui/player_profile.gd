extends Control

const PLAYER_FILE := "user://player.cfg"

var player_name_input: LineEdit
var status_label: Label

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

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 28)
    margin.add_theme_constant_override("margin_right", 28)
    margin.add_theme_constant_override("margin_top", 28)
    margin.add_theme_constant_override("margin_bottom", 28)
    add_child(margin)

    var center := CenterContainer.new()
    center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center.size_flags_vertical = Control.SIZE_EXPAND_FILL
    margin.add_child(center)

    var layout := VBoxContainer.new()
    layout.custom_minimum_size.x = 560
    layout.add_theme_constant_override("separation", 20)
    center.add_child(layout)

    var back_button := Button.new()
    back_button.text = LanguageManager.translate("profile.back")
    back_button.custom_minimum_size = Vector2(180, 68)
    back_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
    back_button.add_theme_font_size_override("font_size", 22)
    back_button.add_theme_color_override("font_color", Color("#D7E5DC"))

    var back_style := StyleBoxFlat.new()
    back_style.bg_color = Color("#111C16")
    back_style.border_color = Color("#39FF88")
    back_style.set_border_width_all(2)
    back_style.set_corner_radius_all(12)

    var back_hover := back_style.duplicate()
    back_hover.bg_color = Color("#193324")

    back_button.add_theme_stylebox_override("normal", back_style)
    back_button.add_theme_stylebox_override("hover", back_hover)
    back_button.add_theme_stylebox_override("pressed", back_hover)
    back_button.pressed.connect(_go_back)
    layout.add_child(back_button)

    var title := Label.new()
    title.text = LanguageManager.translate("profile.title")
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 36)
    title.add_theme_color_override("font_color", Color("#39FF88"))
    layout.add_child(title)

    var description := Label.new()
    description.text = LanguageManager.translate("profile.description")
    description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    description.add_theme_font_size_override("font_size", 21)
    description.add_theme_color_override("font_color", Color("#91A69A"))
    description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layout.add_child(description)

    var name_label := Label.new()
    name_label.text = LanguageManager.translate("profile.player_name")
    name_label.add_theme_font_size_override("font_size", 21)
    name_label.add_theme_color_override("font_color", Color("#91A69A"))
    layout.add_child(name_label)

    player_name_input = LineEdit.new()
    player_name_input.custom_minimum_size = Vector2(0, 72)
    player_name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    player_name_input.placeholder_text = LanguageManager.translate("profile.placeholder")
    player_name_input.text = _get_saved_name()
    player_name_input.max_length = 20
    player_name_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
    player_name_input.add_theme_font_size_override("font_size", 23)
    player_name_input.add_theme_color_override("font_color", Color("#D7E5DC"))

    var input_style := StyleBoxFlat.new()
    input_style.bg_color = Color("#111714")
    input_style.border_color = Color("#286B46")
    input_style.set_border_width_all(2)
    input_style.set_corner_radius_all(10)

    var input_focus := input_style.duplicate()
    input_focus.border_color = Color("#39FF88")

    player_name_input.add_theme_stylebox_override("normal", input_style)
    player_name_input.add_theme_stylebox_override("focus", input_focus)
    layout.add_child(player_name_input)

    var save_button := Button.new()
    save_button.text = LanguageManager.translate("profile.save")
    save_button.custom_minimum_size = Vector2(0, 82)
    save_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    save_button.add_theme_font_size_override("font_size", 25)
    save_button.add_theme_color_override("font_color", Color("#080D0B"))

    var button_style := StyleBoxFlat.new()
    button_style.bg_color = Color("#39FF88")
    button_style.set_corner_radius_all(12)

    var hover_style := button_style.duplicate()
    hover_style.bg_color = Color("#70FFAA")

    save_button.add_theme_stylebox_override("normal", button_style)
    save_button.add_theme_stylebox_override("hover", hover_style)
    save_button.add_theme_stylebox_override("pressed", hover_style)
    save_button.pressed.connect(_save_profile)
    layout.add_child(save_button)

    status_label = Label.new()
    status_label.text = LanguageManager.translate("profile.status")
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 17)
    status_label.add_theme_color_override("font_color", Color("#668575"))
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layout.add_child(status_label)

func _get_saved_name() -> String:
    var config := ConfigFile.new()
    if config.load(PLAYER_FILE) == OK:
        return str(config.get_value("player", "name", ""))
    return ""

func _go_back() -> void:
    get_tree().change_scene_to_file("res://scenes/ui/language_selection.tscn")

func _save_profile() -> void:
    var entered_name := player_name_input.text.strip_edges()

    if entered_name.is_empty():
        status_label.text = LanguageManager.translate("profile.enter_name")
        return

    var config := ConfigFile.new()
    config.set_value("player", "name", entered_name)

    var error := config.save(PLAYER_FILE)

    if error == OK:
        status_label.text = LanguageManager.translate("profile.saved")
        await get_tree().create_timer(1.0).timeout
        get_tree().change_scene_to_file("res://scenes/ui/story_introduction.tscn")
    else:
        status_label.text = LanguageManager.translate("profile.save_error")