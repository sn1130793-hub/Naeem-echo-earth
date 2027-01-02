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
    # Fine procedural surface breakup: pores, worn fabric grain and roughness variation.
    nodes = m.node_tree.nodes
    links = m.node_tree.links
    noise = nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 34.0
    noise.inputs["Detail"].default_value = 3.5
    noise.inputs["Roughness"].default_value = 0.72
    bump = nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.16
    bump.inputs["Distance"].default_value = 0.018
    links.new(noise.outputs["Fac"], bump.inputs["Height"])
    links.new(bump.outputs["Normal"], bs.inputs["Normal"])
    roughness_map = nodes.new("ShaderNodeMapRange")
    roughness_map.inputs["From Min"].default_value = 0.0
    roughness_map.inputs["From Max"].default_value = 1.0
    roughness_map.inputs["To Min"].default_value = max(0.18, rough)
    roughness_map.inputs["To Max"].default_value = min(1.0, rough + 0.12)
    links.new(noise.outputs["Fac"], roughness_map.inputs["Value"])
    links.new(roughness_map.outputs["Result"], bs.inputs["Roughness"])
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

def animate(rig, infected=False):
    """Author a compact, reusable full-body animation set for the exported GLB."""
    rig.animation_data_create()
    clips = {
        "Idle": {"frames": [(1,0.0),(7,1.0),(13,0.0),(19,-1.0),(25,0.0)], "leg":0.035, "arm":0.055, "sway":0.045, "breath":0.028},
        "Walk": {"frames": [(1,0.0),(7,1.0),(13,0.0),(19,-1.0),(25,0.0)], "leg":0.58, "arm":0.42, "sway":0.095, "breath":0.0},
        "Run": {"frames": [(1,0.0),(7,1.0),(13,0.0),(19,-1.0),(25,0.0)], "leg":1.02, "arm":0.72, "sway":0.16, "breath":0.0},
    }
    # Authored one-shots use anticipation, impact and recovery poses instead
    # of a single exaggerated pose, giving the rig readable action timing.
    clips["Attack"] = {"frames":[(1,0.0),(3,-0.22),(6,1.0),(9,0.62),(13,-0.16),(17,0.0)], "one_shot":"attack"}
    clips["Hit"] = {"frames":[(1,0.0),(3,1.0),(6,0.48),(10,-0.12),(14,0.0)], "one_shot":"hit"}
    clips["Death"] = {"frames":[(1,0.0),(5,0.38),(10,1.0),(22,1.0)], "one_shot":"death"}
    clips["Reload"] = {"frames":[(1,0.0),(6,0.35),(12,1.0),(19,0.72),(27,0.18),(32,0.0)], "one_shot":"reload"}
    for action_name, spec in clips.items():
        action = bpy.data.actions.new(action_name)
        rig.animation_data.action = action
        for frame, phase in spec["frames"]:
            for side, sign in (("L",1.0),("R",-1.0)):
                thigh = rig.pose.bones[f"Thigh.{side}"]
                shin = rig.pose.bones[f"Shin.{side}"]
                upper = rig.pose.bones[f"UpperArm.{side}"]
                fore = rig.pose.bones[f"Forearm.{side}"]
                for pb in (thigh,shin,upper,fore):
                    pb.rotation_mode = "XYZ"
                    pb.rotation_euler = (0.0,0.0,0.0)
                if "one_shot" not in spec:
                    thigh.rotation_euler.x = phase * spec["leg"] * sign
                    # Bend the trailing knee more than the planted knee for a
                    # clearer foot-lift silhouette through the gait cycle.
                    shin.rotation_euler.x = max(0.0, phase * spec["leg"] * sign) * (0.82 if action_name == "Run" else 0.62)
                    upper.rotation_euler.x = -phase * spec["arm"] * sign
                    fore.rotation_euler.x = -phase * spec["arm"] * (0.42 if action_name == "Run" else 0.32)
                    upper.rotation_euler.z = phase * 0.055 * sign
                elif spec["one_shot"] == "attack":
                    upper.rotation_euler.x = -phase * (1.08 if side == "R" else 0.58)
                    fore.rotation_euler.x = -phase * (0.88 if side == "R" else 0.34)
                    upper.rotation_euler.z = phase * (0.16 if side == "R" else -0.12)
                    thigh.rotation_euler.x = -phase * 0.18 * sign
                    shin.rotation_euler.x = max(0.0, phase) * 0.12
                elif spec["one_shot"] == "hit":
                    upper.rotation_euler.x = phase * 0.75 * sign
                    fore.rotation_euler.x = phase * 0.30
                    thigh.rotation_euler.x = -phase * 0.16 * sign
                elif spec["one_shot"] == "death":
                    upper.rotation_euler.x = phase * (1.25 if side == "L" else -0.9)
                    thigh.rotation_euler.x = phase * 0.28 * sign
                    shin.rotation_euler.x = -phase * 0.35
                elif spec["one_shot"] == "reload":
                    upper.rotation_euler.x = -phase * (0.92 if side == "R" else 0.78)
                    upper.rotation_euler.z = phase * (0.24 if side == "R" else -0.22)
                    fore.rotation_euler.x = -phase * (0.92 if side == "R" else 0.62)
                    fore.rotation_euler.z = phase * (0.12 if side == "R" else -0.08)
                for pb in (thigh,shin,upper,fore):
                    pb.keyframe_insert(data_path="rotation_euler",frame=frame,group=pb.name)
            spine = rig.pose.bones["Spine"]
            head = rig.pose.bones["Head"]
            root = rig.pose.bones["Root"]
            for pb in (spine,head,root):
                pb.rotation_mode = "XYZ"
                pb.rotation_euler = (0.0,0.0,0.0)
            kind = spec.get("one_shot","")
            if kind == "attack":
                spine.rotation_euler.x = -phase * 0.30
                spine.rotation_euler.y = phase * 0.12
                head.rotation_euler.x = phase * 0.16
                head.rotation_euler.y = -phase * 0.08
            elif kind == "hit":
                spine.rotation_euler.x = phase * 0.42
                head.rotation_euler.x = -phase * 0.18
            elif kind == "death":
                root.rotation_euler.x = phase * (1.18 if not infected else 1.32)
                spine.rotation_euler.x = phase * 0.28
                head.rotation_euler.x = -phase * 0.25
            elif kind == "reload":
                spine.rotation_euler.x = phase * 0.16
                spine.rotation_euler.y = phase * 0.08
                head.rotation_euler.x = phase * 0.12
                head.rotation_euler.y = -phase * 0.10
            else:
                spine.rotation_euler.y = phase * spec["sway"]
                spine.rotation_euler.x = spec.get("breath",0.0) * (1.0 if phase >= 0 else -1.0)
                head.rotation_euler.z = phase * 0.018
            for pb in (spine,head,root):
                pb.keyframe_insert(data_path="rotation_euler",frame=frame,group=pb.name)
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
        piece(rig,"Helmet side rail L",(-0.29,-0.02,1.77),(0.055,0.20,0.22),metal,"Head","cube")
        piece(rig,"Helmet side rail R",(0.29,-0.02,1.77),(0.055,0.20,0.22),metal,"Head","cube")
        piece(rig,"Visor",(0,-0.255,1.68),(0.24,0.035,0.065),dark,"Head","cube")
        piece(rig,"Chest insignia",(0,-0.26,1.42),(0.12,0.035,0.12),metal,"Spine","cube")
        piece(rig,"Rifle receiver",(0.20,-0.30,1.10),(0.12,0.13,0.48),metal,"Forearm.R","cube")
        piece(rig,"Rifle barrel",(0.20,-0.30,1.36),(0.055,0.055,0.36),dark,"Forearm.R","cylinder")
    # Facial anatomy and readable expressions; every detail is attached to the head bone.
    eye_white = mat(label+" eye whites", (0.72,0.67,0.55), 0.0, 0.28)
    iris = mat(label+" iris", (0.16,0.075,0.035) if not infected else (0.9,0.035,0.008), 0.0, 0.22, (0.5,0.012,0.002) if infected else None)
    pupil = mat(label+" pupils", (0.008,0.006,0.004), 0.0, 0.18)
    mouth = mat(label+" mouth", (0.055,0.012,0.012), 0.0, 0.95)
    teeth = mat(label+" teeth", (0.72,0.62,0.43), 0.0, 0.42)
    for side in (-1.0, 1.0):
        piece(rig,"Ear", (side*0.275,-0.005,1.66),(0.075,0.11,0.15),skin,"Head")
        if infected:
            piece(rig,"Deep eye socket",(side*0.105,-0.226,1.72),(0.12,0.055,0.105),dark,"Head")
            piece(rig,"Infected luminous eye",(side*0.105,-0.272,1.72),(0.052,0.025,0.043),glow,"Head")
        else:
            piece(rig,"Eye socket",(side*0.105,-0.238,1.70),(0.105,0.045,0.075),dark,"Head")
            piece(rig,"Eye",(side*0.105,-0.268,1.70),(0.072,0.028,0.046),eye_white,"Head")
            piece(rig,"Iris",(side*0.105,-0.291,1.70),(0.027,0.014,0.031),iris,"Head")
            piece(rig,"Pupil",(side*0.105,-0.302,1.70),(0.012,0.008,0.019),pupil,"Head")
            piece(rig,"Brow",(side*0.105,-0.265,1.765),(0.12,0.045,0.035),skin,"Head")
    piece(rig,"Nose",(0,-0.278,1.625),(0.085,0.105,0.12),skin,"Head")
    piece(rig,"Jaw",(0,-0.205,1.525),(0.22,0.12,0.12),skin,"Head")
    piece(rig,"Mouth",(0,-0.278,1.555),(0.13,0.025,0.035),mouth,"Head")
    if infected:
        for tooth_x in (-0.055,-0.018,0.022,0.06):
            piece(rig,"Broken infected tooth",(tooth_x,-0.296,1.545),(0.025,0.022,0.045),teeth,"Head")
        for scar_x in (-0.19,0.18):
            piece(rig,"Ragged facial wound",(scar_x,-0.238,1.60),(0.065,0.018,0.025),mouth,"Head")
    else:
        # Layered load-bearing kit, stitching, straps, buckles and utility pouches.
        for side in (-1.0,1.0):
            piece(rig,"Shoulder harness",(side*0.17,-0.255,1.38),(0.075,0.035,0.43),dark,"Spine","cube")
            piece(rig,"Utility pouch",(side*0.22,-0.245,1.03),(0.16,0.10,0.19),dark,"Spine","cube")
            piece(rig,"Pouch clasp",(side*0.22,-0.302,1.04),(0.055,0.018,0.035),metal,"Spine","cube")
        piece(rig,"Chest radio",(0.18,-0.29,1.48),(0.13,0.075,0.17),dark,"Spine","cube")
        piece(rig,"Radio antenna",(0.22,-0.30,1.60),(0.018,0.018,0.16),metal,"Spine","cylinder")
        piece(rig,"Neck gaiter",(0,-0.02,1.53),(0.27,0.27,0.12),cloth,"Spine")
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
        if not infected:
            piece(rig,"Elbow reinforcement "+side,(sign*0.43,-0.13,1.17),(0.20,0.075,0.14),metal,"Forearm."+side,"cube")
            piece(rig,"Boot toe cap "+side,(sign*0.19,-0.265,0.105),(0.19,0.045,0.075),metal,"Shin."+side,"cube")
            piece(rig,"Knee stitching "+side,(sign*0.17,-0.181,0.56),(0.12,0.018,0.018),dark,"Shin."+side,"cube")
    animate(rig, infected)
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
        bpy.ops.mesh.primitive_cube_add(size=1,location=(x,z,0.42))
        b=bpy.context.object; b.name="Concrete road barricade"; b.dimensions=(2.4,0.55,0.82)
        bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); b.data.materials.append(concrete)
        bevel=b.modifiers.new("Chipped edges","BEVEL"); bevel.width=0.09; bevel.segments=2
        for j in range(3):
            bpy.ops.mesh.primitive_cube_add(size=1,location=(x-0.72+j*0.72,z-0.285,0.43))
            stripe=bpy.context.object; stripe.name="Hazard stripe"; stripe.dimensions=(0.32,0.035,0.58)
            bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); stripe.data.materials.append(yellow)
    for idx,(x,z) in enumerate(((-17,17),(17,-17),(-32,-6),(32,6),(0,52),(0,-52))):
        for j in range(5):
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=1,location=(x+(j%3)*0.65,z+(j//3)*0.7,0.15+j*0.025))
            rock=bpy.context.object; rock.name="Broken masonry rubble"; rock.scale=(0.45+j*0.04,0.35,0.22)
            bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); rock.data.materials.append(concrete)
    # Fallen utility pole and damaged street sign.
    bpy.ops.mesh.primitive_cylinder_add(vertices=12,radius=0.10,depth=8,location=(23,18,0.12),rotation=(0,math.pi/2,0))
    pole=bpy.context.object; pole.name="Fallen streetlight pole"; pole.data.materials.append(rust)
    bpy.ops.mesh.primitive_cube_add(size=1,location=(-23,18,1.5))
    sign=bpy.context.object; sign.name="Damaged street sign"; sign.dimensions=(1.5,0.08,0.85)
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
