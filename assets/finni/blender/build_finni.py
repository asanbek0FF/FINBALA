# Модуль: Blender-сценарий сборки 3D-модели Finni, её рига, мимики и анимационных данных.
"""Build the editable mascot and its runtime export with Blender 5.3."""
import json
import math
import struct
import sys
from collections import defaultdict
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Quaternion, Vector

HERE = Path(__file__).resolve().parent
ASSET = HERE.parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(HERE))
from clips import CLIPS, author_actions
from export_facial_curves import patch_facial_curves

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = 30
scene.unit_settings.system = 'METRIC'

BROWN = (0.132, 0.045, 0.025, 1)
GRAY = (0.72, 0.70, 0.74, 1)
WHITE = (0.97, 0.94, 0.90, 1)
BLACK = (0.012, 0.009, 0.007, 1)
YELLOW = (1.0, 0.56, 0.004, 1)
MOUTH = (0.032, 0.012, 0.009, 1)
FLASH = (1.0, 0.98, 0.92, 1)

# Функция load source: описывает отдельный шаг генерации или проверки ресурса.
def load_source():
    data = (ASSET / 'source/finni_original.glb').read_bytes()
    size = struct.unpack_from('<I', data, 12)[0]
    doc = json.loads(data[20:20 + size])
    binary = memoryview(data)[28 + size:]
# Функция read: описывает отдельный шаг генерации или проверки ресурса.
    def read(index, code):
        a = doc['accessors'][index]
        v = doc['bufferViews'][a['bufferView']]
        offset = a.get('byteOffset', 0) + v.get('byteOffset', 0)
        unpacker = struct.Struct('<' + code)
        stride = v.get('byteStride', unpacker.size)
        return [unpacker.unpack_from(binary, offset + i * stride) for i in range(a['count'])]
    parts = {}
    for node in doc['nodes']:
        if 'mesh' not in node:
            continue
        p = doc['meshes'][node['mesh']]['primitives'][0]
        index_type = {5123: 'H', 5125: 'I'}[doc['accessors'][p['indices']]['componentType']]
        points = read(p['attributes']['POSITION'], 'fff')
        flat = [i for i, in read(p['indices'], index_type)]
        parts[node['name']] = (points, list(zip(flat[::3], flat[1::3], flat[2::3])))
    return parts

source = load_source()

# Функция activate: описывает отдельный шаг генерации или проверки ресурса.
def activate(obj):
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj

# Функция shell: описывает отдельный шаг генерации или проверки ресурса.
def shell(name, vertices, faces):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    scene.collection.objects.link(obj)
    return obj

# Функция original: описывает отдельный шаг генерации или проверки ресурса.
def original(name, transform):
    points, faces = source[name]
    return shell(name, [transform(Vector(co)) for co in points], faces)

# Функция oval: описывает отдельный шаг генерации или проверки ресурса.
def oval(name, center, axes, tilt=0.0, segments=32, rings=18):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings)
    obj = bpy.context.object
    obj.name = name
    turn = Matrix.Rotation(tilt, 3, 'Y')
    for vert in obj.data.vertices:
        vert.co = Vector(center) + turn @ Vector([vert.co[i] * axes[i] for i in range(3)])
    return obj

# Функция meld: описывает отдельный шаг генерации или проверки ресурса.
def meld(name, objects, voxel, ratio):
    bpy.ops.object.select_all(action='DESELECT')
    for obj in objects:
        obj.select_set(True)
    obj = objects[0]
    bpy.context.view_layer.objects.active = obj
    if len(objects) > 1:
        bpy.ops.object.join()
    obj.name = name
    obj.data.remesh_voxel_size = voxel
    bpy.ops.object.voxel_remesh()
    smoothing = obj.modifiers.new('Round seams', 'SMOOTH')
    smoothing.factor = 1.0
    smoothing.iterations = 8
    bpy.ops.object.modifier_apply(modifier=smoothing.name)
    reduction = obj.modifiers.new('Runtime triangles', 'DECIMATE')
    reduction.ratio = ratio
    bpy.ops.object.modifier_apply(modifier=reduction.name)
    return obj

