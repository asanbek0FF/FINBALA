# Материалы Фини

GLB содержит два материала Principled BSDF `Finni plumage` и `Finni face`. Цвет хранится в атрибуте вершин `Color` и экспортируется в `COLOR_0`. Шершавость материалов равна 0.66 и 0.58 соответственно. Оба материала непрозрачные и используют штатный PBR-шейдер Godot.

Палитра находится в `../blender/build_finni.py`. Студийный свет в Blender задаёт `../blender/studio.py`, а свет Godot настраивается в `../demo/FinniDemo.tscn`. Материалам не нужны текстуры, UV или тангенты.


Godot запускает `import_finni_materials.gd` при импорте. Он переводит линейную палитру glTF в sRGB и подключает материалы `.tres` для согласованного отображения в Compatibility и Mobile. [BaseMaterial3D](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html#class-basematerial3d-property-vertex-color-is-srgb)
