# Модуль: Определение и генерация клипов анимации для модели Finni.
"""Authored pose beats in seconds and Blender world-axis degrees."""
from math import pi, sqrt
from mathutils import Euler, Vector

CLIPS = {}
BEATS = {}

# Функция beat: описывает отдельный шаг генерации или проверки ресурса.
def beat(**values):
    return values

# Функция add: описывает отдельный шаг генерации или проверки ресурса.
def add(name, duration, beats, loop=False, layer='body'):
    CLIPS[name]={'duration':duration,'loop':loop,'layer':layer}
    BEATS[name]=beats

# Функция loop: описывает отдельный шаг генерации или проверки ресурса.
def loop(name,duration,a,b,c,d,layer='body'):
    add(name,duration,[(0,a),(.25,b),(.5,c),(.75,d),(1,a)],True,layer)

# Функция gesture: описывает отдельный шаг генерации или проверки ресурса.
def gesture(name,duration,a,b,c=None,d=None,layer='gesture'):
    marks=[(0,{}),(.17,a),(.38,b)]
    if c is not None:
        marks.append((.58,c))
    if d is not None:
        marks.append((.77,d))
    else:
        marks.append((.76,c if c is not None else b))
    marks.append((1,{}))
    add(name,duration,marks,False,layer)

loop('idle',3.8,beat(chest=0),beat(chest=1.5,head=(1,-1,0),breath=1,tail=2),
     beat(chest=.4,head=(0,.4,-1),breath=.3,tail=1),beat(chest=-.9,head=(-1,1,1),tail=-1))
loop('idle_relaxed',4.4,beat(chest=3,head=(1,0,0)),beat(chest=4,head=(3,1,-3),wing=(3,5),breath=.6),
     beat(chest=3,head=(1,0,-2),tail=1),beat(chest=2,head=(-1,-1,0),tail=-2))
loop('idle_look_around',5.2,{},beat(head=(-3,4,24),look=(7,0),tail=-4),
     beat(head=(1,-3,-18),look=(-7,0),tail=5),beat(head=(5,2,-7),look=(-4,2),wing=(3,1)))
loop('breathing',3.1,{},beat(breath=.5,chest=-.5),beat(breath=1.35,chest=-1.2,head=(-1,0,0)),
     beat(breath=.5,chest=-.5))
add('blink',.3,[(0,{}),(.33,beat(face={'blink_both':1})),(.56,beat(face={'blink_both':.85})),(1,{})],layer='face')
add('double_blink',.48,[(0,{}),(.19,beat(face={'blink_both':1})),(.40,{}),
    (.62,beat(face={'blink_both':1})),(.75,beat(face={'blink_both':.8})),(1,{})],layer='face')
loop('walk',.95,beat(stride=(1,-1),y=.015,head=(1,0,-3)),beat(knee=(19,2),y=.052,roll=4,tail=-5),
     beat(stride=(-1,1),y=.015,head=(1,0,3)),beat(knee=(2,19),y=.052,roll=-4,tail=5),'locomotion')
loop('run',.60,beat(stride=(1.73,-1.45),knee=(7,0),wing=(14,8),chest=11,y=.06),
     beat(knee=(38,0),wing=(17,27),chest=9,y=.17,squash=-.5,crest=8),
     beat(stride=(-1.45,1.73),knee=(0,7),wing=(8,14),chest=11,y=.06),
     beat(knee=(0,38),wing=(27,17),chest=9,y=.17,squash=-.5,crest=-8),'locomotion')
add('jump_start',.33,[(0,{}),(.43,beat(y=-.22,squash=1.1,knee=(25,25),wing=(-13,-13),head=(8,0,0))),
     (1,beat(y=.44,squash=-1,wing=(51,51),knee=(4,4),tail=16))],layer='locomotion')
add('jump_air',.48,[(0,beat(y=.44,squash=-1,wing=(51,51),knee=(4,4),tail=16)),
     (.47,beat(y=.76,knee=(31,27),wing=(66,61),bend=(15,16),head=(-10,0,0),crest=-16)),
     (1,beat(y=.25,knee=(18,18),wing=(35,35),head=(5,0,0),tail=-12))],layer='locomotion')
