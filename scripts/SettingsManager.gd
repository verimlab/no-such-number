extends Node

const CONFIG_PATH = "user://settings.cfg"

var current_window_mode: int = 0  # 0: Windowed, 1: Fullscreen, 2: Borderless
var current_resolution_idx: int = 0
var vsync_enabled: bool = true

const RESOLUTIONS = [
	Vector2i(1920, 1080),
	Vector2i(1600, 900),
	Vector2i(1366, 768),
	Vector2i(1280, 720)
]

func _ready() -> void:
	load_settings()

func apply_window_mode(mode_idx: int) -> void:
	current_window_mode = mode_idx
	match mode_idx:
		0: # Windowed
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			_set_window_size(RESOLUTIONS[current_resolution_idx])
		1: # Fullscreen (Exclusive)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		2: # Borderless Windowed / Fullscreen
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
			var screen_id = DisplayServer.window_get_current_screen()
			var screen_size = DisplayServer.screen_get_size(screen_id)
			DisplayServer.window_set_position(Vector2i.ZERO)
			DisplayServer.window_set_size(screen_size)
	save_settings()

func apply_resolution(res_idx: int) -> void:
	if res_idx >= 0 and res_idx < RESOLUTIONS.size():
		current_resolution_idx = res_idx
		if current_window_mode == 0: # Only resize OS window if in standard Windowed mode
			_set_window_size(RESOLUTIONS[res_idx])
		save_settings()

func _set_window_size(target_res: Vector2i) -> void:
	DisplayServer.window_set_size(target_res)
	var screen_id = DisplayServer.window_get_current_screen()
	var screen_rect = DisplayServer.screen_get_usable_rect(screen_id)
	var target_pos = screen_rect.position + (screen_rect.size - target_res) / 2
	DisplayServer.window_set_position(target_pos)

func apply_vsync(enabled: bool) -> void:
	vsync_enabled = enabled
	if enabled:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	save_settings()

func find_closest_res_idx(win_size: Vector2i) -> int:
	for i in range(RESOLUTIONS.size()):
		if RESOLUTIONS[i] == win_size:
			return i
	return 0

func save_settings() -> void:
	var config = ConfigFile.new()
	config.set_value("graphics", "window_mode", current_window_mode)
	config.set_value("graphics", "resolution_idx", current_resolution_idx)
	config.set_value("graphics", "vsync", vsync_enabled)
	config.save(CONFIG_PATH)

func load_settings() -> void:
	var config = ConfigFile.new()
	var err = config.load(CONFIG_PATH)
	if err == OK:
		current_window_mode = config.get_value("graphics", "window_mode", 0)
		current_resolution_idx = config.get_value("graphics", "resolution_idx", 0)
		vsync_enabled = config.get_value("graphics", "vsync", true)
	else:
		var initial_size = DisplayServer.window_get_size()
		current_resolution_idx = find_closest_res_idx(initial_size)
		
	apply_window_mode(current_window_mode)
	apply_vsync(vsync_enabled)
