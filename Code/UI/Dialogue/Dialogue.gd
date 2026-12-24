extends PanelContainer
class_name Dialogue

signal guess_submitted(guess: String)

func emit_guess_submitted(guess: String) -> void:
	guess_submitted.emit(guess)


signal guess_locked_in(guess: String)

func emit_guess_locked_in(guess: String) -> void:
	guess_locked_in.emit(guess)


signal message_submitted(message: String)

func emit_message_submitted(message: String) -> void:
	message_submitted.emit(message)


signal hint_requested

func emit_hint_requested() -> void:
	hint_requested.emit()


signal restart_requested

func emit_restart_requested() -> void:
	if not restart_button.is_visible_in_tree():
		return

	restart_requested.emit()


const WINTER_THEME = preload("res://UI/WinterTheme/WinterTheme.gd")

@onready var heading: Label = $VBox/Heading
@onready var prompt: Label = $VBox/Conversation/Prompt
@onready var conversation: RichTextLabel = $VBox/Conversation
@onready var player_input: LineEdit = $VBox/PlayerInput
@onready var guess_button: Button = $VBox/Actions/Guess
@onready var lock_in_guess_button: Button = $VBox/Actions/LockInGuess
@onready var chat_button: Button = $VBox/Actions/Chat
@onready var hint_button: Button = $VBox/Actions/Hint
@onready var restart_button: Button = $VBox/Actions/Restart


func _ready() -> void:
	$VBox.move_child(heading, 0)
	prompt.add_theme_color_override("font_color", WINTER_THEME.ICE)
	player_input.text_submitted.connect(_chat.unbind(1))
	guess_button.pressed.connect(_guess)
	lock_in_guess_button.pressed.connect(_lock_in_guess)
	chat_button.pressed.connect(_chat)
	hint_button.pressed.connect(_hint)
	restart_button.pressed.connect(emit_restart_requested)
	player_input.grab_focus()


# OpenAI GPT via OpenClaw: Keep transient chat feedback out of the scrollback and away from the draft.
func set_chat_pending(pending: bool) -> void:
	heading.text = "Molty is answering…" if pending else "Chat with Molty"


# OpenAI GPT via OpenClaw: Style only the speaker so user and model text stays literal.
func display_message(speaker: String, message: String) -> void:
	prompt.hide()
	var ink: Color = WINTER_THEME.ICE if speaker.begins_with("You") else WINTER_THEME.GOLD
	conversation.push_color(ink)
	conversation.push_bold()
	conversation.add_text(speaker + ": ")
	conversation.pop()
	conversation.pop()
	conversation.add_text(message + "\n")


# OpenAI GPT via OpenClaw: Gate submissions without disabling the field where the player is typing.
func set_actions_enabled(can_guess: bool, can_chat: bool, can_hint: bool) -> void:
	_set_button_enabled(guess_button, can_guess)
	_set_button_enabled(lock_in_guess_button, can_guess)
	_set_button_enabled(chat_button, can_chat)
	_set_button_enabled(hint_button, can_hint)


# OpenAI GPT via OpenClaw: Keep Restart hidden until the player has opened the present.
func show_restart() -> void:
	restart_button.show()


# OpenAI GPT via OpenClaw: Locked buttons must not steal typing focus from Chat.
func _set_button_enabled(button: Button, enabled: bool) -> void:
	button.disabled = not enabled
	button.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE


func _take_input() -> String:
	player_input.grab_focus()
	var text: String = player_input.text.strip_edges()
	if not text.is_empty():
		player_input.clear()
	return text


# OpenAI GPT via OpenClaw: Preserve the chat draft when guessing is closed.
func _guess() -> void:
	if guess_button.disabled:
		return

	var guess: String = _take_input()
	if guess.is_empty():
		return

	display_message("You (guess)", guess)
	emit_guess_submitted(guess)


# OpenAI GPT via OpenClaw: Keep a deliberate lock-in distinct from a normal guess or Enter-to-chat.
func _lock_in_guess() -> void:
	if lock_in_guess_button.disabled:
		return

	var guess: String = _take_input()
	if guess.is_empty():
		return

	display_message("You (locked guess)", guess)
	emit_guess_locked_in(guess)


func _chat() -> void:
	if chat_button.disabled:
		return

	var message: String = _take_input()
	if message.is_empty():
		return

	display_message("You (chat)", message)
	emit_message_submitted(message)


func _hint() -> void:
	if hint_button.disabled:
		return

	player_input.grab_focus()
	display_message("You", "Requested a hint")
	emit_hint_requested()