# Функция smoothstep: описывает отдельный шаг генерации или проверки ресурса.
def smoothstep(lo, hi, x):
    t = max(0.0, min(1.0, (x - lo) / (hi - lo)))
    return t * t * (3.0 - 2.0 * t)

# Функция rigid: описывает отдельный шаг генерации или проверки ресурса.
def rigid(name):
    return lambda _: {name: 1.0}

# Функция chain: описывает отдельный шаг генерации или проверки ресурса.
def chain(links, x):
    for (a, start), (b, end) in zip(links, links[1:]):
        if x <= end:
            t = smoothstep(start, end, x)
            return {a: 1.0 - t, b: t}
    return {links[-1][0]: 1.0}

rig_data = bpy.data.armatures.new('Finni Skeleton')
rig = bpy.data.objects.new('FinniRig', rig_data)
scene.collection.objects.link(rig)
rig.show_in_front = True
activate(rig)
bpy.ops.object.mode_set(mode='EDIT')
definitions = {}

# Функция bone: описывает отдельный шаг генерации или проверки ресурса.
def bone(name, head, tail, parent=None, deform=True):
    b = rig_data.edit_bones.new(name)
    b.head, b.tail, b.use_deform = head, tail, deform
    b.align_roll(Vector((0, -1, 0)))
    if parent:
        b.parent = rig_data.edit_bones[parent]
    definitions[name] = (head, tail, parent, deform)
    return name

bone('Root', (0,0,0), (0,0,.28))
bone('Pelvis',(0,0,.83),(0,0,1.10),'Root')
bone('Spine_01',(0,0,1.10),(0,0,1.33),'Pelvis')
bone('Spine_02',(0,0,1.33),(0,0,1.55),'Spine_01')
bone('Chest',(0,0,1.55),(0,0,1.86),'Spine_02')
bone('Neck_01',(0,0,1.86),(0,0,2.00),'Chest')
bone('Neck_02',(0,0,2.00),(0,0,2.15),'Neck_01')
bone('Head',(0,0,2.15),(0,0,3.03),'Neck_02')
bone('Beak_Upper',(0,-.55,2.04),(0,-.85,2.11),'Head')
bone('Beak_Lower',(0,-.55,2.04),(0,-.84,1.91),'Head')
crest = [
    ((.20,.01,2.96),(.68,.02,3.53)),
    ((.37,.06,2.96),(.96,.08,3.31)),
    ((.48,.12,2.88),(.92,.14,3.06))]
for i,(h,t) in enumerate(crest,1):
    bone(f'Crest_{i:02}',h,t,'Head')
for side, sign in [('L',-1),('R',1)]:
# Функция coord: описывает отдельный шаг генерации или проверки ресурса.
    def coord(x,y,z):
        return (x * sign,y,z)
