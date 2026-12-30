extends Control

var story_container: VBoxContainer
var story_text: Label
var message_panel: PanelContainer
var message_label: Label
var continue_button: Button
var skip_button: Button
var status_label: Label

var story_parts: Array[String] = []
var current_part := 0
var is_animating := false

const BACKGROUND := Color("#080D0B")
const GREEN := Color("#39FF88")
const TEXT_COLOR := Color("#D7E5DC")
const MUTED := Color("#91A69A")

func _ready() -> void:
    layout_direction = Control.LAYOUT_DIRECTION_RTL if LanguageManager.is_rtl() else Control.LAYOUT_DIRECTION_LTR
    _build_interface()
    _prepare_story()
    _show_part()

func _build_interface() -> void:
    var background := ColorRect.new()
    background.color = BACKGROUND
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(background)

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 32)
    margin.add_theme_constant_override("margin_right", 32)
    margin.add_theme_constant_override("margin_top", 36)
    margin.add_theme_constant_override("margin_bottom", 36)
    add_child(margin)

    var main_layout := VBoxContainer.new()
    main_layout.add_theme_constant_override("separation", 24)
    margin.add_child(main_layout)

    var header := Label.new()
    header.text = "Z O U V I R O   /   B R E A C H"
    header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    header.add_theme_font_size_override("font_size", 17)
    header.add_theme_color_override("font_color", GREEN)
    main_layout.add_child(header)

    var line := ColorRect.new()
    line.color = Color("#286B46")
    line.custom_minimum_size = Vector2(0, 2)
    main_layout.add_child(line)

    var title := Label.new()
    title.text = LanguageManager.translate("story.title")
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 34)
    title.add_theme_color_override("font_color", GREEN)
    title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    main_layout.add_child(title)

    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    main_layout.add_child(spacer)

    story_container = VBoxContainer.new()
    story_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
    story_container.alignment = BoxContainer.ALIGNMENT_CENTER
    story_container.add_theme_constant_override("separation", 22)
    main_layout.add_child(story_container)

    story_text = Label.new()
    story_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    story_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    story_text.add_theme_font_size_override("font_size", 24)
    story_text.add_theme_color_override("font_color", TEXT_COLOR)
    story_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    story_text.custom_minimum_size = Vector2(0, 180)
    story_container.add_child(story_text)

    message_panel = PanelContainer.new()
    message_panel.visible = false

    var message_style := StyleBoxFlat.new()
    message_style.bg_color = Color("#111C16")
    message_style.border_color = GREEN
    message_style.set_border_width_all(2)
    message_style.set_corner_radius_all(12)
    message_style.content_margin_left = 18
    message_style.content_margin_right = 18
    message_style.content_margin_top = 22
    message_style.content_margin_bottom = 22
    message_panel.add_theme_stylebox_override("panel", message_style)
    story_container.add_child(message_panel)

    message_label = Label.new()
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.add_theme_font_size_override("font_size", 23)
    message_label.add_theme_color_override("font_color", GREEN)
    message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message_panel.add_child(message_label)

    var bottom_spacer := Control.new()
    bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    main_layout.add_child(bottom_spacer)

    status_label = Label.new()
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 16)
    status_label.add_theme_color_override("font_color", MUTED)
    main_layout.add_child(status_label)

    continue_button = Button.new()
    continue_button.text = LanguageManager.translate("story.continue")
    continue_button.custom_minimum_size = Vector2(0, 76)
    continue_button.add_theme_font_size_override("font_size", 24)
    continue_button.add_theme_color_override("font_color", BACKGROUND)

    var button_style := StyleBoxFlat.new()
    button_style.bg_color = GREEN
    button_style.set_corner_radius_all(12)

    var hover_style := button_style.duplicate()
    hover_style.bg_color = Color("#70FFAA")

    continue_button.add_theme_stylebox_override("normal", button_style)
    continue_button.add_theme_stylebox_override("hover", hover_style)
    continue_button.add_theme_stylebox_override("pressed", hover_style)
    continue_button.pressed.connect(_on_continue)
    main_layout.add_child(continue_button)

    skip_button = Button.new()
    skip_button.text = LanguageManager.translate("story.skip")
    skip_button.custom_minimum_size = Vector2(0, 54)
    skip_button.add_theme_font_size_override("font_size", 19)
    skip_button.add_theme_color_override("font_color", MUTED)
    skip_button.pressed.connect(_finish_story)
    main_layout.add_child(skip_button)

func _prepare_story() -> void:
    story_parts = [
        LanguageManager.translate("story.part1"),
        LanguageManager.translate("story.part2"),
        LanguageManager.translate("story.part3"),
        LanguageManager.translate("story.part4"),
        LanguageManager.translate("story.message"),
        LanguageManager.translate("story.part5"),
        LanguageManager.translate("story.welcome")
    ]

func _show_part() -> void:
    if current_part >= story_parts.size():
        _finish_story()
        return

    var is_message := current_part == 4
    message_panel.visible = is_message
    story_text.visible = not is_message

    if is_message:
        message_label.text = story_parts[current_part]
        message_panel.modulate.a = 0.0
        _animate_control(message_panel)
    else:
        story_text.text = story_parts[current_part]
        story_text.modulate.a = 0.0
        _animate_control(story_text)

    status_label.text = "%02d / %02d" % [current_part + 1, story_parts.size()]
    continue_button.text = LanguageManager.translate("story.continue")
    is_animating = true

func _animate_control(control: Control) -> void:
    var tween := create_tween()
    tween.tween_property(control, "modulate:a", 1.0, 0.8)
    await tween.finished
    is_animating = false

func _on_continue() -> void:
    if is_animating:
        var target: Control = message_panel if current_part == 4 else story_text
        target.modulate.a = 1.0
        is_animating = false
        return

    current_part += 1
    _show_part()

func _finish_story() -> void:
    get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")