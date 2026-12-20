extends Area2D
class_name GiftBox

# Toasty: Split the hitbox and sprite so picking is independent of the artwork.

signal shaken

func emit_shaken() -> void:
	shaken.emit()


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
	shake()


func shake() -> void:
	if sprite.modulate == Color.WHITE:
		sprite.modulate = Color.SKY_BLUE
	else:
		sprite.modulate = Color.WHITE
	emit_shaken()
