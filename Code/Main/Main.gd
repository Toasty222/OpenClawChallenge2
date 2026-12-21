extends Node
class_name Main

const GIFT_BOX = preload("uid://dpq3lw5vghyyy")
const GAME = preload("uid://b66n22ui7t121")

@onready var gift_space: Node2D = $GiftSpace
@onready var calendar: Calendar = $Calendar
@onready var dialogue: Dialogue = $Dialogue
@onready var game: Game = GAME.instantiate()


# OpenAI GPT via OpenClaw: Route only guesses to Game so other actions stay free.
func _ready() -> void:
	_spawn_gift_box()
	add_child(game)
	dialogue.guess_submitted.connect(_submit_guess)
	dialogue.guess_locked_in.connect(_lock_in_guess)
	dialogue.hint_requested.connect(_show_hint)
	# OpenAI GPT via OpenClaw: Finish processing the click before replacing Main.
	dialogue.restart_requested.connect(_restart_round, CONNECT_DEFERRED)
	game.christmas_reached.connect(_on_christmas_reached)
	_refresh_calendar()


# Toasty: Place the box in GiftSpace so its position is independent of the HUD.
func _spawn_gift_box() -> void:
	var gift_box = GIFT_BOX.instantiate()
	gift_box.position.x = 900
	gift_box.position.y = 200
	gift_space.add_child(gift_box)


func _submit_guess(guess: String) -> void:
	game.submit_guess(guess)
	_refresh_calendar()


# OpenAI GPT via OpenClaw: Read the new date from Game even when a lock-in skips several days.
func _lock_in_guess(guess: String) -> void:
	game.lock_in_guess(guess)
	_refresh_calendar()


# OpenAI GPT via OpenClaw: Pass only the approved clue to Dialogue, never the gift resource.
func _show_hint() -> void:
	var hint: String = game.take_hint()
	if not hint.is_empty():
		dialogue.display_message("Hint", hint)
	if not game.has_hint():
		dialogue.disable_hints()


func _refresh_calendar() -> void:
	calendar.display_day(game.get_day(), game.get_guesses_remaining())


func _on_christmas_reached() -> void:
	dialogue.end_round()
	dialogue.display_message("Game", "Merry Christmas! Guessing is closed.")


func _restart_round() -> void:
	var error: Error = get_tree().reload_current_scene()
	if error != OK:
		push_error("Could not restart the round: %s" % error_string(error))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
