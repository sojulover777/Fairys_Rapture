extends Control
@onready var close = $settings_bg/close
@onready var settings = $settings_bg/settings
@onready var save = $settings_bg/save
@onready var load = $settings_bg/load
@onready var main_menu = $settings_bg/main_menu
@onready var close_game = $settings_bg/close_game
@onready var warning = $warning_body
@onready var yes = $warning_body/ACHTUNG/YESYESYES
@onready var no = $warning_body/ACHTUNG/NONONO

var leaving_game = false

func _on_close_pressed() -> void:
	CombatState.bounce_press(close)
	await get_tree().create_timer(0.1).timeout
	CombatState.small_menu_close.emit()

func _on_settings_pressed() -> void:
	CombatState.bounce_press(settings)
	await get_tree().create_timer(0.1).timeout
	CombatState.big_menu_open.emit()

func _on_save_pressed() -> void:
	CombatState.bounce_press(save)
	await get_tree().create_timer(0.1).timeout

func _on_load_pressed() -> void:
	CombatState.bounce_press(load)
	await get_tree().create_timer(0.1).timeout

func _on_main_menu_pressed() -> void:
	CombatState.bounce_press(main_menu)
	await get_tree().create_timer(0.1).timeout
	CombatState.pop_in(warning)

func _on_close_game_pressed() -> void:
	leaving_game = true
	CombatState.bounce_press(close_game)
	await get_tree().create_timer(0.1).timeout
	CombatState.pop_in(warning)


func _on_yesyesyes_pressed() -> void:
	CombatState.is_busy = false
	if leaving_game:
		CombatState.pop_out(warning)
		CombatState.bounce_press(yes)
		await get_tree().create_timer(0.1).timeout
		get_tree().quit()
		leaving_game = false
	else:
		CombatState.pop_out(warning)
		CombatState.bounce_press(yes)
		await get_tree().create_timer(0.1).timeout
		get_tree().change_scene_to_file("res://start_screen.tscn")


func _on_nonono_pressed() -> void:
	CombatState.pop_out(warning)
	CombatState.bounce_press(no)
	if leaving_game:
		leaving_game = false
	await get_tree().create_timer(0.1).timeout