add('jump_land',.49,[(0,beat(y=.25,knee=(18,18),wing=(35,35),head=(5,0,0),tail=-12)),
     (.32,beat(y=-.24,knee=(31,31),wing=(-9,-9),squash=1.3,crest=20)),(.63,beat(y=.05,squash=-.2)),(1,{})],layer='locomotion')
gesture('hop',.79,beat(y=-.13,knee=(16,16),squash=.8),beat(y=.46,knee=(16,23),wing=(38,32),crest=-13),
        beat(y=.18,wing=(27,30),head=(5,0,0)),beat(y=-.10,knee=(14,14),squash=.8),'locomotion')
for name,s in [('turn_left',-1),('turn_right',1)]:
    add(name,.82,[(0,{}),(.20,beat(yaw=-12*s,head=(0,0,17*s))),
        (.58,beat(yaw=47*s,knee=(19,9) if s<0 else (9,19),y=.06,tail=12*s)),
        (1,beat(yaw=90*s))],layer='locomotion')
sit = beat(y=-.35,chest=-8,knee=(32,32),stride=(.58,.58),wing=(7,7),head=(3,0,0),tail=-12)
asleep = {**sit,'head':(19,9,-8),'wing':(2,21),'face':{'blink_both':.97}}
add('sit',.92,[(0,{}),(.33,beat(y=.04,wing=(17,17),head=(-5,0,0))),(.72,{**sit,'y':-.41}),(1,sit)])
add('stand_up',.94,[(0,sit),(.25,{**sit,'chest':10,'wing':(17,17)}),(.72,beat(y=.057,wing=(24,24),squash=-.4)),(1,{})])
loop('sleep',4.3,asleep,{**asleep,'breath':1.1,'tail':2,'head':(20,10,-8)},asleep,
     {**asleep,'breath':.45,'tail':-1})
add('wake_up',1.62,[(0,asleep),(.25,{**sit,'face':{'squint_left':.7,'squint_right':.7},'head':(7,5,-4)}),
     (.54,beat(y=.04,head=(-19,0,0),wing=(72,70),face={'mouth_open':.65},breath=1)),
     (.74,beat(wing=(29,25),crest=15,head=(-5,0,0))),(1,{})])

gesture('happy',1.32,beat(y=-.035,roll=-5),beat(y=.105,wing=(23,31),head=(-7,6,0),face={'smile':1}),
        beat(wing=(13,20),head=(-1,-6,0),face={'smile':.8}))
gesture('very_happy',1.48,beat(y=-.16,squash=.65),beat(y=.46,wing=(84,82),bend=(10,12),
        face={'excited':.9},crest=-12),beat(wing=(57,66),head=(5,-7,0),face={'smile':.8}),
        beat(y=.17,wing=(43,36),head=(-3,6,0),face={'smile':.7}))
gesture('celebration',1.95,beat(y=-.17,wing=(10,19),squash=.8),
        beat(y=.53,wing=(93,86),bend=(8,15),head=(-13,0,0),face={'excited':1},crest=-15),
        beat(y=.05,roll=-8,wing=(38,66),face={'smile':1},tail=16),
        beat(y=.37,roll=9,wing=(78,98),head=(-10,-9,0),face={'excited':.8}))
gesture('victory',1.78,beat(y=-.14,wing=(1,14),head=(10,0,0)),
        beat(y=.23,wing=(52,94),bend=(19,28),head=(-12,-10,6),tail=10,face={'smile':1}),
        beat(y=.01,wing=(28,98),bend=(12,39),head=(-6,-11,7),face={'smile':1}))
gesture('excited',1.53,beat(y=-.085,wing=(13,10)),
        beat(y=.26,wing=(66,63),bend=(35,34),chest=-6,face={'excited':.95}),
        beat(y=-.065,wing=(27,35),bend=(24,25),crest=11,face={'smile':.9}),
        beat(y=.19,wing=(57,62),head=(-8,0,0),face={'excited':.7}))
gesture('laughing',1.84,beat(chest=9,head=(8,0,0),wing=(6,12)),
        beat(y=.07,chest=-8,head=(-15,0,0),face={'laugh':1},wing=(27,22)),
        beat(y=-.07,chest=13,head=(12,4,0),face={'laugh':.47},wing=(14,18)),
        beat(y=.07,chest=-6,head=(-9,-4,0),face={'laugh':.88},crest=9))
