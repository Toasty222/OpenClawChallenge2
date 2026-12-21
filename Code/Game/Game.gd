extends Node
class_name Game

# OpenAI GPT via OpenClaw: Derive guesses from the day so the two counts cannot drift apart.
# Toasty: Split out increment_day() and reach_christmas() to keep each function focused on one task.
signal christmas_reached

func reach_christmas():
	christmas_reached.emit()


const CHRISTMAS_DAY: int = 25
const GIFTS: Array[GiftData] = [
	preload("res://GiftData/Gifts/Bicycle.tres"),
	preload("res://GiftData/Gifts/Telescope.tres"),
	preload("res://GiftData/Gifts/Sled.tres"),
]

var day: int = 20

# OpenAI GPT via OpenClaw: Keep progress on this round so shared gift clues stay intact on restart.
var gift: GiftData = GIFTS.pick_random()
var hint_index: int = 0


func get_day() -> int:
	return day


func get_guesses_remaining() -> int:
	return CHRISTMAS_DAY - day


func has_hint() -> bool:
	var before_christmas: bool = day < CHRISTMAS_DAY
	var hints_remaining: bool = hint_index < gift.approved_hints.size()

	return before_christmas and hints_remaining


func take_hint() -> String:
	if not has_hint():
		return ""

	var hint: String = gift.approved_hints[hint_index]
	hint_index += 1
	return hint


func submit_guess(guess: String) -> void:
	if day >= CHRISTMAS_DAY or guess.strip_edges().is_empty():
		return

	increment_day()


func increment_day():
	day += 1
	if day == CHRISTMAS_DAY:
		reach_christmas()
