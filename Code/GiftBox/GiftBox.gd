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
var motion: Tween

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	if get_tree().current_scene == self:
		position = get_viewport_rect().get_center()


# OpenAI GPT via OpenClaw: Keep click handling on the stationary hitbox while only the artwork moves.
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

	if motion and motion.is_running():
		return

	motion = create_tween().set_trans(Tween.TRANS_SINE)
	for angle in [-7.0, 6.0, -3.0, 0.0]:
		motion.tween_property(sprite, "rotation_degrees", angle, 0.075)
	emit_shaken()


# OpenAI GPT via OpenClaw: Stop the shake or Christmas bob before changing the pose.
func _reset_motion() -> void:
	if motion:
		motion.kill()
	sprite.rotation = 0.0
	sprite.position = Vector2.ZERO


func prepare_to_open() -> void:
	state = State.READY_TO_OPEN
	_reset_motion()
	motion = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	motion.tween_property(sprite, "position:y", -7.0, 0.7)
	motion.tween_property(sprite, "position:y", 0.0, 0.7)


# OpenAI GPT via OpenClaw: Split Present.svg at the lid seam so the opened gift uses the same artwork.
func show_opened() -> void:
	if state == State.OPENED:
		return
	state = State.OPENED
	input_pickable = false
	_reset_motion()

	var lid := Sprite2D.new()
	lid.name = "Lid"
	lid.texture = sprite.texture
	lid.scale = sprite.scale
	lid.region_enabled = true
	lid.region_rect = Rect2(0, 0, 320, 148)
	lid.position.y = -76.0 * sprite.scale.y
	add_child(lid)
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 148, 320, 152)
	sprite.offset.y = 74.0

	motion = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	motion.tween_property(lid, "position", Vector2(-56, -64), 0.35)
	motion.tween_property(lid, "rotation_degrees", -24.0, 0.35)