gesture('sad',1.75,beat(head=(4,0,-8)),beat(y=-.09,chest=10,head=(18,5,-12),wing=(-11,-9),face={'sad':1}),
        beat(y=-.08,chest=9,head=(17,-4,-3),tail=-14,face={'sad':.9}))
gesture('disappointed',1.65,beat(head=(-5,1,0)),beat(y=-.15,chest=14,head=(20,-6,0),face={'sad':1,'blink_left':.45}),
        beat(wing=(10,12),head=(12,7,-17),face={'sad':.65}))
gesture('crying',2.3,beat(chest=4,head=(7,0,0),face={'sad':.5}),
        beat(y=-.13,chest=16,head=(18,9,0),wing=(38,45),sweep=(23,20),face={'sad':1,'blink_both':.82}),
        beat(y=-.03,chest=7,head=(4,-8,0),face={'sad':.8,'mouth_open':.5},wing=(27,37)),
        beat(y=-.11,chest=15,head=(13,6,0),wing=(41,44),face={'sad':1,'blink_both':.7}))
gesture('angry',1.37,beat(y=.03,head=(-5,0,0)),beat(y=-.10,chest=19,head=(11,-5,0),wing=(30,31),
        bend=(-14,-13),face={'angry':1},tail=-13),beat(wing=(21,27),head=(9,5,4),face={'angry':.8}))
gesture('surprised',1.11,beat(y=-.05,chest=6),beat(y=.17,chest=-17,head=(-19,0,0),wing=(59,60),
        tail=17,crest=-20,face={'surprised':1}),beat(wing=(38,32),head=(-11,1,0),face={'surprised':.7}))
gesture('scared',1.45,beat(head=(0,5,-13),wing=(5,15)),beat(y=-.15,chest=-14,head=(9,7,-16),
        wing=(43,53),sweep=(29,34),face={'scared':1,'mouth_open':.18}),
        beat(y=-.11,chest=-11,head=(7,-6,-11),wing=(44,53),tail=-17,face={'scared':.76}))
gesture('confused',1.92,beat(head=(-4,-7,0)),beat(roll=5,head=(3,19,10),wing=(32,47),
        bend=(25,44),face={'confused':1}),beat(roll=-3,head=(4,-16,-12),wing=(34,26),face={'confused':.75}))
gesture('thinking',2.08,beat(head=(6,4,0)),beat(head=(-10,-15,-19),wing=(52,4),sweep=(31,0),
        bend=(48,0),face={'squint_left':.6},look=(-8,9)),beat(head=(-8,-14,-15),wing=(47,3),look=(3,7)))
gesture('embarrassed',1.77,beat(y=-.02,head=(2,5,0)),beat(y=-.10,head=(14,11,-25),wing=(10,39),
        sweep=(4,28),face={'smile_left':.6,'squint_right':.55}),beat(head=(12,6,-14),wing=(8,17),face={'smile':.4}))
gesture('proud',1.7,beat(chest=6),beat(y=.045,chest=-13,head=(-12,-6,-8),wing=(21,26),
        bend=(19,21),face={'smile':.97},breath=1.6),beat(chest=-10,head=(-9,4,7),wing=(19,22),face={'smile':.89}))
gesture('bored',2.2,beat(head=(1,-6,0)),beat(y=-.077,head=(8,-13,12),wing=(-7,5),
        face={'sleepy':.65},look=(8,-5)),beat(head=(4,-8,-13),face={'sleepy':.54},look=(-7,-2)))
gesture('tired',2.4,beat(chest=7,head=(9,2,0),face={'sleepy':.7}),
        beat(chest=-8,head=(-20,-4,0),wing=(27,21),face={'mouth_open':.85,'sleepy':.82}),
        beat(y=-.14,chest=14,head=(13,6,0),face={'sleepy':.91},tail=-12))
gesture('curious',1.62,beat(head=(3,3,-4)),beat(chest=12,head=(7,-19,16),wing=(7,27),
        face={'eyes_wide':.81},look=(6,0)),beat(chest=9,head=(5,-13,6),wing=(6,16),face={'eyes_wide':.5}))
gesture('nervous',1.81,beat(roll=-3,head=(5,2,-11)),beat(roll=5,head=(4,7,18),wing=(18,15),
        sweep=(20,21),face={'scared':.42}),beat(roll=-6,head=(6,-7,-17),wing=(20,23),crest=8,face={'scared':.55}),
        beat(roll=4,head=(3,4,11),wing=(13,10),face={'smile_left':.55}))