# Функция sided: описывает отдельный шаг генерации или проверки ресурса.
    def sided(n,*args,**kw):
        return bone(n.format(side=side),*args,**kw)
    shoulder=coord(.67,0,1.66)
    elbow=coord(.99,0,1.43)
    wrist=coord(1.28,-.01,1.20)
    tip=coord(1.52,-.01,1.03)
    hip=coord(.35,.035,.79)
    knee=coord(.405,-.075,.52)
    ankle=coord(.47,.025,.24)
    sided('Eye_{side}',coord(.365,-.42,2.47),coord(.365,-.69,2.47),'Head')
    sided('Eyelid_Upper_{side}',coord(.365,-.53,2.56),coord(.365,-.74,2.56),'Head')
    sided('Eyelid_Lower_{side}',coord(.365,-.53,2.38),coord(.365,-.74,2.38),'Head')
    sided('Shoulder_{side}',coord(.47,0,1.71),shoulder,'Chest')
    sided('Wing_{side}_01',shoulder,elbow,f'Shoulder_{side}')
    sided('Wing_{side}_02',elbow,wrist,f'Wing_{side}_01')
    sided('Wing_{side}_Tip',wrist,tip,f'Wing_{side}_02')
    sided('Thigh_{side}',hip,knee,'Pelvis')
    sided('Shin_{side}',knee,ankle,f'Thigh_{side}')
    sided('Foot_{side}',ankle,coord(.52,-.26,.12),f'Shin_{side}')
    for i, dx in enumerate((-.17,0,.17),1):
        sided('Toe_{side}_%02d'%i,coord(.52+dx,-.23,.11),coord(.52+dx,-.43,.09),f'Foot_{side}')
    sided('CTRL_Foot_{side}',ankle,coord(.49,-.24,.24),'Root',deform=False)
    sided('CTRL_Knee_{side}',coord(.40,-.85,.53),coord(.40,-1.04,.53),'Root',deform=False)
    sided('CTRL_Gaze_{side}',coord(.21,-1.62,2.46),coord(.21,-1.85,2.46),'Root',deform=False)
    sided('CTRL_Wing_{side}',wrist,coord(1.34,-.25,1.12),'Chest',deform=False)
    sided('CTRL_WingPole_{side}',coord(1.01,.68,1.28),coord(1.01,.88,1.28),'Chest',deform=False)
bone('Tail_01',(.36,.33,1.09),(.57,.43,.87),'Pelvis')
bone('Tail_02',(.57,.43,.87),(.77,.47,.69),'Tail_01')
bone('Tail_03',(.77,.47,.69),(1.10,.49,.53),'Tail_02')
bpy.ops.object.mode_set(mode='OBJECT')

pieces = []
# Функция piece: описывает отдельный шаг генерации или проверки ресурса.
def piece(obj, color, weights, face=False, tag=None):
    pieces.append((obj,color,weights,face,tag or obj.name))

body = original('Body_brown', lambda v: (v.x*1.01, v.y*1.16, .62+(v.z-.63)*.94))
piece(body, BROWN, lambda v: chain([('Pelvis',.91),('Spine_01',1.13),
                                   ('Spine_02',1.40),('Chest',1.75)], v.z))
head_parts = [original('Head_gray',lambda v: (v.x*1.21,v.y*1.02,1.76+(v.z-1.66)*.90))]
for i, (x,z,tilt) in enumerate([(-.79,1.92,.68),(-.53,1.80,.36),(-.19,1.72,.17),
                                   (.19,1.72,-.17),(.53,1.80,-.36),(.79,1.92,-.68)]):
    head_parts.append(oval(f'Ruff_{i}', (x,-.18,z+.12),(.154,.275,.25),tilt))
for i,(x,z,rx,rz,tilt) in enumerate([(.49,3.28,.178,.45,.80),(.66,3.09,.173,.46,1.22),
                                       (.73,2.91,.143,.35,1.80)],1):
    head_parts.append(oval(f'Crest_{i}', (x,.00,z), (rx,.213,rz), tilt))
head = meld('Head and plumage',head_parts,.030,.25)
# Функция head skin: описывает отдельный шаг генерации или проверки ресурса.
def head_skin(v):
    crest_weight = smoothstep(.18,.70,v.x) * smoothstep(2.72,3.05,v.z)
    crest_weight = max(crest_weight, smoothstep(3.02,3.48,v.z) * smoothstep(.16,.47,v.x))
    if v.x > .78 and v.z > 2.80:
        crest_weight = max(crest_weight, smoothstep(.76, .99, v.x)*.86)
    weights = chain([('Crest_03',2.89),('Crest_02',3.11),('Crest_01',3.38)],v.z)
    return {'Head':1-crest_weight, **{k:w*crest_weight for k,w in weights.items()}}
piece(head, GRAY, head_skin, True,'head')

