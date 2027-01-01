import bpy
import math
import os
import sys
from mathutils import Vector

# Original ECHO EARTH survivor asset. Generated procedurally; no external copyrighted meshes.
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
out = args[args.index("--output") + 1] if "--output" in args else "Godot_Project/assets/characters/echo_survivor.glb"
os.makedirs(os.path.dirname(out), exist_ok=True)

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

def material(name, color, metallic=0.0, roughness=0.78):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    bs = m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = (*color, 1)
    bs.inputs["Metallic"].default_value = metallic
    bs.inputs["Roughness"].default_value = roughness
    return m

olive = material("Weathered olive combat fabric", (0.105, 0.15, 0.115))
dark = material("Charcoal tactical webbing", (0.035, 0.047, 0.043), 0.12)
pants = material("Dusty field trousers", (0.16, 0.18, 0.145))
skin = material("Natural skin", (0.42, 0.26, 0.18))
armor = material("Worn ceramic armor", (0.12, 0.145, 0.13), 0.28)
metal = material("Gunmetal", (0.055, 0.065, 0.06), 0.72, 0.38)
bootmat = material("Black worn leather", (0.045, 0.04, 0.032), 0.05)
lens = material("Smoked visor", (0.018, 0.035, 0.034), 0.55, 0.22)

def finish(obj, name, mat, bevel=0.0):
    obj.name = name
    obj.data.materials.append(mat)
    if bevel and obj.type == "MESH":
        mod = obj.modifiers.new("Soft manufactured edges", "BEVEL")
        mod.width = bevel
        mod.segments = 2
        obj.modifiers.new("Weighted corner normals", "WEIGHTED_NORMAL")
    return obj

def uv(name, loc, scale, mat):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, location=loc)
    o = bpy.context.object
    o.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(o, name, mat)

def capsule(name, a, b, radius, mat):
    mid = (Vector(a) + Vector(b)) / 2
    vec = Vector(b) - Vector(a)
    bpy.ops.mesh.primitive_cylinder_add(vertices=20, radius=radius, depth=vec.length, location=mid)
    o = bpy.context.object
    o.rotation_mode = "QUATERNION"
    o.rotation_quaternion = vec.to_track_quat("Z", "Y")
    finish(o, name, mat, 0.025)
    uv(name + " joint A", a, (radius, radius, radius), mat)
    uv(name + " joint B", b, (radius, radius, radius), mat)
    return o

def box(name, loc, scale, mat, bevel=0.04):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o = bpy.context.object
    o.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(o, name, mat, bevel)

# Model is 1.82 m tall; feet at Z=0. The game scene positions its feet at ground level.
# Boots, legs and articulated-looking knee/shin protection.
for x, side in [(-0.19, "L"), (0.19, "R")]:
    box("Combat boot " + side, (x, -0.075, 0.105), (0.23, 0.39, 0.20), bootmat, 0.055)
    capsule("Lower leg " + side, (x, 0, 0.19), (x, 0, 0.66), 0.105, pants)
    box("Knee pad " + side, (x, -0.105, 0.68), (0.19, 0.10, 0.19), armor, 0.035)
    capsule("Thigh " + side, (x, 0, 0.72), (x * 0.92, 0, 1.12), 0.145, pants)

# Torso, layered carrier, collar and equipment.
uv("Pelvis", (0, 0, 1.10), (0.25, 0.16, 0.20), olive)
uv("Combat jacket torso", (0, 0, 1.39), (0.31, 0.19, 0.39), olive)
box("Armored plate carrier", (0, -0.155, 1.43), (0.48, 0.12, 0.43), armor, 0.07)
box("Chest magazine row", (0, -0.23, 1.34), (0.35, 0.055, 0.13), dark, 0.018)
for x in [-0.12, 0, 0.12]:
    box("Magazine pouch", (x, -0.27, 1.34), (0.075, 0.055, 0.12), olive, 0.012)
box("Utility belt", (0, 0, 1.13), (0.49, 0.34, 0.09), dark, 0.025)
box("Backpack", (0, 0.205, 1.43), (0.39, 0.20, 0.48), dark, 0.07)
box("Backpack top flap", (0, 0.22, 1.68), (0.32, 0.19, 0.08), olive, 0.025)

# Neck, head, helmet and face details.
capsule("Neck", (0, 0, 1.65), (0, 0, 1.73), 0.085, skin)
uv("Head", (0, -0.005, 1.78), (0.135, 0.13, 0.18), skin)
uv("Combat helmet", (0, 0.005, 1.91), (0.16, 0.15, 0.105), olive)
box("Helmet front mount", (0, -0.145, 1.91), (0.07, 0.045, 0.055), dark, 0.01)
box("Eye protection", (0, -0.126, 1.80), (0.22, 0.035, 0.055), lens, 0.018)

# Arms, gloves and shoulder pads.
for x, side in [(-1, "L"), (1, "R")]:
    shoulder = (x * 0.31, 0, 1.59)
    elbow = (x * 0.43, -0.015, 1.34)
    wrist = (x * 0.43, -0.13, 1.16)
    capsule("Upper arm " + side, shoulder, elbow, 0.105, olive)
    uv("Shoulder armor " + side, shoulder, (0.14, 0.14, 0.13), armor)
    capsule("Forearm " + side, elbow, wrist, 0.078, olive)
    uv("Glove " + side, (x * 0.43, -0.14, 1.12), (0.085, 0.075, 0.075), dark)

# Sling and a compact original rifle prop held across the front.
box("Rifle receiver", (0.18, -0.31, 1.13), (0.12, 0.12, 0.43), metal, 0.025)
box("Rifle handguard", (0.18, -0.31, 1.34), (0.10, 0.10, 0.27), dark, 0.018)
capsule("Rifle barrel", (0.18, -0.31, 1.39), (0.18, -0.31, 1.67), 0.022, metal)
box("Rifle stock", (0.18, -0.29, 0.91), (0.10, 0.09, 0.22), dark, 0.025)
box("Rifle magazine", (0.18, -0.26, 1.05), (0.07, 0.07, 0.17), metal, 0.015)
box("Chest radio", (-0.22, -0.23, 1.53), (0.085, 0.055, 0.15), dark, 0.012)

# Origin at the feet for clean placement in the third-person scene.
bpy.ops.object.empty_add(type="PLAIN_AXES", location=(0, 0, 0))
root = bpy.context.object
root.name = "ECHO_EARTH_Survivor_Root"
for obj in list(bpy.context.scene.objects):
    if obj != root:
        world = obj.matrix_world.copy()
        obj.parent = root
        obj.matrix_world = world

bpy.ops.object.select_all(action="DESELECT")
root.select_set(True)
for obj in root.children:
    obj.select_set(True)
bpy.context.view_layer.objects.active = root
bpy.ops.export_scene.gltf(filepath=os.path.abspath(out), export_format="GLB", use_selection=True, export_apply=True)
print("ECHO EARTH survivor GLB exported:", os.path.abspath(out))