gesture('frustrated',1.54,beat(chest=10,head=(12,0,0)),
        beat(chest=-7,head=(-15,7,-8),wing=(58,57),face={'angry':.8,'mouth_open':.42}),
        beat(y=-.15,chest=16,head=(10,-6,4),wing=(-5,-8),squash=.6,face={'angry':.8},crest=22))

for suffix,primary in [('',1),('_left',0)]:
    for label,dur,angles in [('wave_hello',1.70,(87,64,93)),('wave_goodbye',2.12,(76,51,80))]:
# Функция one: описывает отдельный шаг генерации или проверки ресурса.
        def one(value):
            return (value,6) if primary==0 else (6,value)
        gesture(label+suffix,dur,beat(wing=one(17),head=(3,0,0)),
                beat(wing=one(angles[0]),bend=one(33),tip=one(23),face={'smile':.7}),
                beat(wing=one(angles[1]),bend=one(49),tip=one(-27),face={'smile':.7}),
                beat(wing=one(angles[2]),bend=one(19),tip=one(31),face={'smile':.65}))
gesture('nod_yes',1.01,beat(head=(-10,0,0)),beat(head=(23,0,0),crest=14),
        beat(head=(-6,0,0),crest=-10),beat(head=(13,0,0),crest=6))
gesture('shake_head_no',1.31,beat(head=(2,0,-12)),beat(head=(2,-5,24),crest=-9),
        beat(head=(2,6,-25),crest=9),beat(head=(2,-3,17),crest=-6))
for direction,wing,look,tilt in [
        ('left',(64,5),(-10,0),(1,4,-23)),('right',(5,64),(10,0),(1,-4,23)),
        ('up',(9,110),(4,10),(-17,-5,15)),('down',(17,-21),(3,-10),(18,3,7))]:
    gesture('point_'+direction,1.6,beat(wing=(13,15),head=(4,0,-tilt[2]*.3)),
            beat(wing=wing,bend=(8,11),tip=(11,10),head=tilt,look=look,face={'smile':.42}),
            beat(wing=wing,head=tilt,look=look,bend=(4,7)))
gesture('explain',2.45,beat(wing=(16,23),head=(2,4,1)),beat(wing=(67,31),sweep=(19,24),
        bend=(17,38),head=(5,9,-13),face={'smile':.69}),
        beat(wing=(22,69),sweep=(13,27),bend=(30,20),head=(-4,-11,13),face={'smile':.65}),
        beat(wing=(46,49),sweep=(27,29),head=(6,0,0),face={'smile':.6}))
loop('talking_idle',1.86,beat(face={'viseme_REST':.3}),beat(head=(4,3,-3),wing=(13,23),face={'viseme_A':.68}),
     beat(head=(-3,0,2),wing=(9,12),face={'viseme_MBP':.7}),
     beat(head=(1,-3,4),wing=(23,11),face={'viseme_O':.58}),'gesture')
loop('talking_happy',1.58,beat(wing=(13,13),face={'smile':.67}),
     beat(head=(-6,6,-6),wing=(36,25),y=.048,face={'viseme_E':.75,'smile':.67}),
     beat(head=(4,0,3),wing=(20,30),face={'viseme_MBP':.75,'smile':.63}),
     beat(head=(-4,-8,7),wing=(27,48),y=.047,face={'viseme_A':.69,'smile':.74}),'gesture')
gesture('listening',2.08,beat(head=(-4,3,0)),beat(head=(6,-14,9),chest=9,face={'eyes_wide':.36},look=(2,1)),
        beat(head=(15,-9,8),chest=7),beat(head=(4,-7,5),chest=4))
gesture('clap',1.52,beat(wing=(51,51),sweep=(16,16)),
        beat(wing=(66,66),sweep=(123,123),bend=(30,30),y=.048,face={'smile':.77}),
        beat(wing=(58,58),sweep=(22,22),bend=(17,17),face={'smile':.7}),
        beat(wing=(68,68),sweep=(129,129),bend=(29,29),y=.068,face={'smile':.83}))
