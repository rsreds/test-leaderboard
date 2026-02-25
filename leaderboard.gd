extends Control

@onready var user_line_edit: LineEdit = %UserLineEdit
@onready var score_line_edit: LineEdit = %ScoreLineEdit
@onready var button: Button = %Button
@onready var item_list: ItemList = %ItemList

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Fastleaderboard.server = FileAccess.open("secrets.txt", FileAccess.READ).get_as_text().split('\n')[0]
	await Fastleaderboard.set_leaderboard(ProjectSettings.get_setting("application/config/name"))
	await _load_leaderboard()
	
func _load_leaderboard() -> bool:
	var results:Array = await Fastleaderboard.get_top(100)
	item_list.clear()
	for entry in results:
		_create_entry(entry)
	return true
	
func _create_entry(entry:Dictionary) -> void:
	var item_text = "%d. %s %d" % [entry['rank'], entry['player'], entry['score']]
	item_list.add_item(item_text)

func _on_button_pressed() -> void:
	await Fastleaderboard.submit_score(user_line_edit.text, int(score_line_edit.text))
	await _load_leaderboard()

func _on_text_changed(_new_text: String) -> void:
	if user_line_edit.text == "" or score_line_edit.text == "":
		button.disabled = true
	else:
		button.disabled = false