for side, sign in [('L',-1),('R',1)]:
    source_name = 'Left_wing' if sign < 0 else 'Right_wing'
    wing = meld(f'Wing_{side}', [
        original(source_name,lambda v: (sign*(.57+(abs(v.x)-.46)*1.35),v.y*.82,1.33+(v.z-1.47)*.93)),
        oval('Flight feather outer',(sign*1.18,-.014,1.30),(.177,.265,.46),-sign*.76),
        oval('Flight feather inner',(sign*.99,-.045,1.18),(.174,.25,.40),-sign*.56)],
        .033,.29)
    piece(wing,BROWN,lambda v,s=side: chain([(f'Shoulder_{s}',.64),(f'Wing_{s}_01',.89),
        (f'Wing_{s}_02',1.14),(f'Wing_{s}_Tip',1.45)], abs(v.x) + max(0,1.33-v.z)*.22))
    foot = meld(f'Leg_and_foot_{side}',[
        oval('Leg',(sign*.42,.02,.55),(.165,.155,.40),-sign*.20),
        oval('Foot',(sign*.55,-.15,.173),(.425,.33,.205),sign*.03)],
        .027,.33)
    for v in foot.data.vertices:
        v.co.z=max(.016, v.co.z)
# Функция foot skin: описывает отдельный шаг генерации или проверки ресурса.
    def foot_skin(v,s=side):
        if v.z >= .20:
            return chain([(f'Foot_{s}',.20),(f'Shin_{s}',.38),(f'Thigh_{s}',.70)],v.z)
        stretch = smoothstep(.23,.44,-v.y)*.73
        toe = chain([(f'Toe_{s}_01',.36),(f'Toe_{s}_02',.52),(f'Toe_{s}_03',.74)],abs(v.x))
        return {f'Foot_{s}':1-stretch, **{k:w*stretch for k,w in toe.items()}}
    piece(foot,YELLOW,foot_skin)
    white_center=(sign*.374,-.50,2.455 + (.027 if side=='L' else -.013))
    pupil_center=(sign*.175,-.655,2.405 + (.029 if side=='L' else -.010))
    piece(oval('Sclera',white_center,(.397,.15,.420),sign*.18,32,21),WHITE,rigid('Head'),True,f'eye_{side}')
    piece(oval('Pupil',pupil_center,(.181,.093,.198),sign*.08,28,18),BLACK,rigid(f'Eye_{side}'),True,f'pupil_{side}')
    shine=(pupil_center[0]+.064,pupil_center[1]-.082,pupil_center[2]+.086)
    piece(oval('Catchlight',shine,(.031,.013,.033),segments=12,rings=8),FLASH,rigid(f'Eye_{side}'),True,f'shine_{side}')
    piece(oval('Lower contour', (sign*.386,-.526,2.459), (.34,.023,.028),sign*-.1,20,8),
          GRAY,rigid(f'Eyelid_Lower_{side}'),True,f'lowerlid_{side}')
    piece(oval('Upper contour', (sign*.374,-.526,2.464), (.36,.023,.030),sign*.08,20,8),
          GRAY,rigid(f'Eyelid_Upper_{side}'),True,f'upperlid_{side}')

tail = meld('Tail plumage',[
    oval('Tail outer',(.77,.37,.75),(.163,.182,.39),-.65),
    oval('Tail middle',(.67,.40,.66),(.164,.165,.36),-.52),
    oval('Tail inner',(.55,.42,.63),(.153,.167,.30),-.43)],.028,.35)
piece(tail,GRAY,lambda v: chain([('Tail_01',.37),('Tail_02',.67),('Tail_03',1.02)],v.x))

# A superellipse gives the beak a rounded diamond in front view. The closed
# upper and lower shells share their seam, so neither reveals a missing back.
# Функция signpow: описывает отдельный шаг генерации или проверки ресурса.
def signpow(value, exp):
    return math.copysign(abs(value)**exp,value)

