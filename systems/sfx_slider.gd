extends HSlider

@export var audio_bus_name: String
@onready var percents = $Label

var audio_bus_id

func _ready() -> void:
	audio_bus_id = AudioServer.get_bus_index(audio_bus_name)
	percents.text = "100%"

func _on_value_changed(value: float) -> void:
	var db = linear_to_db(value)
	AudioServer.set_bus_volume_db(audio_bus_id, db)
	percents.text = str(int(value*100)) + "%"
