extends Resource
class_name GiftData

# OpenAI GPT via OpenClaw: Keep the answer separate so Molty can receive only approved hints.
@export var gift_name: String = ""
@export var aliases: Array[String] = []
@export var approved_hints: Array[String] = []