beak_z = 2.047
# Функция create bill: описывает отдельный шаг генерации или проверки ресурса.
def create_bill(name, upper):
    steps, rings = 48, 18
    coords = []
    for level in range(rings+1):
        start = math.radians(-5)
        phi = start + (math.pi/2-start)*(level / rings)
        for j in range(steps):
            t = math.tau*j/steps
            u, v = math.cos(t), math.sin(t)
            size = max(.001, math.cos(phi))
            z = beak_z + (1 if upper else -1)*(.246 if upper else .223)*math.sin(phi)
            x = .301 * signpow(u, 0.85) * size**1.6
            y = -.605 - (.241 if v >= 0 else .08) * signpow(v,.60) * size**.66
            coords.append((x,y,z))
    faces = [(i*steps+j,i*steps+(j+1)%steps,(i+1)*steps+(j+1)%steps,(i+1)*steps+j)
             for i in range(rings) for j in range(steps)]
    faces.extend([tuple(reversed(range(steps))),tuple(range(rings*steps,(rings+1)*steps))])
    return shell(name,coords,faces)

piece(create_bill('Upper bill',True),YELLOW,rigid('Beak_Upper'),True,'upper')
piece(create_bill('Lower bill',False),YELLOW,rigid('Beak_Lower'),True,'lower')
# Функция bill front: описывает отдельный шаг генерации или проверки ресурса.
def bill_front(x,z):
    upper=z >= beak_z
    radius = math.sqrt(max(.001,1-((z-beak_z)/(.246 if upper else .223))**2))
    c = min(.999, (abs(x)/(.301*radius**1.6))**(1/.85))
    return -.605-.241*(math.sqrt(1-c*c)**.60)*radius**.66

# Функция mouth patch: описывает отдельный шаг генерации или проверки ресурса.
def mouth_patch():
    coords=[(0,bill_front(0,2.026)-.013,2.026)]
    count=64
    for r in (.25,.5,.75,1.0):
        for j in range(count):
            a=math.tau*j/count
            x=.145*math.cos(a)*r
            z=2.029+(.062 if math.sin(a)>0 else .082)*math.sin(a)*r + .037*(abs(x)/.145)**1.65
            coords.append((x,bill_front(x,z)-.013,z))
    faces=[(0,1+j,1+(j+1)%count) for j in range(count)]
    faces.extend((1+i*count+j,1+(i+1)*count+j,1+(i+1)*count+(j+1)%count,1+i*count+(j+1)%count)
                 for i in range(3) for j in range(count))
    return shell('Smile inset',coords,faces)
piece(mouth_patch(),MOUTH,lambda v: chain([('Beak_Lower',2.005),('Beak_Upper',2.057)],v.z),True,'mouth')

# Функция material: описывает отдельный шаг генерации или проверки ресурса.
def material(name,roughness):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color=(.7,.55,.38,1)
    tree=mat.node_tree
    shader=tree.nodes.get('Principled BSDF')
    shader.inputs['Roughness'].default_value=roughness
    shader.inputs['Specular IOR Level'].default_value=.24
    color=tree.nodes.new('ShaderNodeVertexColor')
    color.layer_name='Color'
    tree.links.new(color.outputs['Color'],shader.inputs['Base Color'])
    return mat

