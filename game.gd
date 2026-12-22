extends Node2D

@onready var inventory = $Inventory_game
@onready var settings_small = $pause_menu


var inventory_open := false
var settings_small_open := false

func _ready() -> void:
	CombatState.small_menu_close.connect(_small_menu_closed)
	CombatState.inventory_closed.connect(_close_inventory)

func _input(event):
	if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed and not event.echo:
		if settings_small_open:
			pass
		else:
			_small_menu_opened()
		
	if event is InputEventKey and event.keycode == KEY_I and event.pressed and not event.echo:
		if inventory_open:
			CombatState.inventory_workaround_disable.emit()
			_close_inventory()
		else:
			CombatState.inventory_workaround_enable.emit()
			_open_inventory()

func _open_inventory():
	inventory_open = true
	CombatState.is_busy = true
	CombatState.pop_in(inventory)

func _close_inventory():
	inventory_open = false
	CombatState.is_busy = false
	CombatState.pop_out(inventory)

func _small_menu_opened():
	settings_small_open = true
	CombatState.is_busy = true
	CombatState.pop_in(settings_small)

func _small_menu_closed():
	settings_small_open = false
	CombatState.is_busy = false
	CombatState.pop_out(settings_small)
