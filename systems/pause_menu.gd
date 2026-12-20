extends Control

@onready var settings_big = $SETTINGS_BIG_BODY/SETTINGS_BIG

func _ready() -> void:
	CombatState.big_menu_close.connect(_big_menu_closed)
	CombatState.big_menu_open.connect(_big_menu_opened)

func _big_menu_closed():
	CombatState.pop_out(settings_big)

func _big_menu_opened():
	CombatState.pop_in(settings_big)
