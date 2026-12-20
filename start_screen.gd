extends Node2D

# --- УЗЛЫ ПАРАЛЛАКСА И МЕНЮ ---
@onready var parallax_back = $ParallaxLayer_Back
@onready var parallax_mid = $ParallaxLayer_Mid
@onready var parallax_front = $ParallaxLayer_Front
@onready var settings = $SETTINGS_BIG
@onready var warning = $warning_body

# --- КОНСТАНТЫ ПАРАЛЛАКСА ---
const PARALLAX_FACTOR_BACK = -60.0
const PARALLAX_FACTOR_MID = -30.0 
const PARALLAX_FACTOR_FRONT = -10.0
const PARALLAX_SMOOTHING = 8.0

# --- ПЕРЕМЕННЫЕ ПАРАЛЛАКСА ---
var parallax_target_back = Vector2.ZERO
var parallax_target_mid = Vector2.ZERO
var parallax_target_front = Vector2.ZERO
var screen_center = Vector2.ZERO

# --- ПЕРЕМЕННЫЕ АНИМАЦИИ ЗАТЕМНЕНИЯ/ВЫСВЕТЛЕНИЯ---
var fade_overlay: ColorRect
var is_fading = false


func _ready() -> void:
	CombatState.big_menu_close.connect(_settings_closed)
	screen_center = get_viewport_rect().size / 2.0
	if parallax_back: parallax_target_back = parallax_back.position
	if parallax_mid: parallax_target_mid = parallax_mid.position
	if parallax_front: parallax_target_front = parallax_front.position
	
	# --- ИСПРАВЛЕНИЕ: Создаем CanvasLayer для корректной работы UI ---
	var ui_layer = CanvasLayer.new()
	ui_layer.layer = 100 # Гарантирует отрисовку поверх ВСЕХ Node2D в сцене
	add_child(ui_layer)
	
	# Создаем оверлей
	fade_overlay = ColorRect.new()
	fade_overlay.name = "FadeOverlay"
	# ВАЖНО: Изначально делаем его черным и непрозрачным, 
	# чтобы fade_to_light мог плавно "рассеять" его до прозрачности
	fade_overlay.color = Color(0, 0, 0, 1) 
	fade_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Теперь PRESET_FULL_RECT сработает корректно, так как родитель - CanvasLayer (который ведет себя как Control)
	fade_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	# Добавляем оверлей в слой, а не напрямую в Node2D
	ui_layer.add_child(fade_overlay)
	
	# Гарантируем, что узел полностью добавлен в дерево сцены
	await get_tree().process_frame
	
	# Запускаем анимацию появления
	await fade_to_light(2.0)


func _process(delta: float) -> void:
	var mouse_pos = get_viewport().get_mouse_position()
	var mouse_normalized = (mouse_pos - screen_center) / screen_center
	
	parallax_target_back = Vector2(
		mouse_normalized.x * PARALLAX_FACTOR_BACK,
		mouse_normalized.y * PARALLAX_FACTOR_BACK
	)
	parallax_target_mid = Vector2(
		mouse_normalized.x * PARALLAX_FACTOR_MID,
		mouse_normalized.y * PARALLAX_FACTOR_MID
	)
	parallax_target_front = Vector2(
		mouse_normalized.x * PARALLAX_FACTOR_FRONT,
		mouse_normalized.y * PARALLAX_FACTOR_FRONT
	)

	if parallax_back:
		parallax_back.position = parallax_back.position.lerp(parallax_target_back, delta * PARALLAX_SMOOTHING)
	if parallax_mid:
		parallax_mid.position = parallax_mid.position.lerp(parallax_target_mid, delta * PARALLAX_SMOOTHING)
	if parallax_front:
		parallax_front.position = parallax_front.position.lerp(parallax_target_front, delta * PARALLAX_SMOOTHING)

# ============================================================================
# АНИМАЦИИ ЗАТЕМНЕНИЯ И ВЫСВЕТЛЕНИЯ
# ============================================================================

func fade_to_dark(duration: float = 0.6, target_color: Color = Color(0, 0, 0, 1)) -> void:
	if not fade_overlay:
		print("[FADE WARNING] fade_overlay не создан. Пропуск анимации.")
		return
	if is_fading:
		return
	is_fading = true
	
	fade_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var tween = create_tween()
	tween.tween_property(fade_overlay, "color", target_color, duration) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	await tween.finished
	is_fading = false


func fade_to_light(duration: float = 0.6, from_color: Color = Color(0, 0, 0, 1)) -> void:
	if not fade_overlay:
		print("[FADE WARNING] fade_overlay не создан. Пропуск анимации.")
		return
	if is_fading:
		return
	is_fading = true
	
	fade_overlay.color = from_color
	fade_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var tween = create_tween()
	tween.tween_property(fade_overlay, "color", Color(0, 0, 0, 0), duration) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	
	await tween.finished
	
	fade_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	is_fading = false


func set_fade_state(is_dark: bool) -> void:
	if not fade_overlay:
		return
	if is_dark:
		fade_overlay.color = Color(0, 0, 0, 1)
	else:
		fade_overlay.color = Color(0, 0, 0, 0)



func _on_start_pressed() -> void:
	await fade_to_dark(2.0)
	get_tree().change_scene_to_file("res://game.tscn")

func _on_exit_pressed() -> void:
	CombatState.pop_in(warning)

func _settings_closed() -> void:
	CombatState.pop_out(settings)

func _on_options_pressed() -> void:
	CombatState.pop_in(settings)


func _on_yesyesyes_pressed() -> void:
	await fade_to_dark(2.0)
	get_tree().quit()


func _on_nonono_pressed() -> void:
	CombatState.pop_out(warning)
