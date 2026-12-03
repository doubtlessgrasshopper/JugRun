class_name StoreServices
extends RefCounted
## The one interface between the game and any store (ADR-0003).
##
## Game code talks only to this interface, through the `Store` autoload. Each store
## (Steam, Epic, GOG, ...) gets its own plug-in under res://src/platform/stores/.
## The game must run fully when no store is present, so every method has a safe
## do-nothing default.


## Picks the services for this build. Until store plug-ins exist, always no store.
static func create_for_current_build() -> StoreServices:
	return NoStoreServices.new()


## Short identifier of the store this build talks to, e.g. "none", "steam".
func get_store_id() -> String:
	return "none"


## Mirrors a completed Challenge to the store's achievement system, if any.
func unlock_achievement(_achievement_id: StringName) -> void:
	pass


func is_achievement_unlocked(_achievement_id: StringName) -> bool:
	return false


func supports_cloud_saves() -> bool:
	return false
