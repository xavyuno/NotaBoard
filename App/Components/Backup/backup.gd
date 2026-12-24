extends HBoxContainer

var Title = ""

func _ready() -> void:
	$Title.text = Title
	User.connect("SearchBackup", Searched)

func DeleteBackup():
	OS.move_to_trash(ProjectSettings.globalize_path("user://AutoSave/" + Title))
	get_parent().get_parent().get_parent().Refresh()

func Loadbackup():
	System.LoadBackups(Title)

func Searched(Query : String):
	if Query.similarity($Title.text.to_lower()) >= 0.1:
		visible = true
	else:
		visible = false
