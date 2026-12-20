extends VBoxContainer
class_name Calendar

@onready var date_label: Label = $Date
@onready var guesses_label: Label = $Guesses


# OpenAI GPT via OpenClaw: Accept both values so Game remains the source of the rules.
func display_day(day: int, guesses_remaining: int) -> void:
	var noun: String = "guess" if guesses_remaining == 1 else "guesses"
	date_label.text = "December %d" % day
	guesses_label.text = "%d %s remaining" % [guesses_remaining, noun]
