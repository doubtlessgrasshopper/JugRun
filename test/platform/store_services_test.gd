# Behaviour of the store-services layer (ADR-0003): the game runs with no store SDK,
# and the default services do nothing.
extends GdUnitTestSuite


func test_no_store_services_identify_as_no_store() -> void:
	var services := NoStoreServices.new()
	assert_str(services.get_store_id()).is_equal("none")


func test_no_store_services_do_not_support_cloud_saves() -> void:
	var services := NoStoreServices.new()
	assert_bool(services.supports_cloud_saves()).is_false()


func test_unlocking_an_achievement_without_a_store_is_harmless() -> void:
	var services := NoStoreServices.new()
	services.unlock_achievement(&"destroy_100_tanks")
	assert_bool(services.is_achievement_unlocked(&"destroy_100_tanks")).is_false()


func test_default_services_for_this_build_are_no_store() -> void:
	var services := StoreServices.create_for_current_build()
	assert_object(services).is_instanceof(NoStoreServices)
	assert_str(services.get_store_id()).is_equal("none")


func test_store_autoload_exposes_active_services() -> void:
	var store: Node = auto_free(load("res://src/platform/store.gd").new())
	store._ready()
	assert_object(store.services).is_instanceof(StoreServices)
	assert_str(store.services.get_store_id()).is_equal("none")
