# Модуль: Экспорт данных Facial Blend Shapes из Blender в формат проекта Godot.
"""Write evaluated Blender shape-key actions to glTF weight channels.

Blender 5.3's NLA exporter can sample muted shape-key strips as all zero,
even though it samples the matching armature strips. Replace those channels
with samples of the keyed F-curves from the original Blender action slots.
"""
import json
import struct
from array import array
from pathlib import Path


# Функция append floats: описывает отдельный шаг генерации или проверки ресурса.
def _append_floats(doc, data, values, bounds=False):
    assert len(data) % 4 == 0
    encoded = array('f', values)
    view_index = len(doc['bufferViews'])
    doc['bufferViews'].append({'buffer': 0, 'byteOffset': len(data), 'byteLength': len(encoded)*4})
    data.extend(encoded.tobytes())
    accessor = {'bufferView': view_index, 'componentType': 5126, 'count': len(encoded), 'type': 'SCALAR'}
    if bounds:
        accessor.update(min=[min(values)], max=[max(values)])
    doc['accessors'].append(accessor)
    return len(doc['accessors'])-1


# Функция patch facial curves: описывает отдельный шаг генерации или проверки ресурса.
def patch_facial_curves(glb_path, face, fps, manifest):
    shape_keys = face.data.shape_keys
    raw = glb_path.read_bytes()
    magic, version, total = struct.unpack_from('<4sII', raw)
    assert magic == b'glTF' and version == 2 and total == len(raw)
    json_size = struct.unpack_from('<I', raw, 12)[0]
    doc = json.loads(raw[20:20+json_size])
    data_start = 28+json_size
    assert raw[data_start-4:data_start] == b'BIN\0'
    data = bytearray(raw[data_start:data_start+doc['buffers'][0]['byteLength']])
    data.extend(bytes((-len(data)) % 4))
    face_node, ordered_names = next(
        (i, names) for i, n in enumerate(doc['nodes']) if 'mesh' in n
        if (names := doc['meshes'][n['mesh']].get('extras', {}).get('targetNames')))
    assert list(ordered_names) == [k.name for k in shape_keys.key_blocks][1:]
    tracks = shape_keys.animation_data.nla_tracks
    weight_channel = lambda channel: channel['target']['path'] == 'weights' and channel['target']['node'] == face_node
    for animation in doc['animations']:
        name = animation['name']
        track = tracks.get(name)
        if track is None:
            manifest[name]['morphs'] = []
            continue
        strip = track.strips[0]
        action_strip = strip.action.layers[0].strips[0]
        bag = action_strip.channelbag(strip.action_slot)
        curves = [bag.fcurves.find(shape_keys.key_blocks[key].path_from_id('value')) for key in ordered_names]
        expected = [key for key, curve in zip(ordered_names,curves) if curve is not None]
        assert expected, name
        manifest[name]['morphs'] = expected
        first = round(strip.action_frame_start)
        last = round(strip.action_frame_end)
        timestamps = [(frame-first)/fps for frame in range(first,last+1)]
        samples = [curve.evaluate(frame) if curve is not None else 0.0
                   for frame in range(first,last+1) for curve in curves]
        assert max(samples) > .05, name
        input_accessor = _append_floats(doc, data, timestamps, bounds=True)
        output_accessor = _append_floats(doc, data, samples)
        target = {'node':face_node, 'path':'weights'}
        channel = next((c for c in animation['channels'] if weight_channel(c)), None)
        if channel is None:
            channel = {'sampler':len(animation['samplers']), 'target':target}
            animation['channels'].append(channel)
            animation['samplers'].append({})
        animation['samplers'][channel['sampler']] = {
            'input':input_accessor, 'output':output_accessor, 'interpolation':'LINEAR'}
    doc['buffers'][0]['byteLength'] = len(data)
    content = json.dumps(doc,separators=(',',':'),ensure_ascii=False).encode('utf-8')
    content += b' ' * ((-len(content)) % 4)
    blob = struct.pack('<4sII', magic,version,28+len(content)+len(data))
    blob += struct.pack('<I4s',len(content),b'JSON') + content
    blob += struct.pack('<I4s',len(data),b'BIN\0') + data
    temporary = glb_path.with_suffix('.glb.tmp')
    temporary.write_bytes(blob)
    temporary.replace(glb_path)


if __name__ == '__main__':
    import bpy
    folder=Path(__file__).resolve().parents[1]
    manifest_path=folder/'animations/clips.json'
    manifest=json.loads(manifest_path.read_text(encoding='utf-8'))
    patch_facial_curves(folder/'models/finni_rigged.glb',bpy.data.objects['Face'],bpy.context.scene.render.fps,manifest)
    manifest_path.write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
    print('Baked facial curves:',sum(bool(clip['morphs']) for clip in manifest.values()))
