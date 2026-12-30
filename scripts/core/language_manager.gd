extends Node

signal language_changed(language_code: String)

const SETTINGS_FILE := "user://settings.cfg"
const DEFAULT_LANGUAGE := "en"

var current_language := DEFAULT_LANGUAGE

const TRANSLATIONS := {
    "en": {
        "splash.tagline": "ENTER THE DIGITAL UNDERWORLD",
        "splash.initializing": "INITIALIZING SYSTEM...",
        "splash.ready": "SYSTEM READY",
        "language.title": "SELECT LANGUAGE",
        "language.description": "Choose your preferred language",
        "language.status": "LANGUAGE SETTINGS",
        "language.persian": "فارسی",
        "language.english": "ENGLISH",
        "language.saving": "SAVING...",
        "language.save_error": "ERROR SAVING LANGUAGE",
        "profile.title": "CREATE YOUR PROFILE",
        "profile.description": "Your identity in the game",
        "profile.avatar": "DEFAULT AVATAR",
        "profile.player_name": "PLAYER NAME",
        "profile.placeholder": "Enter your name",
        "profile.player_id": "PLAYER ID",
        "profile.save": "SAVE PROFILE",
        "profile.status": "PROFILE SETUP",
        "profile.back": "BACK",
        "profile.saved": "PROFILE SAVED SUCCESSFULLY",
        "profile.enter_name": "PLEASE ENTER A PLAYER NAME",
        "profile.save_error": "ERROR SAVING PROFILE"
    },
    "fa": {
        "splash.tagline": "ورود به دنیای زیرزمینی دیجیتال",
        "splash.initializing": "در حال راه‌اندازی سیستم...",
        "splash.ready": "سیستم آماده است",
        "language.title": "انتخاب زبان",
        "language.description": "زبان موردنظر خود را انتخاب کنید",
        "language.status": "تنظیمات زبان",
        "language.persian": "فارسی",
        "language.english": "ENGLISH",
        "language.saving": "در حال ذخیره...",
        "language.save_error": "خطا در ذخیره زبان",
        "profile.title": "ساخت پروفایل",
        "profile.description": "هویت شما در بازی",
        "profile.avatar": "آواتار پیش‌فرض",
        "profile.player_name": "نام بازیکن",
        "profile.placeholder": "نام خود را وارد کنید",
        "profile.player_id": "شناسه بازیکن",
        "profile.save": "ذخیره پروفایل",
        "profile.status": "تنظیم پروفایل",
        "profile.back": "بازگشت",
        "profile.saved": "پروفایل با موفقیت ذخیره شد",
        "profile.enter_name": "لطفاً نام بازیکن را وارد کنید",
        "profile.save_error": "خطا در ذخیره پروفایل"
    }
}

func _ready() -> void:
    load_language()

func load_language() -> void:
    var config := ConfigFile.new()
    var error := config.load(SETTINGS_FILE)

    if error == OK:
        current_language = str(
            config.get_value("settings", "language", DEFAULT_LANGUAGE)
        )
    else:
        current_language = DEFAULT_LANGUAGE

    if not TRANSLATIONS.has(current_language):
        current_language = DEFAULT_LANGUAGE

    _apply_direction()

func set_language(language_code: String) -> bool:
    if not TRANSLATIONS.has(language_code):
        return false

    var config := ConfigFile.new()
    config.set_value("settings", "language", language_code)

    var error := config.save(SETTINGS_FILE)
    if error != OK:
        return false

    current_language = language_code
    _apply_direction()
    language_changed.emit(current_language)
    return true

func translate(key: String) -> String:
    var language_data: Dictionary = TRANSLATIONS.get(
        current_language,
        TRANSLATIONS[DEFAULT_LANGUAGE]
    )
    return str(language_data.get(key, key))

func is_rtl() -> bool:
    return current_language == "fa"

func _apply_direction() -> void:
    if is_rtl():
        TranslationServer.set_locale("fa")
    else:
        TranslationServer.set_locale("en")