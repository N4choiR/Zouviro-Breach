extends Control

const BACKGROUND := Color("#080D0B")
const GREEN := Color("#39FF88")
const TEXT_COLOR := Color("#D7E5DC")
const MUTED := Color("#91A69A")

func _ready() -> void:
    layout_direction = Control.LAYOUT_DIRECTION_RTL if LanguageManager.is_rtl() else Control.LAYOUT_DIRECTION_LTR
    _build_interface()

func _build_interface() -> void:
    var background := ColorRect.new()
    background.color = BACKGROUND
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(background)

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 36)
    margin.add_theme_constant_override("margin_right", 36)
    margin.add_theme_constant_override("margin_top", 42)
    margin.add_theme_constant_override("margin_bottom", 42)
    add_child(margin)

    var layout := VBoxContainer.new()
    layout.alignment = BoxContainer.ALIGNMENT_CENTER
    layout.add_theme_constant_override("separation", 20)
    margin.add_child(layout)

    var logo := Label.new()
    logo.text = "ZOUVIRO"
    logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    logo.add_theme_font_size_override("font_size", 56)
    logo.add_theme_color_override("font_color", GREEN)
    logo.add_theme_color_override("font_outline_color", Color("#123D27"))
    logo.add_theme_constant_override("outline_size", 2)
    layout.add_child(logo)

    var subtitle := Label.new()
    subtitle.text = ": B R E A C H"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 22)
    subtitle.add_theme_color_override("font_color", TEXT_COLOR)
    layout.add_child(subtitle)

    var line := ColorRect.new()
    line.color = GREEN
    line.custom_minimum_size = Vector2(110, 3)
    line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    layout.add_child(line)

    var title := Label.new()
    title.text = LanguageManager.translate("menu.title")
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 25)
    title.add_theme_color_override("font_color", MUTED)
    layout.add_child(title)

    var player_name := Label.new()
    player_name.text = _get_player_name()
    player_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    player_name.add_theme_font_size_override("font_size", 20)
    player_name.add_theme_color_override("font_color", TEXT_COLOR)
    layout.add_child(player_name)

    var spacer := Control.new()
    spacer.custom_minimum_size.y = 25
    layout.add_child(spacer)

    _add_menu_button(layout, "menu.new_game", _on_new_game, true)
    _add_menu_button(layout, "menu.continue", _on_continue, false)
    _add_menu_button(layout, "menu.settings", _on_settings, false)
    _add_menu_button(layout, "menu.language", _on_language, false)
    _add_menu_button(layout, "menu.exit", _on_exit, false)

    var footer := Label.new()
    footer.text = "ZOUVIRO NETWORK  /  2026"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_font_size_override("font_size", 14)
    footer.add_theme_color_override("font_color", Color("#52675B"))
    layout.add_child(footer)

func _add_menu_button(parent: VBoxContainer, translation_key: String, callback: Callable, primary: bool) -> void:
    var button := Button.new()
    button.text = LanguageManager.translate(translation_key)
    button.custom_minimum_size = Vector2(0, 76)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.add_theme_font_size_override("font_size", 23)

    var normal := StyleBoxFlat.new()
    normal.bg_color = GREEN if primary else Color("#111C16")
    normal.border_color = GREEN
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(12)

    var hover := normal.duplicate()
    hover.bg_color = Color("#70FFAA") if primary else Color("#193324")

    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_stylebox_override("pressed", hover)
    button.add_theme_color_override("font_color", BACKGROUND if primary else TEXT_COLOR)
    button.pressed.connect(callback)
    parent.add_child(button)

func _get_player_name() -> String:
    var config := ConfigFile.new()
    if config.load("user://player.cfg") == OK:
        return str(config.get_value("player", "name", ""))
    return ""

func _on_new_game() -> void:
    print("NEW GAME selected - mission system is not ready yet.")

func _on_continue() -> void:
    print("CONTINUE selected - save system is not ready yet.")

func _on_settings() -> void:
    print("SETTINGS selected - settings screen is not ready yet.")

func _on_language() -> void:
    get_tree().change_scene_to_file("res://scenes/ui/language_selection.tscn")

func _on_exit() -> void:
    get_tree().quit()