loop('dance',1.72,beat(roll=-10,y=.018,wing=(57,19),head=(-3,10,-8),face={'smile':.75}),
     beat(roll=0,y=.27,wing=(81,82),knee=(25,12),yaw=-13,face={'excited':.62}),
     beat(roll=11,y=.024,wing=(21,65),head=(-3,-10,9),face={'smile':.75}),
     beat(y=.28,wing=(85,85),knee=(12,25),yaw=13,face={'excited':.64}),'gesture')
gesture('shrug',1.43,beat(head=(5,0,0),wing=(3,4)),beat(y=.072,shoulder=(21,23),wing=(54,57),
        bend=(34,30),head=(-6,-10,0),face={'confused':.83}),
        beat(shoulder=(17,18),wing=(47,42),head=(-4,9,0),face={'confused':.75}))
gesture('encourage',1.50,beat(chest=5,head=(4,0,0)),beat(wing=(32,61),sweep=(22,29),
        head=(15,0,1),face={'smile':.9}),beat(wing=(36,52),head=(-5,-9,3),face={'smile':.86}))
gesture('congratulate',1.70,beat(wing=(32,29),head=(4,0,0)),beat(wing=(69,75),sweep=(41,49),
        head=(-8,0,0),y=.18,face={'excited':.74}),beat(wing=(55,55),sweep=(68,68),head=(8,0,1),face={'smile':.88}))
gesture('look_at_user',1.41,beat(head=(1,4,-17),look=(-7,2)),beat(head=(-5,-2,0),
        look=(0,3),face={'eyes_wide':.59}),beat(head=(-2,3,0),face={'smile':.65}))
gesture('tap_reaction',.73,beat(chest=5,y=-.035,face={'blink_both':.76}),
        beat(chest=-12,head=(-13,5,-4),y=.15,wing=(42,35),face={'surprised':.65},crest=-15),
        beat(wing=(21,29),head=(6,-7,7),face={'smile':.56}))
gesture('pet_reaction',1.58,beat(y=-.045,head=(3,-9,0)),beat(y=-.11,head=(-5,17,-6),wing=(11,22),
        face={'sleepy':.78,'smile':.58},crest=9),beat(head=(-3,11,4),face={'smile':.68,'squint_left':.6}))
gesture('reward_received',1.59,beat(chest=9,head=(8,0,0),wing=(12,17)),
        beat(wing=(61,69),sweep=(33,39),face={'surprised':.72},head=(-10,3,0),y=.17),
        beat(wing=(31,35),sweep=(46,44),head=(9,-5,1),face={'smile':1}))
gesture('achievement_unlocked',2.14,beat(y=-.18,wing=(2,14),squash=.95),
        beat(y=.55,wing=(98,102),yaw=-24,knee=(22,15),face={'excited':1}),
        beat(y=.30,wing=(64,92),yaw=34,head=(-9,10,0),face={'smile':1},tail=17),
        beat(y=-.05,wing=(50,69),head=(-12,-7,3),face={'smile':1}))
gesture('lesson_completed',1.90,beat(head=(6,5,0),wing=(12,16)),
        beat(y=.12,wing=(69,74),head=(-9,-6,0),face={'smile':1}),
        beat(chest=18,head=(16,0,0),wing=(34,36),face={'smile':.86}),
        beat(chest=-6,head=(-8,0,0),wing=(25,30),face={'smile':.9}))
gesture('incorrect_answer',1.46,beat(head=(1,3,8),wing=(9,11)),
        beat(head=(13,-8,-17),wing=(18,32),face={'sad':.72}),
        beat(head=(9,6,12),wing=(16,24),face={'confused':.47}))
gesture('correct_answer',1.33,beat(y=-.09,head=(-5,0,0)),beat(y=.29,wing=(59,63),head=(15,0,0),face={'smile':1}),
        beat(y=.035,wing=(26,34),head=(-9,3,0),face={'smile':.83}))
gesture('hug',1.90,beat(wing=(27,28),chest=-5),beat(wing=(77,76),sweep=(26,28),head=(-9,0,0),face={'smile':.9}),
        beat(wing=(60,61),sweep=(105,107),bend=(29,31),chest=9,head=(7,8,0),face={'smile':1}))
gesture('flap',1.22,beat(wing=(68,68),tip=(13,12)),beat(wing=(-15,-15),tip=(-22,-23),y=.17),
        beat(wing=(81,84),tip=(17,20),y=.11),beat(wing=(-10,-9),tip=(-22,-19),y=.13))
