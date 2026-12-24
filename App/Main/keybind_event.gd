extends HBoxContainer

@onready var title = $Title

var Event := ""
var Changing := false

func _ready() -> void:
	title.title = Event
	if Settings.Data["SavedKeybinds"][Event].size() >= 1:
		for i in Settings.Data["SavedKeybinds"][Event]:
			var KB = preload("res://App/Components/Keybind/keybind.tscn").instantiate()
			KB.Keybind = i
			KB.Event = Event
			InputMap.action_add_event(Event, i)
			$Title/Holder.add_child(KB)

func _on_add_pressed() -> void:
	Changing = true

func _input(event: InputEvent) -> void:
	if event is InputEventKey and Changing and !event.as_text() in ["Ctrl", "Alt", "Shift"]:
		Changing = false
		var KB = preload("res://App/Components/Keybind/keybind.tscn").instantiate()
		KB.Keybind = event
		KB.Event = Event
		Settings.Data["SavedKeybinds"][Event].append(event)
		InputMap.action_add_event(Event, event)
		$Title/Holder.add_child(KB)
		Settings.emit_signal("SettingsChanged")
