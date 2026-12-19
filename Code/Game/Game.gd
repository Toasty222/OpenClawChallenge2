extends Node
class_name Game

# OpenAI GPT via OpenClaw: Derive guesses from the day so the two counts cannot drift apart.
# Toasty: Split out increment_day() and reach_christmas() to keep each function focused on one task.
signal christmas_reached

func reach_christmas():
	christmas_reached.emit()


const CHRISTMAS_DAY: int = 25

var day: int = 20


func get_day() -> int:
	return day


func get_guesses_remaining() -> int:
	return CHRISTMAS_DAY - day


func submit_guess(guess: String) -> void:
	if day >= CHRISTMAS_DAY or guess.strip_edges().is_empty():
		return

	increment_day()


func increment_day():
	day += 1
	if day == CHRISTMAS_DAY:
		reach_christmas()
