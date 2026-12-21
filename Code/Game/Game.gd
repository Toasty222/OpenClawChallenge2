extends Node
class_name Game

# OpenAI GPT via OpenClaw: Derive guesses from the day so the two counts cannot drift apart.
# Toasty: Split out increment_day() and reach_christmas() to keep each function focused on one task.
signal christmas_reached

func reach_christmas():
	christmas_reached.emit()


signal gift_revealed(gift_name: String, guess: String, correct: bool)

# OpenAI GPT via OpenClaw: Score only on opening and guard against a second reveal during the signal.
func reveal_gift() -> void:
	if day != CHRISTMAS_DAY or revealed:
		return

	revealed = true
	gift_revealed.emit(gift.gift_name, final_guess, _is_final_guess_correct())


const CHRISTMAS_DAY: int = 25
const GIFTS: Array[GiftData] = [
	preload("res://GiftData/Gifts/Bicycle.tres"),
	preload("res://GiftData/Gifts/Telescope.tres"),
	preload("res://GiftData/Gifts/Sled.tres"),
]

var day: int = 20
var final_guess: String = ""
var revealed: bool = false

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
	var last_guess: bool = get_guesses_remaining() == 1
	_accept_guess(guess, last_guess)


func lock_in_guess(guess: String) -> void:
	_accept_guess(guess, true)


func _accept_guess(guess: String, is_final: bool) -> void:
	if day >= CHRISTMAS_DAY:
		return

	var answer: String = guess.strip_edges()
	if answer.is_empty():
		return

	if not is_final:
		increment_day()
		return

	# OpenAI GPT via OpenClaw: Both paths must settle the answer before Christmas listeners run.
	final_guess = answer
	day = CHRISTMAS_DAY
	reach_christmas()


func increment_day():
	day += 1


func _is_final_guess_correct() -> bool:
	if _matches_answer(gift.gift_name):
		return true

	for alias: String in gift.aliases:
		if _matches_answer(alias):
			return true
	return false


func _matches_answer(candidate: String) -> bool:
	var answer: String = candidate.strip_edges()
	if answer.is_empty():
		return false

	return final_guess.nocasecmp_to(answer) == 0
