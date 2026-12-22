extends Control

@onready var progress_bar = $ProgressBar
var speed = 50.0

const MAX = 55.0
const MIN = 50.0

const NORM_MAX = 60.0
const NORM_MIN = 45.0

func _process(delta: float) -> void:
	if CombatState.minigame_active:
		if Input.is_action_pressed("ui_accept"):
			CombatState.concentration_points += speed * delta
			
		if CombatState.concentration_points >= 100:
			CombatState.hp_player -= 5
			CombatState.magic_minigame_passed.emit()
			CombatState.minigame_active = false
			CombatState.concentration_points = 0.0 
			
		elif Input.is_action_just_released("ui_accept"):
			if CombatState.concentration_points >= MIN and CombatState.concentration_points <= MAX:
				CombatState.mana_player += int(CombatState.last_dep * 0.15)	
			elif CombatState.concentration_points >= NORM_MIN and CombatState.concentration_points <= MIN or CombatState.concentration_points >= MAX and CombatState.concentration_points <= NORM_MAX:
				CombatState.mana_player += int(CombatState.last_dep * 0.5)
			elif CombatState.concentration_points < NORM_MIN:
				CombatState.mana_player -= int(CombatState.last_dep * 0.5)
			else:
				CombatState.hp_player -= 5
			CombatState.concentration_points = 0.0 
			CombatState.magic_minigame_passed.emit()
			CombatState.minigame_active = false
		
		if not Input.is_action_pressed("ui_accept"):
			CombatState.concentration_points = move_toward(CombatState.concentration_points, 0.0, (speed * 0.5) * delta)
		CombatState.concentration_points = clamp(CombatState.concentration_points, 0.0, 100.0)
		progress_bar.value = CombatState.concentration_points