# Функция merge: описывает отдельный шаг генерации или проверки ресурса.
def merge(is_face):
    coords,faces,colors,tags = [],[],[],[]
    assignments=defaultdict(list)
    for obj,color,weigh,face,tag in pieces:
        if face!=is_face:
            continue
        bm=bmesh.new()
        bm.from_mesh(obj.data)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(obj.data)
        bm.free()
        offset=len(coords)
        for vertex in obj.data.vertices:
            v=vertex.co.copy()
            coords.append(v)
            colors.append(color)
            tags.append(tag)
            factors=weigh(v)
            factors={k:w for k,w in factors.items() if w>1e-5}
            norm=sum(factors.values())
            assert 0 < len(factors) <= 4 and norm > 0
            for k,w in factors.items():
                assignments[k].append((offset+vertex.index,w/norm))
        faces += [tuple(offset+j for j in f.vertices) for f in obj.data.polygons]
        bpy.data.objects.remove(obj,do_unlink=True)
    name='Face' if is_face else 'Body'
    mesh=shell(name,coords,faces)
    mesh.data.materials.append(material('Finni face' if is_face else 'Finni plumage',.58 if is_face else .66))
    attr=mesh.data.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='POINT')
    for entry,color in zip(attr.data,colors):
        entry.color=color
    for poly in mesh.data.polygons:
        poly.use_smooth=len(poly.vertices)<40
    for name, weighted in assignments.items():
        group=mesh.vertex_groups.new(name=name)
        for i,w in weighted:
            group.add([i],w,'REPLACE')
    arm=mesh.modifiers.new('Finni skin','ARMATURE')
    arm.object=rig
    mesh.parent=rig
    return mesh,coords,tags

body_mesh,_,_=merge(False)
face_mesh,face_coords,face_tags=merge(True)

morphs = {
    'blink_left': {'L':1.0}, 'blink_right': {'R':1.0}, 'blink_both': {'L':1.0,'R':1.0},
    'wink_left': {'L':1.0,'smile_L':.45}, 'wink_right': {'R':1.0,'smile_R':.45},
    'squint_left': {'L':.44}, 'squint_right': {'R':.44}, 'eyes_wide': {'L':-.24,'R':-.24},
    'pupil_dilate': {'pupil':.30}, 'pupil_contract': {'pupil':-.32},
    'smile': {'smile_L':.85,'smile_R':.85,'bill_width':.11},
    'smile_left': {'smile_L':1.0}, 'smile_right': {'smile_R':1.0},
    'sad': {'smile_L':-.88,'smile_R':-.88,'L':.21,'R':.21},
    'angry': {'L':.40,'R':.40,'brow':1.0,'smile_L':-.63,'smile_R':-.63},
    'surprised': {'L':-.2,'R':-.2,'pupil':-.16,'jaw':15,'bill_width':-.17},
    'confused': {'L':.32,'R':-.10,'smile_R':.51}, 'scared': {'L':-.18,'R':-.18,'pupil':-.31,'jaw':8},
    'excited': {'L':-.14,'R':-.14,'smile_L':1,'smile_R':1,'jaw':12},
    'sleepy': {'L':.66,'R':.66,'smile_L':-.18,'smile_R':-.18},
    'mouth_open': {'jaw':29}, 'mouth_closed': {'seal':.86},
    'laugh': {'L':.55,'R':.55,'smile_L':1,'smile_R':1,'jaw':24}, 'cheek_raise': {'cheek':1,'L':.11,'R':.11},
    'viseme_A': {'jaw':27,'bill_width':.06}, 'viseme_E': {'jaw':11,'bill_width':.14},
    'viseme_I': {'jaw':7,'bill_width':.09}, 'viseme_O': {'jaw':22,'bill_width':-.15},
    'viseme_U': {'jaw':12,'bill_width':-.22}, 'viseme_MBP': {'seal':.92},
    'viseme_FV': {'jaw':4,'smile_L':.22,'smile_R':.22}, 'viseme_L': {'jaw':15,'bill_width':-.08},
    'viseme_REST': {'seal':.28},
}