gesture('yawn',2.0,beat(head=(4,0,0),face={'sleepy':.65}),beat(head=(-16,0,0),wing=(30,28),
        face={'mouth_open':.93,'squint_left':.63,'squint_right':.63}),
        beat(head=(-10,0,0),wing=(22,18),face={'mouth_open':.77,'sleepy':.59}))

# Функция author actions: описывает отдельный шаг генерации или проверки ресурса.
def author_actions(rig, face, scene):
    keys=face.data.shape_keys
    rotations={b.name:b.bone.matrix_local.to_quaternion() for b in rig.pose.bones if b.bone.use_deform}
# Функция rotate: описывает отдельный шаг генерации или проверки ресурса.
    def rotate(name,x=0,y=0,z=0):
        rest=rotations[name]
        world=Euler(tuple(a*pi/180 for a in (x,y,z)),'XYZ').to_quaternion()
        rig.pose.bones[name].rotation_quaternion=rest.inverted() @ world @ rest
# Функция local scale: описывает отдельный шаг генерации или проверки ресурса.
    def local_scale(name,scale):
        rest=rotations[name]
        local=rest.inverted() @ Vector(scale)
        rig.pose.bones[name].scale=tuple(abs(x) for x in local)
# Функция ground foot: описывает отдельный шаг генерации или проверки ресурса.
    def ground_foot(side):
        thigh, shin, foot = (rig.pose.bones[f'{name}_{side}'] for name in ('Thigh','Shin','Foot'))

# Функция armature pose: описывает отдельный шаг генерации или проверки ресурса.
        def armature_pose(p):
            if p.parent is None:
                return p.bone.matrix_local @ p.matrix_basis
            return armature_pose(p.parent) @ p.parent.bone.matrix_local.inverted() @ p.bone.matrix_local @ p.matrix_basis

# Функция attach: описывает отдельный шаг генерации или проверки ресурса.
        def attach(p, parent_pose):
            return parent_pose @ p.parent.bone.matrix_local.inverted() @ p.bone.matrix_local

        foot_pose=armature_pose(foot)
        ankle=foot_pose.translation
        rest_x=foot.bone.head_local.x
        floor_samples=[(rest_x,-.47,.025),(rest_x,.12,.065),(rest_x,-.15,.016)]
        floor_height=min((foot_pose @ foot.bone.matrix_local.inverted() @ Vector(sample)).z
                         for sample in floor_samples)
        if floor_height >= .013:
            return

        thigh_base=attach(thigh,armature_pose(thigh.parent))
        hip=thigh_base.translation
        target=Vector((ankle.x,ankle.y,.241))
        a,b=thigh.bone.length,shin.bone.length
        horizontal=target-hip
        horizontal.z=0.0
        reach=max(.003,a+b-.003)
        available=sqrt(max(.0,reach*reach-(target.z-hip.z)**2))
        if horizontal.length>available:
            horizontal=horizontal.normalized()*available
            target.x,target.y=hip.x+horizontal.x,hip.y+horizontal.y
        axis=(target-hip).normalized()
        distance=max(.055,min(reach,(target-hip).length))
        heading=armature_pose(rig.pose.bones['Root']).to_quaternion() @ rotations['Root'].inverted()
        forward=heading @ Vector((0,-1,0))
        bend=(forward-axis*axis.dot(forward)).normalized()
        along=(a*a+distance*distance-b*b)/(2*distance)
        knee=hip+axis*along+bend*sqrt(max(0,a*a-along*along))
        local_y=Vector((0,1,0))
        thigh.rotation_quaternion=local_y.rotation_difference(thigh_base.to_quaternion().inverted() @ (knee-hip))
        shin_base=attach(shin,armature_pose(thigh))
        shin.rotation_quaternion=local_y.rotation_difference(shin_base.to_quaternion().inverted() @ (target-shin_base.translation))
        foot_base=attach(foot,armature_pose(shin))
        foot.rotation_quaternion=foot_base.to_quaternion().inverted() @ heading @ rotations[foot.name]

