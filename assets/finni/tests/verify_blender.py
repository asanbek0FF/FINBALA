# Модуль: Проверка доступности Blender и корректности собранной сцены/ресурсов.
"""Run after opening finni_rigged.blend with Blender background mode."""
import hashlib
import json
import math
import struct
from pathlib import Path

import bpy
from mathutils import Vector

base = Path(__file__).resolve().parents[1]
rig = bpy.data.objects['FinniRig']
face = bpy.data.objects['Face']
body = bpy.data.objects['Body']
root = bpy.context.scene
manifest = json.loads((base/'animations/clips.json').read_text())
assert len(manifest) == 69
assert len(rig.data.bones) == 52
assert len(face.data.shape_keys.key_blocks) == 34
assert {x.name for x in rig.animation_data.nla_tracks} == set(manifest)
source = base/'source/finni_original.glb'
print('Original SHA256', hashlib.sha256(source.read_bytes()).hexdigest())

for obj in (body,face):
    for vertex in obj.data.vertices:
        weights=[entry.weight for entry in vertex.groups if entry.weight > 0]
        assert 0 < len(weights) <= 4 and abs(sum(weights)-1) < 1e-5,(obj.name,vertex.index)
    obj.data.calc_loop_triangles()
    assert all(poly.area > 1e-10 for poly in obj.data.polygons), obj.name

raw=(base/'models/finni_rigged.glb').read_bytes()
assert raw[:4] == b'glTF'
json_size=struct.unpack_from('<I',raw,12)[0]
document=json.loads(raw[20:20+json_size])
assert len(document['skins']) == 1 and len(document['skins'][0]['joints']) == 42
assert len(document['meshes']) == 2
assert set(manifest) == {anim['name'] for anim in document['animations']}
assert any(len(m.get('extras',{}).get('targetNames',[])) == 33 for m in document['meshes'])
assert all(p['attributes']['JOINTS_0'] >= 0 and p['attributes']['WEIGHTS_0'] >= 0
           for m in document['meshes'] for p in m['primitives'])
assert sum(len(p['targets']) for m in document['meshes'] for p in m['primitives'] if 'targets' in p) == 33
triangles=sum(document['accessors'][p['indices']]['count']//3 for m in document['meshes'] for p in m['primitives'])
print('GLB triangles',triangles,'size',len(raw))

# Evaluate the actual armature modifier and face keys at representative beats,
# including multiple head/wing/jaw/morph combinations.
bones=list(rig.pose.bones)
for name in ('walk','run','jump_air','jump_land','wave_hello','point_up','clap','hug','laughing','sleep','wake_up','tap_reaction'):
    track=rig.animation_data.nla_tracks[name]
    strip=track.strips[0]
    facial=face.data.shape_keys.animation_data.nla_tracks.get(name)
    track.mute=False
    if facial:
        facial.mute=False
    for fraction in (0,.18,.38,.55,.73,.90,1):
        frame=strip.frame_start+(strip.frame_end-strip.frame_start)*fraction
        root.frame_set(math.floor(frame),subframe=frame%1)
        dg=bpy.context.evaluated_depsgraph_get()
        for obj in (body,face):
            evaluated=obj.evaluated_get(dg)
            deformed=evaluated.to_mesh()
            assert len(deformed.vertices)==len(obj.data.vertices)
            lo=Vector((20,20,20))
            hi=-lo.copy()
            for vertex in deformed.vertices:
                co=vertex.co
                assert all(math.isfinite(v) for v in co)
                for i in range(3):
                    lo[i]=min(lo[i],co[i])
                    hi[i]=max(hi[i],co[i])
            assert hi.z < 5.5 and lo.z > -.62 and hi.x-lo.x < 4.7,(name,fraction,lo,hi)
            evaluated.to_mesh_clear()
        assert all(math.isfinite(b.matrix.determinant()) for b in bones)
    track.mute=True
    if facial:
        facial.mute=True

# Verify controller motion reaches the IK-driven chain in the saved rig.
root.frame_set(0)
for side in ('L','R'):
    for kind,end,stem,delta in [('Leg','Shin','Foot',Vector((.045,0,.08))),
                                 ('Wing','Wing','Wing',Vector((.04,.08,.04)))]:
        name=f'{kind}_IK_{side}'
        control=rig.pose.bones[f'CTRL_{stem}_{side}']
        joint=rig.pose.bones[f'Shin_{side}' if end=='Shin' else f'Wing_{side}_02']
        rig[name]=1.0
        rig.update_tag()
        bpy.context.view_layer.update()
        old=rig.evaluated_get(bpy.context.evaluated_depsgraph_get()).pose.bones[joint.name].tail.copy()
        control.location=delta
        rig.update_tag()
        bpy.context.view_layer.update()
        now=rig.evaluated_get(bpy.context.evaluated_depsgraph_get()).pose.bones[joint.name].tail.copy()
        assert (now-old).length > .025,(name,old,now)
        control.location=(0,0,0)
        rig[name]=0.0
        rig.update_tag()
        bpy.context.view_layer.update()
print('BLENDER VERIFY PASS')
