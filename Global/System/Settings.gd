extends Node

signal SettingsChanged

var AvailableQuickOptions := [
	"ShowCenter",
	"ResetCam",
	"Calendar",
	"Hide"
]

var OriginalData := {}

var Data = {
	"BackgroundCol": Color.ROYAL_BLUE,
	"UpdatePath": "user://TaskManager.exe",
	"ItemLimit": 10000,
	"LoadDur": 0.1,
	"OptionsEnabled": false,
	"ShowCenter": true,
	"QuickOptions": ["Hide", "Calendar", "ResetCam"],
	"DefaultFontSize": 20,
	"DefaultTitleSize": 25,
	"UrlAPIKey": "",
	"ProgressiveLoading": false,
	"TotalBoards": 0,
	"SelectCol": Color(0.0, 0.0, 0.0, 0.5),
	"CanSelectCol": true,
	"DragCol": Color(1.0, 1.0, 1.0, 0.5),
	"GridSnap": false,
	"GridSize": 16,
	"GridCol": Color(1.0, 1.0, 1.0, 0.5),
	"CamPosHome": Vector2(640, 352),
	"CamPosSettings": Vector2(840, 504),
	"CamPosCalendar": Vector2(640, 352),
	"CamPosCanvas": Vector2(640, 352),
	"CamZoomHome": Vector2(1, 1),
	"CamZoomSettings": Vector2(0.65, 0.65),
	"CamZoomCalendar": Vector2(0.65, 0.65),
	"WarnDeleteAllBoard": true,
	"Email": "",
	"Password": "",
	"SavedKeybinds" : {
		"Bold" : [],
		"Move" : [],
		"Resize" : [],
		"Cut" : [],
		"SelectAll" : [],
		"Paste" : [],
		"Duplicate" : [],
		"Copy" : [],
		"Undo" : [],
		"ResetCam" : [],
	},
	"ToolbarVisible" : true,
	"DebugMode" : false,
	"CurrentPage" : "Home",
	"PageTitle" : "Home",
	"FrequentlySearched" : [],
	"TotalItems" : 0,
	"NoteCommands" : [],
	"LastSettings" : 0,
	"NotifTimeout" : 5,
	"HistoryCollapsed" : true,
	"Themes" : {},
	"ConfigStyles" : {},
	"UserEstablished": false,
	"ShareAPI": "",
	"LoadSystemTheme" : true,
	"LoadCustomThemes": true,
	"BoardBack" : [],
	"BoardForward" : []
}
