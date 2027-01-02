import bpy
import math
import os
import sys
from mathutils import Vector

# ECHO EARTH original low-poly game assets: five survivors, infected, boss and city dressing.
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
out_root = args[args.index("--output-dir") + 1] if "--output-dir" in args else "Godot_Project/assets"
os.makedirs(os.path.join(out_root, "characters"), exist_ok=True)
os.makedirs(os.path.join(out_root, "environment"), exist_ok=True)

def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for datablocks in (bpy.data.meshes, bpy.data.curves, bpy.data.armatures, bpy.data.actions, bpy.data.materials):
        for datablock in list(datablocks):
            if datablock.users == 0:
                datablocks.remove(datablock)

def mat(name, color, metallic=0.0, rough=0.8, emission=None):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    bs = m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = (*color, 1)
    bs.inputs["Metallic"].default_value = metallic
    bs.inputs["Roughness"].default_value = rough
    if emission:
        bs.inputs["Emission Color"].default_value = (*emission, 1)
        bs.inputs["Emission Strength"].default_value = 1.8
    return m

def make_armature():
    data = bpy.data.armatures.new("Echo Survivor Skeleton")
    rig = bpy.data.objects.new("EchoRig", data)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bones = {
        "Root": ((0,0,0.0),(0,0,0.95),None),
        "Spine": ((0,0,0.88),(0,0,1.48),"Root"),
        "Head": ((0,0,1.43),(0,0,1.82),"Spine"),
        "UpperArm.L": ((-0.29,0,1.48),(-0.43,0,1.18),"Spine"),
        "Forearm.L": ((-0.43,0,1.18),(-0.40,-0.10,0.98),"UpperArm.L"),
        "UpperArm.R": ((0.29,0,1.48),(0.43,0,1.18),"Spine"),
        "Forearm.R": ((0.43,0,1.18),(0.40,-0.10,0.98),"UpperArm.R"),
        "Thigh.L": ((-0.14,0,0.98),(-0.18,0,0.55),"Root"),
        "Shin.L": ((-0.18,0,0.55),(-0.19,0,0.13),"Thigh.L"),
        "Thigh.R": ((0.14,0,0.98),(0.18,0,0.55),"Root"),
        "Shin.R": ((0.18,0,0.55),(0.19,0,0.13),"Thigh.R"),
    }
    for name, (head, tail, parent) in bones.items():
        b = data.edit_bones.new(name)
        b.head, b.tail = head, tail
        if parent:
            b.parent = data.edit_bones[parent]
            b.use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")
    rig.select_set(False)
    return rig

def piece(rig, name, loc, scale, material, bone, shape="sphere", bevel=0.035):
    if shape == "cube":
        bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    elif shape == "cylinder":
        bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=1, depth=1, location=loc)
    else:
        bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=12, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if shape == "sphere":
        for poly in obj.data.polygons:
            poly.use_smooth = True
    elif shape == "cube" and bevel:
        mod = obj.modifiers.new("Worn rounded edges", "BEVEL")
        mod.width = bevel
        mod.segments = 2
        obj.modifiers.new("Weighted normals", "WEIGHTED_NORMAL")
    obj.data.materials.append(material)
    group = obj.vertex_groups.new(name=bone)
    group.add(list(range(len(obj.data.vertices))), 1.0, "REPLACE")
    deform = obj.modifiers.new("Echo character rig", "ARMATURE")
    deform.object = rig
    return obj

def animate(rig):
    rig.animation_data_create()
    poses = {
        "Idle": (0.035, 0.025, 0.10),
        "Walk": (0.52, 0.35, 0.10),
        "Run": (0.88, 0.62, 0.18),
    }
    for action_name, (leg_swing, arm_swing, torso_sway) in poses.items():
        action = bpy.data.actions.new(action_name)
        rig.animation_data.action = action
        for frame, phase in ((1, 0.0), (7, 1.0), (13, 0.0), (19, -1.0), (25, 0.0)):
            for side, sign in (("L", 1.0), ("R", -1.0)):
                for limb, amount in ((f"Thigh.{side}", leg_swing), (f"UpperArm.{side}", arm_swing), (f"Forearm.{side}", arm_swing * 0.35), (f"Shin.{side}", leg_swing * 0.25)):
                    pb = rig.pose.bones[limb]
                    pb.rotation_mode = "XYZ"
                    pb.rotation_euler.x = phase * amount * sign
                    pb.keyframe_insert(data_path="rotation_euler", frame=frame, group=limb)
            spine = rig.pose.bones["Spine"]
            spine.rotation_mode = "XYZ"
            spine.rotation_euler.y = phase * torso_sway
            spine.keyframe_insert(data_path="rotation_euler", frame=frame, group="Spine")
        for fc in action.fcurves:
            for key in fc.keyframe_points:
                key.interpolation = "LINEAR"
        action.use_fake_user = True
    rig.animation_data.action = bpy.data.actions.get("Idle")

