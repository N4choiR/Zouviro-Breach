extends Control

const PLAYER_FILE := "user://player.cfg"
const DEFAULT_NAME := "Unknown_Player"

var player_name_input: LineEdit
var player_id_label: Label
var status_label: Label
var player_id := ""

func _ready() -> void:
    _load_or_create_profile()
    _build_interface()

func _load_or_create_profile() -> void:
    var config := ConfigFile.new()
    var error := config.load(PLAYER_FILE)

    if error == OK:
        player_id = str(config.get_value("player", "id", ""))
    else:
        player_id = ""

    if player_id.is_empty():
        player_id = "ZV-" + str(randi_range(1000, 9999))
        config.set_value("player", "id", player_id)
        config.set_value("player", "name", DEFAULT_NAME)
        config.save(PLAYER_FILE)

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
    layout.add_theme_constant_override("separation", 16)
    layout.custom_minimum_size.x = 300
    center.add_child(layout)

    var title := Label.new()
    title.text = "CREATE YOUR PROFILE"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 23)
    title.add_theme_color_override("font_color", Color("#39FF88"))
    layout.add_child(title)

    var description := Label.new()
    description.text = "Your identity in ZOUVIRO: BREACH"
    description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    description.add_theme_font_size_override("font_size", 12)
    description.add_theme_color_override("font_color", Color("#91A69A"))
    layout.add_child(description)

    var avatar := Label.new()
    avatar.text = "ZW"
    avatar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    avatar.add_theme_font_size_override("font_size", 34)
    avatar.add_theme_color_override("font_color", Color("#39FF88"))
    layout.add_child(avatar)

    var avatar_note := Label.new()
    avatar_note.text = "DEFAULT AVATAR"
    avatar_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    avatar_note.add_theme_font_size_override("font_size", 10)
    avatar_note.add_theme_color_override("font_color", Color("#668575"))
    layout.add_child(avatar_note)

    var name_label := Label.new()
    name_label.text = "PLAYER NAME"
    name_label.add_theme_font_size_override("font_size", 11)
    name_label.add_theme_color_override("font_color", Color("#91A69A"))
    layout.add_child(name_label)

    player_name_input = LineEdit.new()
    player_name_input.custom_minimum_size = Vector2(280, 48)
    player_name_input.placeholder_text = DEFAULT_NAME
    player_name_input.text = _get_saved_name()
    player_name_input.max_length = 20
    player_name_input.add_theme_font_size_override("font_size", 16)
    layout.add_child(player_name_input)

    var id_title := Label.new()
    id_title.text = "PLAYER ID"
    id_title.add_theme_font_size_override("font_size", 11)
    id_title.add_theme_color_override("font_color", Color("#91A69A"))
    layout.add_child(id_title)

    player_id_label = Label.new()
    player_id_label.text = player_id
    player_id_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    player_id_label.add_theme_font_size_override("font_size", 17)
    player_id_label.add_theme_color_override("font_color", Color("#39FF88"))
    layout.add_child(player_id_label)

    var save_button := Button.new()
    save_button.text = "SAVE PROFILE"
    save_button.custom_minimum_size = Vector2(260, 54)
    save_button.add_theme_font_size_override("font_size", 16)
    save_button.add_theme_color_override("font_color", Color("#080D0B"))

    var button_style := StyleBoxFlat.new()
    button_style.bg_color = Color("#39FF88")
    button_style.set_corner_radius_all(8)
    save_button.add_theme_stylebox_override("normal", button_style)

    var hover_style := button_style.duplicate()
    hover_style.bg_color = Color("#70FFAA")
    save_button.add_theme_stylebox_override("hover", hover_style)
    save_button.pressed.connect(_save_profile)
    layout.add_child(save_button)

    status_label = Label.new()
    status_label.text = "PROFILE SETUP"
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 10)
    status_label.add_theme_color_override("font_color", Color("#668575"))
    layout.add_child(status_label)

func _get_saved_name() -> String:
    var config := ConfigFile.new()
    if config.load(PLAYER_FILE) == OK:
        return str(config.get_value("player", "name", DEFAULT_NAME))
    return DEFAULT_NAME

func _save_profile() -> void:
    var entered_name := player_name_input.text.strip_edges()

    if entered_name.is_empty():
        status_label.text = "PLEASE ENTER A PLAYER NAME"
        return

    var config := ConfigFile.new()
    config.set_value("player", "name", entered_name)
    config.set_value("player", "id", player_id)

    var error := config.save(PLAYER_FILE)

    if error == OK:
        status_label.text = "PROFILE SAVED SUCCESSFULLY"
    else:
        status_label.text = "ERROR SAVING PROFILE"
