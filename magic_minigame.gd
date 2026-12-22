extends Control

@onready var progress_bar = $ProgressBar
var concentration_points = 0.0
var speed = 80.0

const MAX = 55.0
const MIN = 50.0

const NORM_MAX = 60.0
const NORM_MIN = 45.0

func _process(delta: float) -> void:
	if CombatState.minigame_active:
		if Input.is_action_pressed("ui_accept"):
			concentration_points += speed * delta
		
		elif Input.is_action_just_released("ui_accept"):
			if concentration_points >= MIN and concentration_points <= MAX:
				CombatState.mana_player += int(CombatState.last_dep * 0.15)	
			elif concentration_points >= NORM_MIN and concentration_points <= MIN or concentration_points >= MAX and concentration_points <= NORM_MAX:
				CombatState.mana_player += int(CombatState.last_dep * 0.5)
			elif concentration_points < NORM_MIN:
				CombatState.mana_player -= int(CombatState.last_dep * 0.5)
			else:
				CombatState.hp_player -= 5
			concentration_points = 0.0 
			CombatState.magic_minigame_passed.emit()
			CombatState.minigame_active = false
		
		if not Input.is_action_pressed("ui_accept"):
			concentration_points = move_toward(concentration_points, 0.0, (speed * 0.5) * delta)
		concentration_points = clamp(concentration_points, 0.0, 100.0)
		progress_bar.value = concentration_points
