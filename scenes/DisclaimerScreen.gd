extends Control

@onready var icon_label: Label = $VBoxContainer/IconLabel
@onready var container: VBoxContainer = $VBoxContainer
var is_transitioning: bool = false
var main_tween: Tween

func _ready() -> void:
	# Set white FontAwesome warning triangle icon (U+F071)
	icon_label.text = char(0xF071)
	container.modulate.a = 0.0
	
	main_tween = create_tween()
	# Fade in
	main_tween.tween_property(container, "modulate:a", 1.0, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# Display duration
	main_tween.tween_interval(4.0)
	# Fade out
	main_tween.tween_property(container, "modulate:a", 0.0, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	# Transition
	main_tween.tween_callback(go_next)

func _input(event: InputEvent) -> void:
	if is_transitioning:
		return
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed):
		if main_tween and main_tween.is_running():
			main_tween.kill()
		fade_and_exit()

func fade_and_exit() -> void:
	if is_transitioning:
		return
	is_transitioning = true
	var exit_tween = create_tween()
	exit_tween.tween_property(container, "modulate:a", 0.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	exit_tween.tween_callback(go_next)

func go_next() -> void:
	is_transitioning = true
	if ResourceLoader.exists("res://scenes/MainMenu.tscn"):
		get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
