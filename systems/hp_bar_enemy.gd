extends Control

@onready var hp_bar = $Hp
@onready var hp_delay_bar = $Hp_delay_bar
@onready var hp_text = $hp_text
@onready var hp_max_text = $l/hp_max_text
@onready var enemy_name = $Label
@onready var status_sprite = $status_sprite_enemy
@onready var floating_text = $Hp/funny_numbers

var display_hp: float = 0.0
var display_delay_hp: float = 0.0
var current_max_hp: float = 100.0
var status = ""
var previous_hp: float = 0.0
var suppress_next_auto_text = false

var hp_speed = 200.0
var delay_speed = 80.0

const COLOR_DAMAGE = Color(1.0, 0.2, 0.2)
const COLOR_HEAL = Color(0.2, 1.0, 0.4)
const COLOR_CRIT = Color(1.0, 0.9, 0.2)


func _ready() -> void:
	if CombatState.current_enemy.is_empty():
		return
	enemy_name.text = CombatState.current_enemy.get("name", "null")

	current_max_hp = CombatState.current_enemy.get("max_hp", 100)
	display_hp = CombatState.current_enemy.get("hp", 0)
	display_delay_hp = display_hp
	previous_hp = display_hp
	
	hp_bar.max_value = current_max_hp
	hp_delay_bar.max_value = current_max_hp
	
	hp_bar.value = display_hp
	hp_delay_bar.value = display_delay_hp
	
	_update_text(display_hp, current_max_hp)


func _process(delta: float) -> void:
	match CombatState.enemy_element:
		0: status = "neutral"
		1: status = "fire"
		2: status = "blood"
		3: status = "water"
		4: status = "metal"
		5: status = "bile"
	
	if status_sprite.animation != status:
		if status_sprite.sprite_frames.has_animation(status):
			status_sprite.play(status)
	
	if CombatState.current_enemy.is_empty():
		return
		
	var real_hp = float(CombatState.current_enemy.get("hp", 0))
	var real_max = float(CombatState.current_enemy.get("max_hp", 100))
	
	if real_max != current_max_hp:
		current_max_hp = real_max
		hp_bar.max_value = current_max_hp
		hp_delay_bar.max_value = current_max_hp
		display_hp = real_hp
		display_delay_hp = real_hp
		previous_hp = real_hp
		_update_text(real_hp, real_max)
		return

	# Отслеживание изменений HP
	if real_hp < previous_hp:
		if not suppress_next_auto_text:
			var damage = int(previous_hp - real_hp)
			spawn_floating_text("-" + str(damage), COLOR_DAMAGE, false, 0)
		else:
			suppress_next_auto_text = false
	elif real_hp > previous_hp:
		var heal = int(real_hp - previous_hp)
		spawn_floating_text("+" + str(heal), COLOR_HEAL, false, 0)
	previous_hp = real_hp

	if display_hp != real_hp:
		display_hp = move_toward(display_hp, real_hp, hp_speed * delta)
		hp_bar.value = display_hp
		_update_text(display_hp, real_max)

	if real_hp > display_delay_hp:
		display_delay_hp = real_hp
		hp_delay_bar.value = display_delay_hp
	elif display_delay_hp > display_hp:
		display_delay_hp = move_toward(display_delay_hp, display_hp, delay_speed * delta)
		hp_delay_bar.value = display_delay_hp
	else:
		display_delay_hp = display_hp
		hp_delay_bar.value = display_delay_hp


func _update_text(hp: float, max_hp: float):
	hp_text.text = str(int(hp))
	hp_max_text.text = str(int(max_hp))
	
	if hp / max_hp <= 0.2:
		hp_text.modulate = Color(1.0, 0.3, 0.3)
		hp_max_text.modulate = Color(1.0, 0.3, 0.3)
	else:
		hp_text.modulate = Color(1.0, 1.0, 1.0)
		hp_max_text.modulate = Color(1.0, 1.0, 1.0)

func spawn_floating_text(text: String, color: Color, is_crit: bool, offset_y: int) -> void:
	var label = Label.new()
	label.text = text
	var font := load("res://fonts/ClickClack.ttf")
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 48 if is_crit else 40)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.z_index = 100
	
	# Фиксированный размер для корректного центрирования
	var label_width = 240.0
	var label_height = 60.0
	label.custom_minimum_size = Vector2(label_width, label_height)
	label.size = Vector2(label_width, label_height)
	label.pivot_offset = Vector2(label_width / 2, label_height / 2)
	
	get_tree().current_scene.add_child(label)
	
	var hp_global_rect = hp_bar.get_global_rect()
	var center_x = hp_global_rect.position.x + hp_global_rect.size.x / 2
	var top_y = hp_global_rect.position.y
	
	label.global_position = Vector2(
		center_x - label_width / 2,
		top_y - label_height + offset_y
	)
	label.modulate.a = 0.0
	label.scale = Vector2(0.3, 0.3)
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "scale", Vector2(1.3 if is_crit else 1.1, 1.3 if is_crit else 1.1), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 1.0, 0.15)
	
	await get_tree().create_timer(0.15).timeout
	
	tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 60, 0.9).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.9)
	tween.tween_property(label, "scale", Vector2(1.0, 1.0), 0.9)
	
	await tween.finished
	label.queue_free()

func show_crit_damage(damage: int) -> void:
	suppress_next_auto_text = true
	spawn_floating_text("КРИТ -" + str(damage), COLOR_CRIT, true, 0)