# Функция reshape: описывает отдельный шаг генерации или проверки ресурса.
def reshape(v,tag,m):
    x,y,z=v
    if tag.startswith(('eye_', 'pupil_', 'shine_', 'lowerlid_', 'upperlid_')):
        side=tag[-1]
        sign=-1 if side=='L' else 1
        c=m.get(side,0)
        center=2.43 + (.025 if side=='L' else -.014)
        pupil_z=2.405 + (.029 if side=='L' else -.010)
        if tag.startswith('eye_'):
            z += (center-z)*c*.975 + smoothstep(.08,.37,abs(x))*(x*sign-.30)*sign*m.get('brow',0)*.06
            y += max(0,c)*.065
        elif tag.startswith(('pupil_','shine_')):
            p=m.get('pupil',0)
            x += (x-sign*.175)*p
            z += (pupil_z-z)*c*.975 + (z-pupil_z)*p
            y += (.043 if tag.startswith('shine_') else .019)*max(c,0)
        else:
            z += (.085 if tag.startswith('upperlid_') else -.063)*max(c,0)
            y -= .05*max(c,0)
    if tag in ('upper','lower','mouth'):
        wide=m.get('bill_width',0)
        if tag=='mouth':
            z += (2.056-z)*m.get('seal',0)
            z += .050*min(1,abs(x)/.145)**1.4*m.get('smile_L' if x<0 else 'smile_R',0)
            x *= 1+wide
            y = bill_front(x,z)-.014
        else:
            x *= 1+wide*.32
        if tag=='lower' or tag=='mouth':
            jaw_weight=1.0 if tag=='lower' else (1-smoothstep(2.005,2.057,v.z))
            pivot=Vector((0,-.55,2.047))
            rotated=pivot+Matrix.Rotation(math.radians(m.get('jaw',0)*jaw_weight),3,'X')@(Vector((x,y,z))-pivot)
            x,y,z=rotated
    if tag=='head':
        z += .062*m.get('cheek',0)*math.exp(-((z-2.13)/.19)**2-((abs(x)-.56)/.18)**2)*smoothstep(.05,.45,-y)
    return (x,y,z)

face_mesh.shape_key_add(name='Basis',from_mix=False)
for name,m in morphs.items():
    key = face_mesh.shape_key_add(name=name,from_mix=False)
    for v,tag,dest in zip(face_coords,face_tags,key.data):
        dest.co=reshape(v,tag,m)
    assert any((d.co-v).length > .002 for d,v in zip(key.data,face_coords)),name

# Функция custom shape: описывает отдельный шаг генерации или проверки ресурса.
def custom_shape(name, size):
    obj=bpy.data.objects.new(name,bpy.data.meshes.new(name))
    vertices=[(math.cos(i*math.tau/20)*size,0,math.sin(i*math.tau/20)*size) for i in range(20)]
    obj.data.from_pydata(vertices,[(i,(i+1)%20) for i in range(20)],[])
    obj.use_fake_user=True
    return obj

