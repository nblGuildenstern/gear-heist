extends CanvasLayer

@onready var speaker_label = $Panel/Speaker
@onready var text_label = $Panel/Text

var dialogue_lines = {}
var index = 0

func start_dialogue(lines: Dictionary):
	dialogue_lines = lines
	index = 0
	show_line()

func show_line():
	if index >= dialogue_lines.size():
		queue_free()  # remove textbox when done
		return
	speaker_label.text = dialogue_lines["speaker"]
	text_label.text = dialogue_lines["text"]
	index += 1

func _input(event):
	if event.is_action_pressed("ui_accept"):
		show_line()
