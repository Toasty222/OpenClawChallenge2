extends Area2D
class_name GiftBox

# Toasty: Split the hitbox and sprite so picking is independent of the artwork.

signal shaken

func emit_shaken() -> void:
	shaken.emit()


signal open_requested

func emit_open_requested() -> void:
	open_requested.emit()


enum State { WRAPPED, READY_TO_OPEN, OPENED }

var state: State = State.WRAPPED

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	if get_tree().current_scene == self:
		position = get_viewport_rect().get_center()


# OpenAI GPT via OpenClaw: Toggle color on press so each click is visible once.
func _input_event(viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if not event is InputEventMouseButton:
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if not event.pressed:
		return

	viewport.set_input_as_handled()
	if state == State.READY_TO_OPEN:
		emit_open_requested()
		return

	shake()


func shake() -> void:
	if state != State.WRAPPED:
		return

	if sprite.modulate == Color.WHITE:
		sprite.modulate = Color.SKY_BLUE
	else:
		sprite.modulate = Color.WHITE
	emit_shaken()


func prepare_to_open() -> void:
	state = State.READY_TO_OPEN


# OpenAI GPT via OpenClaw: Make the opened box distinct and stop picking up further clicks.
func show_opened() -> void:
	state = State.OPENED
	input_pickable = false
	sprite.modulate = Color.GOLD
