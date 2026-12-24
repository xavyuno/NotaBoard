extends HBoxContainer

@onready var home: Button = $Home
@onready var previous: Button = $Previous

var PrevTitle := ""
var PrevID := ""

func _ready() -> void :
	User.connect("ChangeBoard", Callable(self, "ChangedBoard"))
	for i in get_children():
		i.visible = false

func _process(_delta: float) -> void:
	# keep logs of boards visited and go back/forward accordingly
	if Input.is_action_just_pressed("Next") and !Settings.Data["BoardForward"].is_empty():
		var board = Settings.Data["BoardForward"].pop_back()
		Settings.Data["BoardBack"].append(Settings.Data["CurrentPage"])
		System.SwitchBoard(board, "", false, false)
	if Input.is_action_just_pressed("Previous") and !Settings.Data["BoardBack"].is_empty():
		var board = Settings.Data["BoardBack"].pop_back()
		Settings.Data["BoardForward"].append(Settings.Data["CurrentPage"])
		System.SwitchBoard(board, "", false, false)
	if Input.is_action_just_pressed("PreviousBoard"):
		if PrevID != "":
			System.SwitchBoard(PrevID, PrevTitle)
		else:
			System.SwitchBoard("Home")

func ChangedBoard(Board: String, Title: String, ID = "", _CamPos = Vector2(640, 352), _CamZoom = 1):
	User.emit_signal("CreateNotif", "Switched to " + Title)
	User.emit_signal("AllFocusLost")
	User.MultiSelectedObjects = {}
	if get_node("../../../Boards/" + Board).is_in_group("NoCanvas") or Board in ["Settings", "Calendar"]:
		home.visible = true
		home.text = "Home"
		previous.visible = false
		return
	if Board != "Home":
		if !User.Boards.has(Board):
			var board = preload("res://App/Assets/Scenes/NewBoard/NewBoard.tscn").instantiate()
			board.name = Board
			get_tree().current_scene.get_node("Boards").add_child(board)
			User.Boards.merge({Board : {"Title" : Title, "ID" : ID}}, true)
		if User.Boards[Board]["ID"] != "Home":
			PrevTitle = User.Boards[User.Boards[Board]["ID"]]["Title"]
			PrevID = User.Boards[Board]["ID"]
			if PrevTitle.is_empty():
				PrevTitle = "Untitled Board: " + PrevID
			previous.text = PrevTitle + "/"
			home.text = "Home/.../"
			home.visible = true
			previous.visible = true
		else :
			home.text = "Home/"
			previous.text = "Home/"
			PrevTitle = "Home"
			PrevID = "Home"
			home.visible = true
			previous.visible = false
	if Settings.Data["CurrentPage"] == "Home":
		$NewBoard.visible = false
		previous.visible = false
		home.visible = false
	else:
		var tempTitle = Title
		if tempTitle.is_empty():
			tempTitle = "Untitled Board: " + Board
		$NewBoard.text = tempTitle
		$NewBoard.visible = true

func _on_home_pressed() -> void:
	System.SwitchBoard("Home")

func _on_previous_pressed() -> void:
	System.SwitchBoard(PrevID, PrevTitle)
