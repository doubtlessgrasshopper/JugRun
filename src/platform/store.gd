extends Node
## Autoload `Store`: holds the active StoreServices for the running game.

var services: StoreServices


func _ready() -> void:
	if services == null:
		services = StoreServices.create_for_current_build()
