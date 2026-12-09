# Модуль: Настройка рендер-студии Blender для превью и проверочных изображений Finni.
"""Editable gray sweep and area-light setup inspired by the front reference."""
import bpy
from mathutils import Vector

# Функция aim: описывает отдельный шаг генерации или проверки ресурса.
def aim(obj,at):
    obj.rotation_euler=(Vector(at)-obj.location).to_track_quat('-Z','Y').to_euler()

# Функция make studio: описывает отдельный шаг генерации или проверки ресурса.
def make_studio(scene):
    studio=bpy.data.collections.new('Studio reference lighting')
    scene.collection.children.link(studio)
# Функция obj: описывает отдельный шаг генерации или проверки ресурса.
    def obj(name,data,pos):
        node=bpy.data.objects.new(name,data)
        studio.objects.link(node)
        node.location=pos
        return node
    cam=obj('Portrait camera',bpy.data.cameras.new('Portrait'),(.055,-9.8,2.17))
    cam.data.type='ORTHO'
    cam.data.ortho_scale=4.02
    aim(cam,(.015,0,1.79))
    scene.camera=cam
    ground=bpy.data.meshes.new('Gray sweep')
    ground.from_pydata([(-200,-200,0),(200,-200,0),(200,200,0),(-200,200,0)],[],[(0,1,2,3)])
    mat=bpy.data.materials.new('Studio gray')
    shader=mat.node_tree.nodes.get('Principled BSDF')
    shader.inputs['Base Color'].default_value=(.33,.31,.34,1)
    shader.inputs['Roughness'].default_value=1
    shader.inputs['Emission Color'].default_value=(.35,.32,.37,1)
    shader.inputs['Emission Strength'].default_value=.42
    ground.materials.append(mat)
    obj('Gray sweep',ground,(0,0,.005))
    for name,pos,power,size,color in [
        ('Large key',(-3.5,-4.9,7),750,5,(1,.92,.84)),
        ('Front bounce',(3.2,-3.6,4.5),270,4.7,(.89,.94,1)),
        ('Top rim',(1.4,2.2,6),460,3.5,(1,.94,.90))]:
        light=bpy.data.lights.new(name,'AREA')
        light.energy=power
        light.shape='DISK'
        light.size=size
        light.color=color
        aim(obj(name,light,pos),(0,0,1.7))
    scene.world=bpy.data.worlds.new('Studio ambient')
    scene.world.use_nodes=True
    background=scene.world.node_tree.nodes.get('Background')
    background.inputs['Color'].default_value=(.47,.43,.45,1)
    background.inputs['Strength'].default_value=.32
    scene.render.engine='CYCLES'
    scene.cycles.samples=24
    scene.cycles.use_denoising=True
    scene.view_settings.view_transform='AgX'
    scene.view_settings.look='AgX - Medium High Contrast'
    scene.render.resolution_x=720
    scene.render.resolution_y=768
    scene.render.resolution_percentage=100
    scene.render.image_settings.file_format='PNG'

# Функция render studio: описывает отдельный шаг генерации или проверки ресурса.
def render_studio(scene,folder):
    scene.render.filepath=str(folder/'finni_studio.png')
    bpy.ops.render.render(write_still=True)
    scene.camera.location=(5.0,-8.7,2.8)
    aim(scene.camera,(0,0,1.73))
    scene.render.filepath=str(folder/'finni_three_quarter.png')
    bpy.ops.render.render(write_still=True)
    scene.camera.location=(8.5,.35,2.37)
    aim(scene.camera,(0,0,1.73))
    scene.render.filepath=str(folder/'finni_side.png')
    bpy.ops.render.render(write_still=True)
