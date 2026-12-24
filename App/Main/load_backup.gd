extends Control

func Refresh():
	var dir = DirAccess.open("user://AutoSave")
	for i in $Scroll/Holder.get_children():
		i.queue_free()
	for i in dir.get_files():
		var Backup = preload("res://App/Components/Backup/backup.tscn").instantiate()
		Backup.Title = i
		$Scroll/Holder.add_child(Backup)

func _ready() -> void:
	Refresh()

func _on_refresh_pressed() -> void:
	Refresh()

func _on_search_text_changed(new_text: String) -> void:
	if new_text != "":
		$SearchEnd.start()
	else:
		$SearchEnd.stop()
		for i in $Scroll/Holder.get_children():
			i.visible = true

func _on_search_end_timeout() -> void:
	User.emit_signal("SearchBackup", $HBoxContainer/Search.text.to_lower())

func _on_create_pressed() -> void:
	System.BackupAll($HBoxContainer2/Name.text)
	Refresh()

func _on_name_text_submitted(new_text: String) -> void:
	System.BackupAll(new_text)
	Refresh()
