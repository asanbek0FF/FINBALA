@tool
## Модуль: Инструмент импорта: назначает материалы мешам сцены Finni.
extends EditorScenePostImport

## Константа `PLUMAGE`: часть поведения модуля; подробнее см. реализацию ниже.
const PLUMAGE = preload("res://assets/finni/materials/finni_plumage.tres")
## Константа `FACE`: часть поведения модуля; подробнее см. реализацию ниже.
const FACE = preload("res://assets/finni/materials/finni_face.tres")


## Функция `_post_import`: часть поведения модуля; подробнее см. реализацию ниже.
func _post_import(scene: Node) -> Object:
	for child in scene.find_children("*", "MeshInstance3D", true, false):
		var instance := child as MeshInstance3D
		var source := instance.mesh as ArrayMesh
		if source == null or source.get_surface_count() != 1:
			continue
		var arrays := source.surface_get_arrays(0)
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		if colors.is_empty():
			continue
		# glTF COLOR_0 is linear. Compatibility expects sRGB vertex colors.
		# The material flag converts the same sRGB palette on Mobile and Forward+.
		for index in colors.size():
			colors[index] = colors[index].linear_to_srgb()
		arrays[Mesh.ARRAY_COLOR] = colors
		var mesh := ArrayMesh.new()
		mesh.resource_name = source.resource_name
		mesh.blend_shape_mode = source.blend_shape_mode
		for i in source.get_blend_shape_count():
			mesh.add_blend_shape(source.get_blend_shape_name(i))
		mesh.add_surface_from_arrays(source.surface_get_primitive_type(0), arrays, source.surface_get_blend_shape_arrays(0))
		mesh.surface_set_material(0, FACE if mesh.get_blend_shape_count() > 0 else PLUMAGE)
		instance.mesh = mesh
	return scene
