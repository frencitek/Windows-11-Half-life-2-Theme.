# Run inside Blender with your own model open (Scripting tab > Open > Run).
# Model: feet on the ground, front facing +Y, walk animation on the timeline.
import bpy, os, mathutils

OUT = os.path.join(os.path.expanduser("~"), "Documents", "Rainmeter", "Skins", "Skitterbud")
# If your Documents folder is in OneDrive, paste the full Skitterbud folder path into OUT.
FRAMES, SIZE = 8, 192

sc = bpy.context.scene
start, end = sc.frame_start, sc.frame_end
steps = [start + int(i * (end - start + 1) / FRAMES) for i in range(FRAMES)]

pts = []
for f in steps:
    sc.frame_set(f)
    dg = bpy.context.evaluated_depsgraph_get()
    for o in sc.objects:
        if o.type == "MESH" and not o.hide_render:
            e = o.evaluated_get(dg)
            pts += [e.matrix_world @ mathutils.Vector(c) for c in e.bound_box]

lo = [min(p[i] for p in pts) for i in range(3)]
hi = [max(p[i] for p in pts) for i in range(3)]
cx, cy = (lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2
width = max(hi[0] - lo[0], hi[1] - lo[1])

cam = bpy.data.cameras.new("TopCam")
cam.type, cam.ortho_scale, cam.clip_end = "ORTHO", width * 1.45, width * 100
co = bpy.data.objects.new("TopCam", cam)
co.location = (cx, cy, hi[2] + width * 3)   # looks straight down
sc.collection.objects.link(co)
sc.camera = co

sun = bpy.data.lights.new("TopSun", "SUN")
sun.energy = 3
so = bpy.data.objects.new("TopSun", sun)
so.rotation_euler = (0.6, -0.5, 0)
sc.collection.objects.link(so)

r = sc.render
r.resolution_x = r.resolution_y = SIZE
r.resolution_percentage = 100
r.film_transparent = True
r.image_settings.file_format = "PNG"
r.image_settings.color_mode = "RGBA"

for i, f in enumerate(steps):
    sc.frame_set(f)
    r.filepath = os.path.join(OUT, f"bug{i}.png")
    bpy.ops.render.render(write_still=True)

bpy.data.objects.remove(co)
bpy.data.objects.remove(so)
print("Done:", OUT)
