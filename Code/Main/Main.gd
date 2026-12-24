extends Node
class_name Main

# Toasty: Define the round phases so Main can coordinate player actions.
enum State {
	GUESSING = 0,
	ANSWERING = 1,
	CHRISTMAS = 2
}

const GIFT_BOX = preload("uid://dpq3lw5vghyyy")
const GAME = preload("uid://b66n22ui7t121")
const CHAT_ADAPTER = preload("res://ChatAdapter/ChatAdapter.gd")
const SECURITY_DEMO = preload("res://UI/SecurityDemo/SecurityDemo.tscn")
const WINTER_THEME = preload("res://UI/WinterTheme/WinterTheme.gd")
const WINTER = preload("res://Main/Winter.svg")

# OpenAI GPT via OpenClaw: Distinguish scripted replies from model responses in the chat history.
const CHAT_LABELS: Dictionary = {
	"luna": "Molty (Luna)",
	"qwen": "Molty (Qwen)",
	"local": "Molty (scripted)",
	"fallback": "Molty (offline)",
}

var current_state: State = State.GUESSING
var last_clue: String = ""

@onready var gift_space: Node2D = $GiftSpace
@onready var calendar: Calendar = $Calendar
@onready var dialogue: Dialogue = $Dialogue
@onready var game: Game = GAME.instantiate()
@onready var chat_adapter: CHAT_ADAPTER = CHAT_ADAPTER.new()
@onready var gift_box: GiftBox = GIFT_BOX.instantiate()
@onready var security_demo: Control = SECURITY_DEMO.instantiate()


# OpenAI GPT via OpenClaw: Route only guesses to Game so other actions stay free.
func _ready() -> void:
	_set_winter_scene()
	_spawn_gift_box()
	add_child(game)
	add_child(chat_adapter)
	add_child(security_demo)
	security_demo.demo_toggled.connect(_on_demo_toggled)
	chat_adapter.reply_received.connect(_on_chat_reply)
	dialogue.message_submitted.connect(_send_chat)
	dialogue.guess_submitted.connect(_submit_guess)
	dialogue.guess_locked_in.connect(_lock_in_guess)
	dialogue.hint_requested.connect(_show_hint)
	# OpenAI GPT via OpenClaw: Finish processing the click before replacing Main.
	dialogue.restart_requested.connect(_restart_round, CONNECT_DEFERRED)
	game.christmas_reached.connect(_on_christmas_reached)
	gift_box.open_requested.connect(_open_gift)
	game.gift_revealed.connect(_on_gift_revealed)
	_refresh_actions()
	_refresh_calendar()


# OpenAI GPT via OpenClaw: Hide the game rather than reloading it so Back preserves the round and draft.
func _on_demo_toggled(is_open: bool) -> void:
	gift_space.visible = not is_open
	calendar.visible = not is_open
	dialogue.visible = not is_open
	if not is_open:
		dialogue.player_input.grab_focus()


# OpenAI GPT via OpenClaw: Share the winter palette without overriding the layout saved in each UI scene.
func _set_winter_scene() -> void:
	var winter_theme: Theme = WINTER_THEME.new()
	calendar.theme = winter_theme
	dialogue.theme = winter_theme
	security_demo.theme = winter_theme

	var backdrop := TextureRect.new()
	backdrop.name = "Winter"
	backdrop.texture = WINTER
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.z_index = -1
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_add_title(winter_theme)


func _add_title(winter_theme: Theme) -> void:
	var title := Label.new()
	title.name = "Title"
	title.theme = winter_theme
	title.theme_type_variation = "GameTitle"
	title.text = "Don’t Peek!"
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.position = Vector2(326, 23)
	title.size = Vector2(500, 86)
	add_child(title)


# Toasty: Place the box in GiftSpace so its position is independent of the HUD.
# OpenAI GPT via OpenClaw: Center the present over the painted snow shadow.
func _spawn_gift_box() -> void:
	gift_box.position = Vector2(576, 210)
	gift_space.add_child(gift_box)


# OpenAI GPT via OpenClaw: Set availability before Dialogue can consume a draft or log an action.
func _refresh_actions() -> void:
	var can_guess: bool = current_state == State.GUESSING
	var can_chat: bool = current_state != State.ANSWERING
	var can_hint: bool = can_guess and game.has_hint()

	dialogue.set_actions_enabled(can_guess, can_chat, can_hint)


func _submit_guess(guess: String) -> void:
	if current_state != State.GUESSING:
		return

	game.submit_guess(guess)
	_refresh_calendar()


# OpenAI GPT via OpenClaw: Read the new date from Game even when a lock-in skips several days.
func _lock_in_guess(guess: String) -> void:
	if current_state != State.GUESSING:
		return

	game.lock_in_guess(guess)
	_refresh_calendar()


# OpenAI GPT via OpenClaw: Pass only the approved clue to Dialogue, never the gift resource.
func _show_hint() -> void:
	if not game.has_hint():
		return
	if not _start_answering():
		return

	var hint: String = game.take_hint()
	if not hint.is_empty():
		dialogue.display_message("Hint", hint)
		last_clue = hint
	_finish_answering()


# OpenAI GPT via OpenClaw: Christmas chat stays in Dialogue; only guessing turns contact the bridge.
func _send_chat(message: String) -> void:
	if not _start_answering():
		return

	dialogue.set_chat_pending(true)
	chat_adapter.send_message(message, last_clue)


func _on_chat_reply(source: String, text: String) -> void:
	if current_state != State.ANSWERING:
		return

	dialogue.set_chat_pending(false)
	dialogue.display_message(CHAT_LABELS[source], text)
	_finish_answering()


func _start_answering() -> bool:
	if current_state != State.GUESSING:
		return false

	current_state = State.ANSWERING
	_refresh_actions()
	return true


# OpenAI GPT via OpenClaw: A late reply must not reopen guessing after Christmas.
func _finish_answering() -> void:
	if current_state != State.ANSWERING:
		return

	current_state = State.GUESSING
	_refresh_actions()


func _refresh_calendar() -> void:
	calendar.display_day(game.get_day(), game.get_guesses_remaining())


func _on_christmas_reached() -> void:
	if current_state == State.CHRISTMAS or game.get_guesses_remaining() != 0:
		return

	current_state = State.CHRISTMAS
	chat_adapter.cancel()
	dialogue.set_chat_pending(false)
	_refresh_actions()
	gift_box.prepare_to_open()
	dialogue.display_message("Game", "Merry Christmas! Click your present to open it.")


func _open_gift() -> void:
	if current_state != State.CHRISTMAS:
		return

	game.reveal_gift()


# OpenAI GPT via OpenClaw: Show the original guess beside the canonical gift before offering Restart.
func _on_gift_revealed(gift_name: String, guess: String, correct: bool) -> void:
	if current_state != State.CHRISTMAS or not game.revealed:
		return

	gift_box.show_opened()
	dialogue.display_message("Gift", gift_name)
	dialogue.display_message("Final guess", guess)
	dialogue.display_message("Game", "You win!" if correct else "You missed!")
	dialogue.show_restart()


func _restart_round() -> void:
	if current_state != State.CHRISTMAS or not game.revealed:
		return

	var error: Error = get_tree().reload_current_scene()
	if error != OK:
		push_error("Could not restart the round: %s" % error_string(error))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
