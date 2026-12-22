extends Control

@onready var hp_bar = $Hp
@onready var hp_delay_bar = $Hp_delay_bar
@onready var mana_bar = $Mana
@onready var mana_delay_bar = $Mana_delay_bar 

@onready var hp_text = $hp_text
@onready var hp_max_text = $hp_max_text
@onready var mp_text = $mp_text
@onready var mp_max_text = $mp_max_text
@onready var stress_status = $Poebalo

var floating_text_tween: Tween

var display_hp = 0.0
var display_hp_delay = 0.0
var display_mana = 0.0
var display_mana_delay = 0.0

var previous_hp = 0.0
var previous_mana = 0.0
var suppress_next_auto_text = false

const COLOR_DAMAGE = Color(1.0, 0.2, 0.2)
const COLOR_HEAL = Color(0.2, 1.0, 0.4)
const COLOR_MANA_DAMAGE = Color(0.3, 0.5, 1.0)
const COLOR_MANA_HEAL = Color(0.4, 0.8, 1.0)
const COLOR_CRIT = Color(1.0, 0.9, 0.2)


func _ready() -> void:
	display_hp = CombatState.hp_player
	display_hp_delay = CombatState.hp_player
	previous_hp = CombatState.hp_player
	
	display_mana = CombatState.mana_player
	display_mana_delay = CombatState.mana_player
	previous_mana = CombatState.mana_player
	


func _process(delta: float) -> void:
	_update_hp_logic(delta)
	_update_mana_logic(delta)
	stress_status.play(CombatState.stress)
	
	_check_hp_changes()
	_check_mana_changes()


func _check_hp_changes() -> void:
	var current_hp = CombatState.hp_player
	
	if current_hp < previous_hp:
		if not suppress_next_auto_text:
			var damage = int(previous_hp - current_hp)
			spawn_floating_text("-" + str(damage), COLOR_DAMAGE, false, 0)
		else:
			suppress_next_auto_text = false
	elif current_hp > previous_hp:
		var heal = int(current_hp - previous_hp)
		spawn_floating_text("+" + str(heal), COLOR_HEAL, false, 0)
	
	previous_hp = current_hp


func _check_mana_changes() -> void:
	var current_mana = CombatState.mana_player
	
	if current_mana < previous_mana:
		var cost = int(previous_mana - current_mana)
		spawn_floating_text("-" + str(cost) + " MP", COLOR_MANA_DAMAGE, false, -20)
	elif current_mana > previous_mana:
		var restore = int(current_mana - previous_mana)
		spawn_floating_text("+" + str(restore) + " MP", COLOR_MANA_HEAL, false, -20)
	
	previous_mana = current_mana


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

func _update_hp_logic(delta: float) -> void:
	if display_hp != CombatState.hp_player:
		display_hp = move_toward(display_hp, CombatState.hp_player, 150 * delta)
	
	if CombatState.hp_player > display_hp_delay:
		display_hp_delay = CombatState.hp_player
	elif display_hp_delay > display_hp:
		display_hp_delay = move_toward(display_hp_delay, display_hp, 40 * delta)
	
	hp_bar.max_value = CombatState.hp_player_max
	hp_bar.value = display_hp
	
	hp_delay_bar.max_value = CombatState.hp_player_max
	hp_delay_bar.value = display_hp_delay
	
	hp_text.text = str(int(display_hp))
	hp_max_text.text = str(int(CombatState.hp_player_max))


func _update_mana_logic(delta: float) -> void:
	if display_mana != CombatState.mana_player:
		display_mana = move_toward(display_mana, CombatState.mana_player, 150 * delta)
	
	if CombatState.mana_player > display_mana_delay:
		display_mana_delay = CombatState.mana_player
	elif display_mana_delay > display_mana:
		display_mana_delay = move_toward(display_mana_delay, display_mana, 40 * delta)
	
	mana_bar.max_value = CombatState.mana_player_max
	mana_bar.value = display_mana
	
	mana_delay_bar.max_value = CombatState.mana_player_max
	mana_delay_bar.value = display_mana_delay
	
	mp_text.text = str(int(display_mana))
	mp_max_text.text = str(int(CombatState.mana_player_max))


func show_crit_damage(damage: int) -> void:
	suppress_next_auto_text = true
	spawn_floating_text("КРИТ -" + str(damage), COLOR_CRIT, true, 0)
