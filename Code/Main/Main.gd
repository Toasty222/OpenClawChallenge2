extends Node
class_name Main

const GIFT_BOX = preload("uid://dpq3lw5vghyyy")

@onready var gift_space: Node2D = $GiftSpace

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var gift_box = GIFT_BOX.instantiate()
	gift_box.position.x = 300
	gift_box.position.y = 300
	gift_space.add_child(gift_box)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
