extends Node

signal BackupLoaded

const APIfILE = "res://.API"
const MAINDIR = "user://"
const SAVEFILE = "Save"
const SETTINGSFILE = "Settings"
const HISTORYFILE = "History"
const CANVASFILE = "Canvas"
const EXTENSION = ".txt"
const AUTOSAVELOC = "AutoSave/"

var Saving := false

func _notification(what: int) -> void:
	if what in [
	NOTIFICATION_EXIT_TREE,
	NOTIFICATION_WM_CLOSE_REQUEST,
	NOTIFICATION_WM_WINDOW_FOCUS_IN,
	NOTIFICATION_WM_WINDOW_FOCUS_OUT,
	NOTIFICATION_APPLICATION_FOCUS_IN
	]:
		SaveAll()
		BackupAll()

func GoTo(Info : Dictionary):
	if Info["ID"] != "Home":
		User.emit_signal("ChangeBoard", Info["ID"], User.Boards[Info["ID"]]["Title"], "", Info["Pos"]+(Info["Size"]/2), User.Boards[Info["ID"]]["CamZoom"])
	else:
		User.emit_signal("ChangeBoard", "Home", "Home", "", Info["Pos"]+(Info["Size"]/2), Settings.Data["CamZoomHome"])

func SaveAll():
	if User.TestingMode or Saving:
		Saving = false
		return
	Saving = true
	SaveStoreHistory()
	SaveRemoveHistory()
	SaveSettings()

func BackupAll(Identifier = ""):
	User.emit_signal("SaveObjectData")
	DirAccess.make_dir_absolute(MAINDIR + AUTOSAVELOC)
	var Date = Time.get_datetime_dict_from_system()
	if Identifier == "":
		Identifier = "_".join([Date.day, Date.month, Date.year])
	Identifier = Identifier.validate_filename()
	var file = FileAccess.open(MAINDIR + AUTOSAVELOC + Identifier + ".BACKUP", FileAccess.WRITE)
	var Success = file.store_var({
		"Settings" : Settings.Data,
		"Items" : User.StoredHistory,
		"History" : User.History
	}, true)
	if !Success:
		CreateNotif("Saving Failed", true)
	file.close()

func LoadBackups(fileLoc):
	User.StillLoading = true
	var file = FileAccess.open("user://AutoSave/" + fileLoc, FileAccess.READ)
	if file:
		var data : Dictionary= file.get_var(true)
		file.close()
		var Files = [System.SETTINGSFILE, System.SAVEFILE, System.HISTORYFILE]
		var Keys = ["Settings", "Items", "History"]
		for i in Files.size():
			System.SaveFile(System.MAINDIR + Files[i] + System.EXTENSION, data[Keys[i]])
		get_tree().reload_current_scene()