# Функция pose: описывает отдельный шаг генерации или проверки ресурса.
    def pose(v,frame,active_shapes):
        for name in rotations:
            p=rig.pose.bones[name]
            p.location=(0,0,0)
            p.rotation_quaternion=(1,0,0,0)
            p.scale=(1,1,1)
        pelvis=rig.pose.bones['Pelvis']
        pelvis.location=rotations['Pelvis'].inverted() @ Vector((v.get('shift',0),0,v.get('y',0)))
        rotate('Root',z=v.get('yaw',0))
        rotate('Pelvis',y=v.get('roll',0))
        lean=v.get('chest',0)
        rotate('Spine_01',lean*.18)
        rotate('Spine_02',lean*.22)
        rotate('Chest',lean*.60)
        p=v.get('squash',0)
        local_scale('Pelvis',(1+.044*p,1+.044*p,1-.081*p))
        b=v.get('breath',0)
        local_scale('Chest',(1+.022*b,1+.034*b,1+.012*b))
        x,y,z=v.get('head',(0,0,0))
        rotate('Neck_01',x*.18,y*.12,z*.12)
        rotate('Neck_02',x*.12,y*.10,z*.12)
        rotate('Head',x*.70,y*.78,z*.76)
        dx,dy=v.get('look',(0,0))
        for i,(side,sgn) in enumerate((('L',-1),('R',1))):
            rotate('Eye_'+side,dy,0,dx)
            rotate('Shoulder_'+side,y=-sgn*v.get('shoulder',(0,0))[i])
            lift=-sgn*v.get('wing',(0,0))[i]
            sweep=-sgn*v.get('sweep',(0,0))[i]
            bend=-sgn*v.get('bend',(0,0))[i]
            tip=-sgn*v.get('tip',(0,0))[i]
            rotate('Wing_'+side+'_01',0,lift,sweep)
            rotate('Wing_'+side+'_02',-abs(sweep)*.21,bend,sweep*.16)
            rotate('Wing_'+side+'_Tip',0,tip,sweep*.09)
            stride=v.get('stride',(0,0))[i]
            knee=v.get('knee',(0,0))[i]
            rotate('Thigh_'+side,-32*stride-knee*.30)
            rotate('Shin_'+side,knee*.94+max(0,-stride)*23)
            rotate('Foot_'+side,32*stride-knee*.48-max(0,-stride)*11)
            for t in range(1,4):
                rotate(f'Toe_{side}_{t:02}',-max(0,stride)*9+knee*.09)
            ground_foot(side)
        for i in range(1,4):
            rotate(f'Tail_{i:02}',v.get('tail',0)*(.24+i*.12),0,v.get('roll',0)*i*.43)
            rotate(f'Crest_{i:02}',v.get('crest',0)*(.60+i*.16),v.get('tail',0)*i*.17,0)
        for name in rotations:
            p=rig.pose.bones[name]
            p.keyframe_insert('rotation_quaternion',frame=frame,group=name)
            p.keyframe_insert('location',frame=frame,group=name)
            p.keyframe_insert('scale',frame=frame,group=name)
        for name in active_shapes:
            key=keys.key_blocks[name]
            key.value=v.get('face',{}).get(name,0.0)
            key.keyframe_insert('value',frame=frame,group=name)
# Функция stash: описывает отдельный шаг генерации или проверки ресурса.
    def stash(owner,name,action):
        slot=owner.animation_data.action_slot
        owner.animation_data.action=None
        track=owner.animation_data.nla_tracks.new()
        track.name=name
        track.mute=True
        strip=track.strips.new(name,0,action)
        strip.action_slot=slot
        strip.blend_in=0
        strip.blend_out=0
    rig.animation_data_create()
    keys.animation_data_create()
    for name,info in CLIPS.items():
        beats=BEATS[name]
        active_shapes=sorted({shape for _,v in beats for shape in v.get('face',{})})
        action=bpy_action(name)
        rig.animation_data.action=action
        facial=None
        if active_shapes:
            facial=bpy_action(name+' Face')
            keys.animation_data.action=facial
        frames=round(info['duration']*scene.render.fps)
        for at,values in beats:
            pose(values,round(at*frames),active_shapes)
        stash(rig,name,action)
        if facial:
            stash(keys,name,facial)
            for shape in active_shapes:
                keys.key_blocks[shape].value=0
    scene.frame_start=0
    scene.frame_end=150
    scene.frame_set(0)

# Функция bpy action: описывает отдельный шаг генерации или проверки ресурса.
def bpy_action(name):
    import bpy
    return bpy.data.actions.new(name)
