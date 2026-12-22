extends Control

var counter1 = 0
@onready var right_btn = $right_button1
@onready var left_btn = $left_button1
@onready var spells_pictures = $Sprite2D/AnimatedSprite2D
@onready var spell_name = $Sprite2D/spell_name
@onready var spell_desciption = $Sprite2D/spell_name/spell_descritpion
@onready var guide = $Sprite2D/guide

var active_tweens = {}

func get_attacks() -> Array:
	return [
		{"type": "Догма", "damage": CombatState.get_spell_damage("Догма"),
		 "cost": CombatState.get_spell_cost("Догма"), "number": 1, "miss_chance": 12},
		{"type": "Клевета", "damage": CombatState.get_spell_damage("Клевета"),
		 "cost": CombatState.get_spell_cost("Клевета"), "number": 2, "miss_chance": 28},
		{"type": "Надрез", "damage": CombatState.get_spell_damage("Надрез"),
		 "cost": CombatState.get_spell_cost("Надрез"), "number": 3, "miss_chance": 5},
		{"type": "Вердикт", "damage": CombatState.get_spell_damage("Вердикт"),
		 "cost": CombatState.get_spell_cost("Вердикт"), "number": 4, "miss_chance": 3}
	]

func _ready() -> void:
	CombatState.ready_or_exit_in_witchcraft_menu_pressed.connect(_reset)
	spells_pictures.visible = false
	spell_desciption.text = ""

func _sprite_and_text():
	var attacks = get_attacks()
	var spell_data = attacks[counter1]
	var spell = spell_data["type"]
	
	CombatState.spell_changed.emit(spell_data)
	spell_name.text = spell
	spells_pictures.visible = true
	spells_pictures.play(spell)
	
	match spell:
		"Догма":
			spell_desciption.text = "Пластична и податлива,\nцентр жизни всего сущего."
		"Клевета":
			spell_desciption.text = "Страсть, уничтожающая саму себя,\nно дающая свет во тьме."
		"Надрез":
			spell_desciption.text = "Двуликая стихия,\nчто создаёт и разрушает."
		"Вердикт":
			spell_desciption.text = "Горькое подобие стихии,\nне обладающее формой."

func _on_left_button_1_pressed() -> void:
	CombatState.bounce_press(left_btn)
	CombatState.krutilkas_button.emit()
	var attacks = get_attacks()
	counter1 += 1
	if counter1 > (attacks.size() - 1):
		counter1 = 0
	_sprite_and_text()

func _on_right_button_1_pressed() -> void:
	CombatState.bounce_press(right_btn)
	CombatState.krutilkas_button.emit()
	var attacks = get_attacks()
	counter1 -= 1
	if counter1 < 0:
		counter1 = (attacks.size() - 1)
	_sprite_and_text()

func _reset() -> void:
	counter1 = 0
	spells_pictures.visible = false
	spells_pictures.stop()
	spell_name.text = ""
	spell_desciption.text = ""
	CombatState.spell_changed.emit(null)
