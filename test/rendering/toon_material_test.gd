# Every toon material carries the outline pass, so the final look (and its cost) is always on.
extends GdUnitTestSuite


func test_toon_material_uses_toon_shader_with_given_colour() -> void:
	var material := ToonMaterial.create(Color(0.3, 0.4, 0.2))
	assert_str(material.shader.resource_path).is_equal(ToonMaterial.TOON_SHADER_PATH)
	assert_that(material.get_shader_parameter("albedo")).is_equal(Color(0.3, 0.4, 0.2))


func test_toon_material_has_outline_pass_by_default() -> void:
	var material := ToonMaterial.create(Color.WHITE)
	assert_object(material.next_pass).is_not_null()
	assert_str((material.next_pass as ShaderMaterial).shader.resource_path) \
		.is_equal(ToonMaterial.OUTLINE_SHADER_PATH)


func test_toon_material_can_skip_outline() -> void:
	var material := ToonMaterial.create(Color.WHITE, false)
	assert_object(material.next_pass).is_null()
