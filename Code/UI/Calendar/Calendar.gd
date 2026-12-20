extends PanelContainer
class_name Calendar

# Toasty: Group the labels in VBox so the panel can frame both lines.
# OpenAI GPT via OpenClaw: Follow VBox so both labels resolve at startup.
@onready var date_label: Label = $VBox/Date
@onready var guesses_label: Label = $VBox/Guesses


# OpenAI GPT via OpenClaw: Accept both values so Game remains the source of the rules.
func display_day(day: int, guesses_remaining: int) -> void:
	var noun: String = "guess" if guesses_remaining == 1 else "guesses"
	date_label.text = "December %d" % day
	guesses_label.text = "%d %s remaining" % [guesses_remaining, noun]