func GetAPI(Index) -> String:
	var file = FileAccess.open(APIfILE,FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	file.close()
	return data[Index]

func LoadFile(DIR):
	var fileSave = FileAccess.open(DIR, FileAccess.READ)
	if fileSave:
		var Data = fileSave.get_var(true)
		fileSave.close()
		return Data

func SaveFile(DIR, data):
	var fileSave = FileAccess.open(DIR, FileAccess.WRITE)
	if fileSave:
		fileSave.store_var(data, true)
		fileSave.close()

func SaveStoreHistory(start = "", end = ""):
	var fileSave = FileAccess.open(MAINDIR + start + SAVEFILE + end + EXTENSION, FileAccess.WRITE)
	if fileSave:
		fileSave.store_var(User.StoredHistory, true)
		fileSave.close()

func SaveSettings(start = "", end = ""):
	var fileSave = FileAccess.open(MAINDIR + start + SETTINGSFILE + end + EXTENSION, FileAccess.WRITE)
	if fileSave:
		fileSave.store_var(Settings.Data, true)
		fileSave.close()

func SwitchBoard(Page, Title = "", clear = true, track = true):
	if clear:
		Settings.Data["BoardForward"].clear()
	if track:
		Settings.Data["BoardBack"].append(Settings.Data["CurrentPage"])
	if Title == "":
		Title = Page

	if User.Boards.has(Page):
		Title = User.Boards[Page]["Title"]
		User.emit_signal("ChangeBoard", Page, Title, "", User.Boards[Page]["CamPos"], User.Boards[Page]["CamZoom"])
	else :
		if Settings.Data.has("CamPos" + str(Page)):
			User.emit_signal("ChangeBoard", Page, Title, "", Settings.Data["CamPos" + Page], Settings.Data["CamZoom" + Page])
		else:
			User.emit_signal("ChangeBoard", "Home", "Home", "", Settings.Data["CamPosHome"], Settings.Data["CamZoomHome"])
	User.emit_signal("BoardChanged")


func SaveRemoveHistory(start = "", end = ""):
	var file = FileAccess.open(MAINDIR + start + HISTORYFILE + end + EXTENSION , FileAccess.WRITE)
	if file:
		file.store_var(User.History, true)
		file.close()

func DateToString(date : Array):
	return str(date[0]) + "/" + str(date[1]) + "/" + str(date[2])

func StringToDate(string : String):
	var ToArry = string.split("/")
	return [int(ToArry[0]), int(ToArry[1]), int(ToArry[2])]

func CreateRectangle(p1: Vector2, p2: Vector2):
	var TopRight = Vector2(p2.x, p1.y)
	var BottomLeft = Vector2(p1.x, p2.y)
	var Vertices = PackedVector2Array()
	Vertices.append(p1)
	Vertices.append(TopRight)
	Vertices.append(p2)
	Vertices.append(BottomLeft) 
	Vertices.append(p1)
	return Vertices

func CreateWarning(Info):
	var WarningUI = preload("res://App/Components/Warning/warning.tscn").instantiate()
	WarningUI.Info = Info
	get_tree().current_scene.get_node("UI").add_child(WarningUI)
	return WarningUI

func AddObject(item, _atMouse = true, parent = null, extraData = {}, updateHistory = true, Previewing = false):
	var obj
	Theme.new()
	if item is PackedScene:
		obj = item.instantiate()
	elif item is Object:
		obj = item
	else:
		obj = load(item).instantiate()
	if extraData.has("Board"):
		obj.Data["Board"] = extraData["Board"]
	if !extraData.is_empty():
		obj.Data.merge(extraData, true)
	if !Previewing:
		Settings.Data["TotalItems"] += 1
		obj.Data["ItemID"] = Settings.Data["TotalItems"]
	if parent != null:
		if get_tree().current_scene.has_node("Boards/" + parent) != null:
			var board = preload("res://App/Assets/Scenes/NewBoard/NewBoard.tscn").instantiate()
			board.name = parent
			get_tree().current_scene.get_node("Boards").add_child(board)
		get_tree().current_scene.get_node("Boards/" + parent).call_deferred("add_child", obj)
		obj.Data["ID"] = parent
	else:
		if !get_tree().current_scene.get_node("Boards/" + Settings.Data["CurrentPage"]):
			get_tree().current_scene.get_node("Boards/Home").call_deferred("add_child", obj)
		else:
			get_tree().current_scene.get_node("Boards/" + Settings.Data["CurrentPage"]).call_deferred("add_child", obj)
		obj.Data["ID"] = Settings.Data["CurrentPage"]
	if GetSpecificType(obj, [Button, Control, TextEdit]):
		obj.position = User.MousePos
	if !extraData.is_empty() and (extraData["Pos"] != Vector2.ZERO and extraData["Size"] != Vector2.ZERO):
		obj.position = extraData["Pos"]
		obj.size = extraData["Size"]
	
	User.emit_signal("ObjectAdded", obj.Data, updateHistory)

func GetOrNull(Data : Dictionary, Comparison, Default, Type = null):
	if Data.has(Comparison):
		if Type != null:
			if typeof(Data[Comparison]) == Type:
				return Data[Comparison]
			else:
				return Default
		else:
			return Data[Comparison]
	else:
		return Default

func GetSpecificType(_Item, TypeArray: Array):
	var result = false
	for i in TypeArray:
		if typeof(_Item) == typeof(i):
			result = true
	return result

var Db_ref : FirebaseDatabaseReference = null
var Db_Data = {}
var DatabaseLoaded := false

func encode(data):
	return JSON.stringify(JSON.from_native(data, true))

func decode(data):
	return JSON.to_native(JSON.parse_string(data), true)

func SaveOnline():
	if Db_ref != null and DatabaseLoaded:
		Db_ref.update(Settings.Data["Email"].split("@")[0], 
		{
			"StoredItems" : encode(User.StoredHistory),
			"Settings" : encode(Settings.Data),
			"History" : encode(User.History)
		})
	else:
		CreateNotif("Failed to save to database")

func LoadOnline():
	if Db_ref != null and DatabaseLoaded:
		var FileData = [decode(Db_Data["StoredItems"]),
		decode(Db_Data["History"]),
		decode(Db_Data["Settings"])]
		var Files = [SAVEFILE, HISTORYFILE, SETTINGSFILE]
	
		for i in Files.size():
			var fileSave = FileAccess.open(MAINDIR + Files[i] + EXTENSION, FileAccess.WRITE)
			if fileSave:
				fileSave.store_var(FileData[i], true)
				fileSave.close()
		User.emit_signal("ApplySaveFile")
	else:
		CreateNotif("Failed to load from database")

func CreateNotif(Text : String, Warning = false):
	User.emit_signal("CreateNotif", Text, Warning)

func GetStyleOptions(node):
	var Output = []
	if node is Button:
		Output = ["normal", "pressed", "hover", "hover_pressed", "focus"]
	elif node is LineEdit or node is RichTextLabel or node is CodeEdit:
		Output = ["normal", "focus"]
	else:
		Output = ["normal", "pressed", "hover", "hover_pressed", "focus", "normal", "focus"]
	return Output

func GetFontColors(node):
	var Output = []
	if node is Button:
		Output = ["font_color", "font_focus_color", "font_pressed_color", "font_hover_color", "font_hover_pressed_color", ]
	elif node is CodeEdit or node is LineEdit:
		Output = ["font_color"]
	elif node is RichTextLabel:
		Output = ["default_color"]
	else:
		Output = ["font_color", "font_focus_color", "font_pressed_color", "font_hover_color", "font_hover_pressed_color", "font_color", "default_color"]
	return Output

func GetFontOptions(node):
	var Output = []
	if node is Button or node is CodeEdit or node is LineEdit:
		Output = ["font"]
	elif node is RichTextLabel:
		Output = ["normal_font"]
	else:
		Output = ["font", "normal_font"]
	return Output

func LoadFont(path):
	if path is String and path != "":
		var font : Font = FontFile.new()
		font.load_dynamic_font(ProjectSettings.globalize_path(path))
		if font:
			return font.duplicate(true)
		else:
			return Customization.DefaultFont.duplicate(true)
	elif path is Font:
		return path.duplicate(true)
	else:
		return Customization.DefaultFont.duplicate(true)

func CamConditions():
	if (!User.InFocus and !Input.is_action_pressed("MultiSelect")) and (!User.MouseInCanvas or User.CanvasHidden or User.History.size() <= 9 or !User.SidePanelVisible) and !(User.DrawingInCanvas or Canvas.InCanvas):
		return true
	else :
		return false

func AddItemToList(path, type):
	if User.MultiSelectedObjects.has(type):
		User.MultiSelectedObjects[type].append(path)
	else:
		User.MultiSelectedObjects.merge({type : [path]})

func RemoveItemFromList(path, type):
	if User.MultiSelectedObjects.has(type):
		User.MultiSelectedObjects[type].erase(path)
	if User.MultiSelectedObjects[type].size() <= 0:
		User.MultiSelectedObjects.erase(type)

func GetItemFromList(types):
	var list = []
	for i in types:
		if User.MultiSelectedObjects.has(i):
			list.append_array(User.MultiSelectedObjects[i])
	return list
