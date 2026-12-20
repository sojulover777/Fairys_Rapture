extends TextureButton

func _on_pressed() -> void:
	CombatState.big_menu_close.emit()
