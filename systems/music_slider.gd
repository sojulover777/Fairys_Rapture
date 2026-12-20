extends HSlider

@export var m_audio_bus_name: String
@onready var m_percents = $Label

var m_audio_bus_id

func _ready() -> void:
	m_audio_bus_id = AudioServer.get_bus_index(m_audio_bus_name)
	m_percents.text = "100%"

func _on_value_changed(value: float) -> void:
	var db = linear_to_db(value)
	AudioServer.set_bus_volume_db(m_audio_bus_id, db)
	m_percents.text = str(int(value*100)) + "%"


func _on_check_button_toggled(toggled_on: bool) -> void:
	pass # Replace with function body.
