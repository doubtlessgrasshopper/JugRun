extends Node3D
## Placeholder P-47 built from primitive meshes with the final toon material.
## Swap for the real model later; keep the node name "Model" so scripts don't change.
## Forward is -Z (Godot convention), wings span X, up is +Y.

const OLIVE_DRAB := Color(0.36, 0.38, 0.24)
const NEUTRAL_GREY := Color(0.62, 0.63, 0.6)
const ID_BAND := Color(0.92, 0.9, 0.82)
const PROP_DARK := Color(0.12, 0.12, 0.12)

var _propeller: Node3D


func _ready() -> void:
	var model := Node3D.new()
	model.name = "Model"
	add_child(model)

	# Fuselage: a long capsule lying along Z.
	var fuselage := CapsuleMesh.new()
	fuselage.radius = 0.75
	fuselage.height = 10.0
	_add_part(model, fuselage, OLIVE_DRAB, Vector3.ZERO, Vector3(90, 0, 0))

	# Big radial-engine cowling at the nose.
	var cowling := CylinderMesh.new()
	cowling.top_radius = 0.82
	cowling.bottom_radius = 0.9
	cowling.height = 1.6
	_add_part(model, cowling, ID_BAND, Vector3(0, 0, -4.2), Vector3(90, 0, 0))

	# Wings, slightly behind the cowling.
	var wing := BoxMesh.new()
	wing.size = Vector3(12.4, 0.22, 2.4)
	_add_part(model, wing, OLIVE_DRAB, Vector3(0, -0.35, -0.6), Vector3.ZERO)

	# Tailplane and fin.
	var tailplane := BoxMesh.new()
	tailplane.size = Vector3(4.6, 0.16, 1.3)
	_add_part(model, tailplane, OLIVE_DRAB, Vector3(0, 0.2, 4.4), Vector3.ZERO)
	var fin := BoxMesh.new()
	fin.size = Vector3(0.16, 1.8, 1.5)
	_add_part(model, fin, OLIVE_DRAB, Vector3(0, 1.0, 4.4), Vector3.ZERO)

	# Canopy.
	var canopy := SphereMesh.new()
	canopy.radius = 0.55
	canopy.height = 0.9
	_add_part(model, canopy, NEUTRAL_GREY, Vector3(0, 0.75, -0.4), Vector3.ZERO)

	# Propeller: two crossed blades in front of the cowling.
	_propeller = Node3D.new()
	_propeller.name = "Propeller"
	_propeller.position = Vector3(0, 0, -5.1)
	model.add_child(_propeller)
	var blade := BoxMesh.new()
	blade.size = Vector3(0.25, 3.8, 0.08)
	_add_part(_propeller, blade, PROP_DARK, Vector3.ZERO, Vector3.ZERO)
	_add_part(_propeller, blade, PROP_DARK, Vector3.ZERO, Vector3(0, 0, 90))


func _process(delta: float) -> void:
	_propeller.rotate_z(delta * 40.0)


func _add_part(parent: Node3D, mesh: Mesh, colour: Color, pos: Vector3, rot_deg: Vector3) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = ToonMaterial.create(colour)
	part.position = pos
	part.rotation_degrees = rot_deg
	parent.add_child(part)