def build_character(filename, label, palette, infected=False, boss=False):
    clear_scene()
    rig = make_armature()
    cloth = mat(label+" cloth", palette[0], 0.05, 0.88)
    armor = mat(label+" armor", palette[1], 0.35, 0.48)
    pants = mat(label+" trousers", palette[2], 0.0, 0.92)
    skin = mat(label+" skin", palette[3], 0.0, 0.9)
    dark = mat(label+" webbing", (0.025,0.032,0.03), 0.18, 0.7)
    metal = mat(label+" metal", (0.12,0.14,0.13), 0.72, 0.34)
    glow = mat(label+" eyes", (0.35,0.025,0.012), 0.1, 0.2, (1.0,0.035,0.005))
    # Core silhouette and layered gear.
    piece(rig,"Torso",(0,0,1.25),(0.57,0.34,0.66),cloth,"Spine")
    piece(rig,"Chest armor",(0,-0.19,1.35),(0.48,0.12,0.42),armor,"Spine","cube")
    piece(rig,"Backpack",(0,0.21,1.34),(0.39,0.22,0.52),dark,"Spine","cube")
    piece(rig,"Belt",(0,-0.01,0.98),(0.55,0.36,0.12),dark,"Spine","cube")
    piece(rig,"Head",(0,0,1.67),(0.29,0.27,0.37),skin,"Head")
    if infected:
        piece(rig,"Torn shoulder",(0.0,-0.2,1.52),(0.50,0.09,0.14),dark,"Spine","cube")
        for x in (-0.075,0.075):
            piece(rig,"Glowing infected eye",(x,-0.135,1.70),(0.055,0.035,0.04),glow,"Head")
        if boss:
            piece(rig,"Boss crown",(0,0,1.91),(0.38,0.31,0.20),armor,"Head")
            for x in (-0.35,0.35):
                piece(rig,"Boss shoulder growth",(x,0,1.43),(0.27,0.31,0.32),armor,"Spine")
    else:
        piece(rig,"Helmet",(0,0,1.86),(0.34,0.31,0.19),armor,"Head")
        piece(rig,"Visor",(0,-0.145,1.68),(0.24,0.045,0.07),dark,"Head","cube")
        piece(rig,"Chest insignia",(0,-0.26,1.42),(0.12,0.035,0.12),metal,"Spine","cube")
        piece(rig,"Rifle receiver",(0.20,-0.30,1.10),(0.12,0.13,0.48),metal,"Forearm.R","cube")
        piece(rig,"Rifle barrel",(0.20,-0.30,1.36),(0.055,0.055,0.36),dark,"Forearm.R","cylinder")
    # Articulated limbs, pads and boots.
    for side, sign in (("L",-1.0),("R",1.0)):
        x=sign*0.17
        piece(rig,"Thigh "+side,(x,0,0.79),(0.29,0.30,0.48),pants,"Thigh."+side)
        piece(rig,"Knee pad "+side,(x,-0.13,0.55),(0.22,0.09,0.18),armor,"Shin."+side,"cube")
        piece(rig,"Shin "+side,(sign*0.19,0,0.34),(0.22,0.24,0.42),pants,"Shin."+side)
        piece(rig,"Boot "+side,(sign*0.19,-0.07,0.10),(0.25,0.39,0.18),dark,"Shin."+side,"cube")
        piece(rig,"Upper arm "+side,(sign*0.37,0,1.39),(0.22,0.25,0.39),cloth,"UpperArm."+side)
        piece(rig,"Shoulder pad "+side,(sign*0.36,0,1.53),(0.29,0.30,0.20),armor,"UpperArm."+side)
        piece(rig,"Forearm "+side,(sign*0.41,-0.05,1.10),(0.18,0.22,0.34),cloth,"Forearm."+side)
        piece(rig,"Glove "+side,(sign*0.40,-0.08,0.91),(0.18,0.20,0.16),dark,"Forearm."+side)
    animate(rig)
    bpy.context.scene.frame_start=1
    bpy.context.scene.frame_end=25
    bpy.context.scene.render.fps=24
    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    for obj in bpy.context.scene.objects:
        if obj.type=="MESH":
            obj.select_set(True)
    bpy.context.view_layer.objects.active=rig
    path=os.path.abspath(os.path.join(out_root,"characters",filename))
    bpy.ops.export_scene.gltf(filepath=path,export_format="GLB",use_selection=True,export_apply=True,export_animations=True,export_animation_mode="ACTIONS",export_frame_range=True)
    print("Exported animated character:",path)

