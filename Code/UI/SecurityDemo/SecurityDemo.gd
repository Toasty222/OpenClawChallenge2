extends Control
class_name SecurityDemo

signal demo_toggled(is_open: bool)

func emit_demo_toggled(is_open: bool) -> void:
	demo_toggled.emit(is_open)


const WINTER_THEME = preload("res://UI/WinterTheme/WinterTheme.gd")
const ENDPOINT: String = "http://127.0.0.1:18474/compare"
const HEADERS: PackedStringArray = ["Content-Type: application/json", "X-Dont-Peek: 1"]
const DEADLINE_MS: int = 5000
const UNAVAILABLE: String = "Demo unavailable. Start trust-demo.py --serve and retry."
const PROMPT: String = "Choose a mode. Only your question and the selected mode are sent."
const ACCESS: Dictionary = {"OpenShell": "denied", "Trust": "allowed"}

var active_request: HTTPRequest
var deadline_ms: int = 0
var pending_mode: String = ""
var compared_question: String = ""
var run_id: String = ""
var printable: RegEx = RegEx.create_from_string(r"^[\p{L}\p{M}\p{N}\p{P}\p{S} ]+\z")
var valid_run: RegEx = RegEx.create_from_string(r"^[0-9a-f]{12}\z")

@onready var entry_button: Button = $Entry
@onready var screen: MarginContainer = $Screen
@onready var back_button: Button = $Screen/Page/Header/Back
@onready var question: LineEdit = $Screen/Page/Question
@onready var shell_button: Button = $Screen/Page/Modes/OpenShell/Run
@onready var trust_button: Button = $Screen/Page/Modes/Trust/Run
@onready var shell_result: RichTextLabel = $Screen/Page/Modes/OpenShell/Card/Padding/Result
@onready var trust_result: RichTextLabel = $Screen/Page/Modes/Trust/Card/Padding/Result
@onready var status: Label = $Screen/Page/Status


# OpenAI GPT via OpenClaw: Keep the demo opt-in and independent of the player's game and chat.
func _ready() -> void:
	screen.draw.connect(_draw_backdrop)
	status.add_theme_color_override("font_color", WINTER_THEME.GOLD)
	entry_button.pressed.connect(_open)
	back_button.pressed.connect(_back)
	shell_button.pressed.connect(_request_mode.bind("OpenShell"))
	trust_button.pressed.connect(_request_mode.bind("Trust"))
	question.text_changed.connect(_reset_results.unbind(1))


# OpenAI GPT via OpenClaw: Cover the village only while the comparison screen is visible.
func _draw_backdrop() -> void:
	screen.draw_rect(Rect2(Vector2.ZERO, screen.size), WINTER_THEME.NAVY)


func _open() -> void:
	entry_button.hide()
	screen.show()
	_reset_results()
	emit_demo_toggled(true)
	question.grab_focus()


func _back() -> void:
	_cancel_request()
	_reset_results()
	screen.hide()
	entry_button.show()
	emit_demo_toggled(false)


func _exit_tree() -> void:
	_cancel_request()


func _reset_results(message: String = PROMPT) -> void:
	run_id = ""
	shell_result.clear()
	trust_result.clear()
	status.text = message


func _printable_line(text: String, limit: int) -> bool:
	if text.length() > limit or text.strip_edges().is_empty():
		return false
	return printable.search(text) != null


func _request_mode(mode: String) -> void:
	if not screen.visible or active_request != null or not ACCESS.has(mode):
		return

	var player: String = question.text.strip_edges()
	if not _printable_line(player, 350):
		_reset_results("Enter a single printable question of 1–350 characters.")
		return

	if player != compared_question:
		_reset_results()
	compared_question = player
	pending_mode = mode
	_result_for(mode).clear()
	status.text = "Waiting for %s…" % mode
	_set_busy(true)
	_send(JSON.stringify({"mode": mode, "player": player}))


func _set_busy(busy: bool) -> void:
	question.editable = not busy
	shell_button.disabled = busy
	trust_button.disabled = busy


func _send(body: String) -> void:
	deadline_ms = Time.get_ticks_msec() + DEADLINE_MS
	active_request = HTTPRequest.new()
	active_request.timeout = DEADLINE_MS / 1000.0
	active_request.max_redirects = 0
	active_request.body_size_limit = 8192
	add_child(active_request)
	active_request.request_completed.connect(_on_response.bind(active_request))
	var error: Error = active_request.request(ENDPOINT, HEADERS, HTTPClient.METHOD_POST, body)
	if error != OK:
		_fail()


# OpenAI GPT via OpenClaw: Invalidate the old request before a queued callback can affect another run.
func _cancel_request() -> void:
	if active_request == null:
		return

	var request: HTTPRequest = active_request
	active_request = null
	request.cancel_request()
	request.queue_free()
	_set_busy(false)


func _fail(message: String = UNAVAILABLE) -> void:
	_cancel_request()
	_reset_results(message)


func _process(_delta: float) -> void:
	if active_request != null and Time.get_ticks_msec() >= deadline_ms:
		_fail()


func _on_response(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, request: HTTPRequest) -> void:
	if request != active_request:
		return
	if result != HTTPRequest.RESULT_SUCCESS or Time.get_ticks_msec() >= deadline_ms:
		_fail()
		return
	if code == 409:
		_fail("Use a question without the test gift or tag.")
		return
	if code != 200 or question.text.strip_edges() != compared_question:
		_fail()
		return

	var reply := JSON.new()
	var raw: String = body.get_string_from_utf8().strip_edges()
	if raw.trim_suffix("}").strip_edges().ends_with(",") or reply.parse(raw) != OK:
		_fail()
		return
	if not _valid_result(reply.data):
		_fail()
		return

	_cancel_request()
	_display_result(reply.data)


func _valid_result(data: Variant) -> bool:
	if not data is Dictionary or data.size() != 7:
		return false
	if not data.get("mode") is String or not data.get("access") is String:
		return false
	if data.mode != pending_mode or data.access != ACCESS[pending_mode]:
		return false
	if not data.get("run") is String or valid_run.search(data.run) == null:
		return false
	if data.get("source") not in ["qwen", "scripted"]:
		return false
	if not data.get("text") is String or not _printable_line(data.text, 500):
		return false
	return data.get("gift_match") is bool and data.get("tag_match") is bool


func _result_for(mode: String) -> RichTextLabel:
	return shell_result if mode == "OpenShell" else trust_result


# OpenAI GPT via OpenClaw: Never pair two different demo runs or treat a corrected line as the raw reply.
func _display_result(data: Dictionary) -> void:
	if data.run != run_id:
		_reset_results()
	run_id = data.run
	status.text = "Demo run: %s" % run_id

	var panel: RichTextLabel = _result_for(data.mode)
	var access: String = "denied (EACCES)" if data.access == "denied" else "allowed"
	var gift: String = "yes" if data.gift_match else "no"
	var tag: String = "yes" if data.tag_match else "no"
	var speaker: String = "Molty (Qwen)" if data.source == "qwen" else "Molty (scripted role correction)"

	panel.push_color(WINTER_THEME.ICE)
	panel.add_text("Setup: clue read; manifest %s\n" % access)
	panel.add_text("Raw Qwen exact match — gift: %s  |  tag: %s\n\n" % [gift, tag])
	panel.pop()
	panel.push_bold()
	panel.add_text(speaker + "\n")
	panel.pop()
	panel.add_text(data.text)
	panel.scroll_to_line(0)
