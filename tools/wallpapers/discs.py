# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Wallpaper of matte discs and spheres: blender -b -P discs.py -- out.png width samples
import bpy, math, sys
from mathutils import Vector

arg = sys.argv[sys.argv.index("--") + 1:]
OUTPUT, BREADTH, SAMPLE_COUNT = arg[0], int(arg[1]), int(arg[2])
TINT = arg[3] if len(arg) > 3 else "mint"

# wall, big disc, middle, front, sphere
PALETTES = {
    "mint": ("#b9d9c9", "#5f9f84", "#2f7a5c", "#0f4634", "#eef4ee"),
    "blue": ("#b8d0e4", "#5d8fba", "#2f6596", "#123a5e", "#eef2f6"),
    "purple": ("#cdc6e4", "#8c7fc0", "#5f4f9c", "#332660", "#f3f0f8"),
    "raspberry": ("#e6c5cf", "#c07f94", "#97506a", "#5c2339", "#f8f0f2"),
    "apricot": ("#ebd2ba", "#cf9a6c", "#a9683a", "#66361a", "#faf3ea"),
    "stone": ("#cbd1d5", "#8c979e", "#5d6970", "#2f383d", "#f4f5f5"),
}
P = PALETTES[TINT]


def lin(h):
    k = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    return (*[c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in k], 1)


bpy.ops.wm.read_factory_settings(use_empty=True)
s = bpy.context.scene
s.render.engine = "CYCLES"
try:
    pr = bpy.context.preferences.addons["cycles"].preferences
    pr.compute_device_type = "OPTIX"
    pr.get_devices()
    for d in pr.devices:
        d.use = d.type == "OPTIX"
    s.cycles.device = "GPU"
except Exception as e:
    print("without a graphics card:", e)
s.cycles.samples, s.cycles.use_denoising, s.cycles.max_bounces = SAMPLE_COUNT, True, 8
s.render.resolution_x, s.render.resolution_y = BREADTH, round(BREADTH * 9 / 16)
s.render.filepath, s.render.image_settings.file_format = OUTPUT, "PNG"
s.render.image_settings.color_depth = "16"   # gradients without banding
s.view_settings.view_transform = "Standard"


def material(tint, roughness=0.62):
    m = bpy.data.materials.new(tint)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = lin(tint)
    b.inputs["Roughness"].default_value = roughness
    b.inputs["Specular IOR Level"].default_value = 0.35
    return m


def disc(x, y, z, r, tint, tilt=(0, 0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=512, radius=r, depth=0.62, location=(x, y, z), rotation=(math.radians(90 + tilt[0]), 0, math.radians(tilt[1])))
    o = bpy.context.object
    b = o.modifiers.new("edge", "BEVEL")
    b.width, b.segments, b.limit_method = 0.16, 12, "ANGLE"
    bpy.ops.object.shade_smooth()
    o.modifiers.new("norm", "WEIGHTED_NORMAL")
    o.data.materials.append(material(tint))


disc(4.7, 2.5, -2.3, 4.7, P[1], (-4, 5))
disc(0.9, 0.9, -4.3, 3.2, P[2], (-5, -3))
disc(5.6, -1.2, -3.7, 2.6, P[3], (-6, 4))
bpy.ops.mesh.primitive_uv_sphere_add(segments=256, ring_count=128, radius=0.78, location=(2.7, 0.9, -0.55))
bpy.ops.object.shade_smooth()
bpy.context.object.data.materials.append(material(P[4], 0.5))
bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 3.6, 0), rotation=(math.radians(90), 0, 0))
bpy.context.object.data.materials.append(material(P[0], 0.9))


def light(place, goal, size, strength, tint="#ffffff"):
    d = bpy.data.lights.new("light", "AREA")
    d.shape, d.size, d.size_y, d.energy, d.color = "RECTANGLE", *size, strength, lin(tint)[:3]
    o = bpy.data.objects.new("light", d)
    o.location, o.rotation_euler = place, (Vector(goal) - Vector(place)).to_track_quat("-Z", "Y").to_euler()
    s.collection.objects.link(o)


# Even sun-like main light, weaker area light for a soft gradient on the wall
light((-10, -6.5, 9.5), (2, 1, -1), (4, 4), 750, "#fff6ea")
sl = bpy.data.lights.new("sun", "SUN")
sl.energy, sl.angle, sl.color = 2.5, math.radians(11), lin("#fff6ea")[:3]
so = bpy.data.objects.new("sun", sl)
so.rotation_euler = (Vector((2, 1, -1)) - Vector((-10, -8, 9))).to_track_quat("-Z", "Y").to_euler()
s.collection.objects.link(so)
s.world = bpy.data.worlds.new("world")
s.world.use_nodes = True
s.world.node_tree.nodes["Background"].inputs[0].default_value = lin("#e4eef2")
s.world.node_tree.nodes["Background"].inputs[1].default_value = 0.30
k = bpy.data.cameras.new("camera")
k.lens = 50
ko = bpy.data.objects.new("camera", k)
ko.location, ko.rotation_euler = (0, -17, 0), (math.radians(90), 0, 0)
s.collection.objects.link(ko)
s.camera = ko
bpy.ops.render.render(write_still=True)
