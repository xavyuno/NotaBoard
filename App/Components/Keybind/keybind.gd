extends HBoxContainer

var Keybind : InputEvent
var Event := ""

func _ready() -> void:
	$Title.text = str(Keybind.as_text().replace(" - Physical", ""))

func _on_remove_pressed() -> void:
	Settings.Data["SavedKeybinds"][Event].erase(Keybind)
	InputMap.action_erase_event(Event, Keybind)
	queue_free()
