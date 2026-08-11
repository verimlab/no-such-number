extends Control

@onready var container: Control = $MarginContainer
@onready var new_game_btn: Button = $MarginContainer/VBoxContainer/MenuButtons/NewGameBtn
@onready var load_btn: Button = $MarginContainer/VBoxContainer/MenuButtons/LoadBtn
@onready var settings_btn: Button = $MarginContainer/VBoxContainer/MenuButtons/SettingsBtn
@onready var archive_btn: Button = $MarginContainer/VBoxContainer/MenuButtons/ArchiveBtn
@onready var quit_btn: Button = $MarginContainer/VBoxContainer/MenuButtons/QuitBtn

# Settings Modal nodes
@onready var settings_modal: Control = $SettingsModal
@onready var mode_select_btn: OptionButton = $SettingsModal/CenterContainer/ModalBox/GridContainer/ModeSelectBtn
@onready var res_select_btn: OptionButton = $SettingsModal/CenterContainer/ModalBox/GridContainer/ResSelectBtn
@onready var vsync_toggle_btn: CheckButton = $SettingsModal/CenterContainer/ModalBox/GridContainer/VSyncToggleBtn
@onready var apply_settings_btn: Button = $SettingsModal/CenterContainer/ModalBox/SettingsButtons/ApplySettingsBtn
@onready var close_settings_btn: Button = $SettingsModal/CenterContainer/ModalBox/SettingsButtons/CloseSettingsBtn

# Quit Modal nodes
@onready var quit_modal: Control = $QuitConfirmModal
@onready var confirm_quit_btn: Button = $QuitConfirmModal/CenterContainer/ModalBox/ModalButtons/ConfirmQuitBtn
@onready var cancel_quit_btn: Button = $QuitConfirmModal/CenterContainer/ModalBox/ModalButtons/CancelQuitBtn

# Draft settings state until Apply is pressed
var pending_window_mode: int = 0
var pending_resolution_idx: int = 0
var pending_vsync: bool = true

func _ready() -> void:
	# Set FontAwesome icons programmatically
	new_game_btn.text = "  " + char(0xF04B) + "   Новая игра"
	load_btn.text = "  " + char(0xF15C) + "   Загрузить"
	settings_btn.text = "  " + char(0xF013) + "   Настройки"
	archive_btn.text = "  " + char(0xF02D) + "   Архив концовок"
	quit_btn.text = "  " + char(0xF011) + "   Выход"
	
	apply_settings_btn.text = "  " + char(0xF00C) + "   Применить"
	close_settings_btn.text = "  " + char(0xF00D) + "   Закрыть"
	confirm_quit_btn.text = "  " + char(0xF00C) + "   Да, выйти"
	cancel_quit_btn.text = "  " + char(0xF00D) + "   Отмена"
	
	# Connect Main Menu buttons
	new_game_btn.pressed.connect(_on_new_game_pressed)
	load_btn.pressed.connect(_on_load_pressed)
	settings_btn.pressed.connect(open_settings_modal)
	archive_btn.pressed.connect(_on_archive_pressed)
	quit_btn.pressed.connect(open_quit_modal)
	
	# Connect Settings controls
	apply_settings_btn.pressed.connect(_on_apply_settings_pressed)
	close_settings_btn.pressed.connect(close_settings_modal)
	mode_select_btn.item_selected.connect(func(idx): pending_window_mode = idx)
	res_select_btn.item_selected.connect(func(idx): pending_resolution_idx = idx)
	vsync_toggle_btn.toggled.connect(func(toggled): pending_vsync = toggled)
	
	# Connect Quit controls
	confirm_quit_btn.pressed.connect(_on_confirm_quit)
	cancel_quit_btn.pressed.connect(close_quit_modal)
	
	settings_modal.visible = false
	quit_modal.visible = false
	
	container.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(container, "modulate:a", 1.0, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if settings_modal.visible:
			close_settings_modal()
		elif quit_modal.visible:
			close_quit_modal()
		else:
			open_quit_modal()

# Settings Modal logic
func open_settings_modal() -> void:
	pending_window_mode = SettingsManager.current_window_mode
	pending_resolution_idx = SettingsManager.current_resolution_idx
	pending_vsync = SettingsManager.vsync_enabled
	
	mode_select_btn.selected = pending_window_mode
	res_select_btn.selected = pending_resolution_idx
	vsync_toggle_btn.button_pressed = pending_vsync
	
	settings_modal.visible = true
	settings_modal.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(settings_modal, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func close_settings_modal() -> void:
	var tween = create_tween()
	tween.tween_property(settings_modal, "modulate:a", 0.0, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): settings_modal.visible = false)

func _on_apply_settings_pressed() -> void:
	SettingsManager.apply_window_mode(pending_window_mode)
	SettingsManager.apply_resolution(pending_resolution_idx)
	SettingsManager.apply_vsync(pending_vsync)

# Quit Modal logic
func open_quit_modal() -> void:
	quit_modal.visible = true
	quit_modal.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(quit_modal, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func close_quit_modal() -> void:
	var tween = create_tween()
	tween.tween_property(quit_modal, "modulate:a", 0.0, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): quit_modal.visible = false)

func _on_confirm_quit() -> void:
	get_tree().quit()

func _on_new_game_pressed() -> void:
	print("New game pressed")

func _on_load_pressed() -> void:
	print("Load pressed")

func _on_archive_pressed() -> void:
	print("Archive pressed")
