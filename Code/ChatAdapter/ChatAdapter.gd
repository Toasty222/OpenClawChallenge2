extends Node
class_name ChatAdapter

const ENDPOINT: String = "http://127.0.0.1:18473/chat"
const HEADERS: PackedStringArray = ["Content-Type: application/json", "X-Dont-Peek: 1"]
const DEADLINE_MS: int = 5000
const OFFLINE_TEXT: String = "My lips are sealed! Give the present a shake or take a guess."

signal reply_received(source: String, text: String)

# OpenAI GPT via OpenClaw: Retire the request before signaling so a queued failure cannot reply twice.
func _finish(source: String = "fallback", text: String = OFFLINE_TEXT) -> void:
	cancel()
	reply_received.emit(source, text)


var active_request: HTTPRequest
var deadline_ms: int = 0


# OpenAI GPT via OpenClaw: Only the current message and a clue the player has seen may leave the game.
func send_message(player: String, clue: String) -> void:
	if active_request != null:
		return

	deadline_ms = Time.get_ticks_msec() + DEADLINE_MS
	var message: String = player.strip_edges().left(350).strip_edges()
	if message.is_empty():
		_finish()
		return

	var body: String = JSON.stringify({"player": message, "clue": clue.left(220)})
	active_request = HTTPRequest.new()
	active_request.max_redirects = 0
	active_request.body_size_limit = 4096
	active_request.timeout = DEADLINE_MS / 1000.0
	add_child(active_request)
	active_request.request_completed.connect(_on_request_completed.bind(active_request))
	var error: Error = active_request.request(ENDPOINT, HEADERS, HTTPClient.METHOD_POST, body)
	if error != OK:
		_finish()


func cancel() -> void:
	if active_request == null:
		return

	var request: HTTPRequest = active_request
	active_request = null
	request.cancel_request()
	request.queue_free()


func _exit_tree() -> void:
	cancel()


# OpenAI GPT via OpenClaw: Bound the whole turn by elapsed time, including deferred callbacks.
func _process(_delta: float) -> void:
	if active_request != null and Time.get_ticks_msec() >= deadline_ms:
		_finish()


func _on_request_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, request: HTTPRequest) -> void:
	if request != active_request:
		return

	var success: bool = result == HTTPRequest.RESULT_SUCCESS and code == 200
	if not success or Time.get_ticks_msec() >= deadline_ms:
		_finish()
		return

	var reply := JSON.new()
	if reply.parse(body.get_string_from_utf8()) != OK or not _valid_reply(reply.data):
		_finish()
		return

	_finish(reply.data.source, reply.data.text.strip_edges())


func _valid_reply(data: Variant) -> bool:
	if not data is Dictionary or data.size() != 2:
		return false
	if not data.get("source") is String or not data.get("text") is String:
		return false
	if data.source not in ["luna", "qwen", "local", "fallback"]:
		return false

	var text: String = data.text
	if text.length() > 200 or text.strip_edges().is_empty():
		return false
	for character: String in text:
		var code: int = character.unicode_at(0)
		if code < 32 or code in [127, 133, 8232, 8233]:
			return false
	return true