# Функция setup controls: описывает отдельный шаг генерации или проверки ресурса.
def setup_controls():
    collections={n:rig_data.collections.new(n) for n in ['Body','Face','Left','Right','IK and gaze']}
    ring=custom_shape('Finni control ring',.7)
    for p in rig.pose.bones:
        p.rotation_mode='QUATERNION'
        group='IK and gaze' if p.name.startswith('CTRL_') else (
            'Face' if p.name.startswith(('Eye','Eyelid','Beak','Crest')) else
            'Left' if '_L' in p.name else 'Right' if '_R' in p.name else 'Body')
        collections[group].assign(p.bone)
        if p.name.startswith('CTRL_') or p.name in ('Root','Pelvis','Chest','Head'):
            p.custom_shape=ring
            p.bone.color.palette={'IK and gaze':'THEME04','Body':'THEME03'}.get(group,'THEME02')
    for side in ('L','R'):
        for part, owner, target, pole in [
            ('Leg',f'Shin_{side}', f'CTRL_Foot_{side}', f'CTRL_Knee_{side}'),
            ('Wing',f'Wing_{side}_02',f'CTRL_Wing_{side}',f'CTRL_WingPole_{side}')]:
            label=f'{part}_IK_{side}'
            rig[label]=0.0
            rig.id_properties_ui(label).update(min=0,max=1,description='0 = FK, 1 = IK')
            p=rig.pose.bones[owner]
            c=p.constraints.new('IK')
            c.name=label
            c.target=rig; c.subtarget=target
            c.pole_target=rig; c.pole_subtarget=pole
            parent_head=Vector(definitions[p.parent.name][0])
            joint=Vector(definitions[owner][0])
            tip=Vector(definitions[owner][1])
            pole_point=Vector(definitions[pole][0])
            base_axis=(joint-parent_head).normalized()
            pole_normal=(tip-parent_head).cross(pole_point-parent_head)
            pole_axis=pole_normal.cross(base_axis).normalized()
            base_x=p.parent.bone.matrix_local.to_3x3().col[0]
            c.pole_angle=math.atan2(base_axis.dot(base_x.cross(pole_axis)),base_x.dot(pole_axis))
            c.chain_count=2
            c.use_stretch=False
            p.ik_stretch=0
            p.parent.ik_stretch=0
            driver=c.driver_add('influence').driver
            var=driver.variables.new(); var.name='blend'; var.type='SINGLE_PROP'
            var.targets[0].id=rig; var.targets[0].data_path=f'["{label}"]'
            driver.expression='blend'
        label=f'Gaze_{side}'
        rig[label]=0.0
        rig.id_properties_ui(label).update(min=0,max=1,description='0 = FK, 1 = target')
        c=rig.pose.bones[f'Eye_{side}'].constraints.new('DAMPED_TRACK')
        c.target=rig; c.subtarget=f'CTRL_Gaze_{side}'; c.track_axis='TRACK_Y'
        driver=c.driver_add('influence').driver
        var=driver.variables.new(); var.name='blend'; var.type='SINGLE_PROP'
        var.targets[0].id=rig; var.targets[0].data_path=f'["{label}"]'
        driver.expression='blend'
    for name in ['Head','Beak_Lower','Wing_L_Tip','Wing_R_Tip']:
        c=rig.pose.bones[name].constraints.new('LIMIT_ROTATION')
        c.owner_space='LOCAL'
        limit=math.radians(60 if name=='Head' else 52)
        c.use_limit_x=c.use_limit_y=c.use_limit_z=True
        c.min_x=c.min_y=c.min_z=-limit
        c.max_x=c.max_y=c.max_z=limit
        c.use_transform_limit=True
setup_controls()
author_actions(rig,face_mesh,scene)

bpy.context.preferences.filepaths.save_version=0
activate(rig)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        region=area.spaces.active.region_3d
        region.view_rotation=Quaternion((1,0,0),math.radians(83))
        region.view_distance=6.4
        region.view_location=(0,0,1.74)
        area.spaces.active.shading.color_type='VERTEX'
        area.spaces.active.shading.show_cavity=True
        area.spaces.active.overlay.show_overlays=False

# Export the neutral/model collection before the studio setup, which is editable in Blender.
bpy.ops.export_scene.gltf(filepath=str(ASSET/'models/finni_rigged.glb'),export_format='GLB',
    export_texcoords=False,export_vertex_color='ACTIVE',export_def_bones=True,export_influence_nb=4,
    export_animation_mode='NLA_TRACKS',export_force_sampling=True,export_anim_slide_to_zero=True,
    export_morph_normal=False,export_morph_tangent=False,export_optimize_animation_keep_anim_armature=False)
patch_facial_curves(ASSET/'models/finni_rigged.glb',face_mesh,scene.render.fps,CLIPS)
(ASSET/'animations/clips.json').write_text(json.dumps(CLIPS,indent=2)+'\n',encoding='utf-8')
for mesh in (body_mesh,face_mesh): print('MESH',mesh.name,len(mesh.data.vertices),len(mesh.data.polygons))
print('RIG', len(definitions),'MORPHS',len(morphs),'CLIPS',len(CLIPS))
from studio import make_studio, render_studio
make_studio(scene)
bpy.ops.wm.save_as_mainfile(filepath=str(HERE/'finni_rigged.blend'),compress=True)
if '--render' in sys.argv:
    render_studio(scene, HERE)
