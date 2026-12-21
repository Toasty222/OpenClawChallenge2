extends PanelContainer
class_name Dialogue

signal guess_submitted(guess: String)

func emit_guess_submitted(guess: String) -> void:
	guess_submitted.emit(guess)


signal message_submitted(message: String)

func emit_message_submitted(message: String) -> void:
	message_submitted.emit(message)


signal hint_requested

func emit_hint_requested() -> void:
	hint_requested.emit()


@onready var conversation: RichTextLabel = $VBox/Conversation
@onready var player_input: LineEdit = $VBox/PlayerInput
@onready var guess_button: Button = $VBox/Actions/Guess
@onready var chat_button: Button = $VBox/Actions/Chat
@onready var hint_button: Button = $VBox/Actions/Hint


func _ready() -> void:
	player_input.text_submitted.connect(_chat.unbind(1))
	guess_button.pressed.connect(_guess)
	chat_button.pressed.connect(_chat)
	hint_button.pressed.connect(_hint)
	player_input.grab_focus()


# OpenAI GPT via OpenClaw: Add plain text so messages cannot style the history.
func display_message(speaker: String, message: String) -> void:
	conversation.add_text("%s: %s\n" % [speaker, message])


func disable_guessing() -> void:
	guess_button.disabled = true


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


func _chat() -> void:
	var message: String = _take_input()
	if message.is_empty():
		return

	display_message("You (chat)", message)
	emit_message_submitted(message)


func _hint() -> void:
	player_input.grab_focus()
	display_message("You", "Requested a hint")
	emit_hint_requested()
