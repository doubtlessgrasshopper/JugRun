class_name ToonMaterial
extends RefCounted
## Builds the cel-shaded material used by every model: flat banded lighting plus
## an inverted-hull outline pass (bold comic-book look, cheap enough for Steam Deck).

const TOON_SHADER_PATH := "res://shaders/toon.gdshader"
const OUTLINE_SHADER_PATH := "res://shaders/outline.gdshader"

const _TOON_SHADER: Shader = preload(TOON_SHADER_PATH)
const _OUTLINE_SHADER: Shader = preload(OUTLINE_SHADER_PATH)


static func create(albedo: Color, with_outline: bool = true) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = _TOON_SHADER
	material.set_shader_parameter("albedo", albedo)
	if with_outline:
		var outline := ShaderMaterial.new()
		outline.shader = _OUTLINE_SHADER
		material.next_pass = outline
	return material