def build_city_props():
    clear_scene()
    concrete=mat("Dusty concrete",(0.24,0.25,0.22),0,0.96)
    rust=mat("Oxidized steel",(0.20,0.095,0.045),0.62,0.82)
    yellow=mat("Faded hazard yellow",(0.68,0.43,0.08),0.15,0.82)
    dark=mat("Blackened rubber",(0.025,0.03,0.028),0.0,0.98)
    glass=mat("Broken blue glass",(0.035,0.12,0.14),0.35,0.22)
    # Reusable street dressing clusters placed around the existing procedural city.
    for idx, (x,z) in enumerate(((-13,-8),(13,8),(-26,24),(26,-24),(-8,42),(8,-42))):
        bpy.ops.mesh.primitive_cube_add(size=1,location=(x,0.42,z))
        b=bpy.context.object; b.name="Concrete road barricade"; b.dimensions=(2.4,0.82,0.55)
        bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); b.data.materials.append(concrete)
        bevel=b.modifiers.new("Chipped edges","BEVEL"); bevel.width=0.09; bevel.segments=2
        for j in range(3):
            bpy.ops.mesh.primitive_cube_add(size=1,location=(x-0.72+j*0.72,0.43,z-0.285))
            stripe=bpy.context.object; stripe.name="Hazard stripe"; stripe.dimensions=(0.32,0.58,0.035)
            bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); stripe.data.materials.append(yellow)
    for idx,(x,z) in enumerate(((-17,17),(17,-17),(-32,-6),(32,6),(0,52),(0,-52))):
        for j in range(5):
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=1,location=(x+(j%3)*0.65,0.15+j*0.025,z+(j//3)*0.7))
            rock=bpy.context.object; rock.name="Broken masonry rubble"; rock.scale=(0.45+j*0.04,0.22,0.35)
            bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); rock.data.materials.append(concrete)
    # Fallen utility pole and damaged street sign.
    bpy.ops.mesh.primitive_cylinder_add(vertices=12,radius=0.10,depth=8,location=(23,0.12,18),rotation=(0,0.12,math.pi/2))
    pole=bpy.context.object; pole.name="Fallen streetlight pole"; pole.data.materials.append(rust)
    bpy.ops.mesh.primitive_cube_add(size=1,location=(-23,1.5,18))
    sign=bpy.context.object; sign.name="Damaged street sign"; sign.dimensions=(1.5,0.85,0.08)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); sign.data.materials.append(rust)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in bpy.context.scene.objects: obj.select_set(True)
    bpy.context.view_layer.objects.active=bpy.context.scene.objects[0]
    path=os.path.abspath(os.path.join(out_root,"environment","echo_city_props.glb"))
    bpy.ops.export_scene.gltf(filepath=path,export_format="GLB",use_selection=True,export_apply=True)
    print("Exported city props:",path)

heroes = [
 ("hero_rookie.glb","Rookie",((0.055,0.16,0.32),(0.10,0.24,0.42),(0.12,0.14,0.17),(0.42,0.27,0.19))),
 ("hero_medic.glb","Medic",((0.34,0.045,0.055),(0.72,0.12,0.12),(0.16,0.14,0.14),(0.48,0.31,0.23))),
 ("hero_scout.glb","Scout",((0.075,0.085,0.09),(0.78,0.48,0.055),(0.12,0.13,0.13),(0.36,0.22,0.16))),
 ("hero_vanguard.glb","Vanguard",((0.20,0.035,0.28),(0.55,0.12,0.78),(0.13,0.12,0.15),(0.48,0.30,0.22))),
 ("hero_engineer.glb","Engineer",((0.10,0.18,0.09),(0.25,0.52,0.12),(0.14,0.16,0.12),(0.44,0.29,0.20))),
]
for filename,label,palette in heroes:
    build_character(filename,label,palette)
build_character("zombie_walker.glb","Infected",((0.12,0.19,0.10),(0.18,0.25,0.12),(0.10,0.12,0.09),(0.31,0.40,0.24)),True,False)
build_character("boss_brute.glb","Mutant Boss",((0.20,0.035,0.025),(0.42,0.08,0.035),(0.10,0.055,0.045),(0.36,0.40,0.23)),True,True)
build_city_props()
