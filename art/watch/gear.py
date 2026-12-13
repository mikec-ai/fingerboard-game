"""Pocket-watch pedestal. Run from the repository root with
blender -b --factory-startup -t 4 --python art/watch/gear.py

All dimensions are in game units. Z maps to Three.js Y at glTF export.
The central green and the railway are separate assemblies.
"""

from math import cos, pi, sin, tau, hypot
from pathlib import Path

import bpy


OUTPUT = Path(__file__).resolve().parents[2] / 'public/watch/gear.glb'
TEETH = 40
PITCH = tau / TEETH
TOP = -0.01
bpy.ops.wm.read_factory_settings(use_empty=True)


def linear_rgb(hex_color):
    srgb = [int(hex_color[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in srgb) + (1.0,)


class Finish:
    """Accumulate static details together so each finish exports as one draw."""

    def __init__(self, name, color, metallic, roughness):
        self.name = name
        self.color = linear_rgb(color)
        self.metallic = metallic
        self.roughness = roughness
        self.vertices = []
        self.faces = []
        self.smooth = []

    def ring(self, points):
        first = len(self.vertices)
        self.vertices.extend(points)
        return range(first, len(self.vertices))

    def face(self, indices, smooth=False):
        self.faces.append(tuple(indices))
        self.smooth.append(smooth)

    def bridge(self, a, b, smooth=False):
        for i in range(len(a)):
            self.face((a[i - 1], a[i], b[i], b[i - 1]), smooth)

    def bake(self):
        geometry = bpy.data.meshes.new(self.name)
        geometry.from_pydata(self.vertices, [], self.faces)
        geometry.update()
        geometry.polygons.foreach_set('use_smooth', self.smooth)
        material = bpy.data.materials.new(self.name)
        material.use_nodes = True
        surface = material.node_tree.nodes['Principled BSDF'].inputs
        surface['Base Color'].default_value = self.color
        surface['Metallic'].default_value = self.metallic
        surface['Roughness'].default_value = self.roughness
        geometry.materials.append(material)
        obj = bpy.data.objects.new(self.name, geometry)
        bpy.context.collection.objects.link(obj)


brass = Finish('Crown · satin brass', 'e7a94f', 0.73, 0.33)
gold = Finish('Bright-cut gold', 'ffdb85', 0.82, 0.205)
bronze = Finish('Recessed bronze', 'a4622e', 0.77, 0.39)
blue = Finish('Midnight enamel', '143558', 0.37, 0.205)
shadow = Finish('Blackened steel', '211e24', 0.57, 0.385)
steel = Finish('Blued screw heads', '294d72', 0.77, 0.255)


def polar(angle, radius, z, tangent=0):
    return (cos(angle) * radius - sin(angle) * tangent, sin(angle) * radius + cos(angle) * tangent, z)


def lathe(finish, profile, sides=160, center=(0, 0), cap=False):
    """Bottom to top radial profile, with separate hard faces at machined flats."""
    rings = []
    for radius, z in profile:
        ring = finish.ring((center[0] + radius * cos(tau * i / sides),
                            center[1] + radius * sin(tau * i / sides), z) for i in range(sides))
        if rings:
            finish.bridge(rings[-1], ring, True)
        rings.append(ring)
    if cap:
        finish.face(reversed(rings[0]))
        finish.face(rings[-1])


def gear_outline():
    # The radial shoulder, tip radius and root relief are all cut into the same
    # blank. The tangent offsets keep each tooth face straight across the end.
    half = [(10.9, 0.276), (10.876, 0.33), (10.82, 0.365),
            (10.045, 0.527), (9.947, 0.583), (9.9, 0.666)]
    outline = []
    for tooth in range(TEETH):
        angle = tooth * PITCH
        for r, t in reversed(half):
            outline.append(polar(angle, r, 0, -t)[:2])
        for r, t in half:
            outline.append(polar(angle, r, 0, t)[:2])
    return outline


def offsets(outline):
    # Intersect the inset offset lines on either side of each vertex. This
    # preserves a constant bevel width around the concave roots as well.
    normals = []
    for i, (x, y) in enumerate(outline):
        prev_x, prev_y = outline[i - 1]
        dx, dy = x - prev_x, y - prev_y
        length = hypot(dx, dy)
        normals.append((-dy / length, dx / length))
    for i, (nx, ny) in enumerate(normals):
        mx, my = normals[(i + 1) % len(outline)]
        denominator = 1 + nx * mx + ny * my
        yield ((nx + mx) / denominator, (ny + my) / denominator)


def cut_crown():
    curve = gear_outline()
    inset = list(offsets(curve))
    # The raised rim on the teeth is a pair of narrow polished bevels around
    # a satin wall. Each profile segment owns its normals at the boundary.
    rings = [
        (-0.865, 0.095, bronze),
        (-0.83, 0.029, brass),
        (-0.78, 0.0, gold),
        (-0.148, 0.0, brass),
        (-0.093, 0.012, gold),
        (-0.028, 0.069, gold),
        (TOP, 0.12, brass),
    ]
    previous = None
    for z, depth, finish in rings:
        points = [(x + depth * dx, y + depth * dy, z) for (x, y), (dx, dy) in zip(curve, inset)]
        if previous:
            finish.bridge(finish.ring(previous), finish.ring(points))
        else:
            bronze.face(reversed(bronze.ring(points)))
        previous = points
    # Split the cap into a circular core and forty identical, local sectors.
    # This keeps the triangulator away from an 80-notch concave ngon.
    inner = []
    count = len(curve) // TEETH
    for tooth in range(TEETH):
        angle = (tooth - 0.5) * PITCH
        start = polar(angle, 9.70, TOP)
        end = polar(angle + PITCH, 9.70, TOP)
        left = tooth * count
        right = (tooth + 1) * count
        sector = previous[left:right]
        following = previous[right % len(curve)]
        brass.face(brass.ring([start, *sector, end]))
        brass.face(brass.ring([sector[-1], following, end]))
        inner.append(start)
    brass.face(brass.ring(inner))


def dial_marks():
    # The rail bed is clear between r=8.8 and r=9.5. The outside chapter
    # ring is marked in fifths, with a larger stud at every hour division.
    lathe(bronze, [(9.556, TOP), (9.548, 0.001), (9.525, 0.001), (9.517, TOP)])
    lathe(gold, [(9.61, TOP), (9.599, 0.007), (9.582, 0.007), (9.57, TOP)])
    lathe(gold, [(8.742, TOP), (8.727, 0.014), (8.68, 0.014), (8.665, TOP)])
    for i in range(TEETH * 5):
        angle = i * PITCH / 5
        width, length = (0.036, 0.178) if i % 5 == 0 else (0.016, 0.098)
        bronze.face(bronze.ring(polar(angle, r, -0.003, t) for r, t in [
            (9.643, -width), (9.643 + length, -width),
            (9.643 + length, width), (9.643, width),
        ]))
    for tooth in range(TEETH):
        angle = tooth * PITCH
        center = polar(angle, 10.33, 0)[:2]
        # Each countersink surrounds a blued slotted screw. The decorative
        # polished washer has a rolled edge above the darker shadow line.
        lathe(bronze, [(0.214, TOP), (0.20, 0.004), (0.151, 0.004)], 20, center)
        lathe(gold, [(0.188, 0.004), (0.17, 0.023), (0.146, 0.023), (0.134, 0.004)], 20, center)
        lathe(steel, [(0.143, TOP), (0.143, 0.017), (0.117, 0.039)], 16, center, True)
        slot = angle + (tooth * 0.73) % pi
        points = []
        for x, y in [(-0.116, -0.021), (0.116, -0.021), (0.116, 0.021), (-0.116, 0.021)]:
            dx, dy, z = polar(slot, x, 0.042, y)
            points.append((center[0] + dx, center[1] + dy, z))
        shadow.face(shadow.ring(points))


def enamel_gallery():
    # Stepped case middle. Gaps between the rolled gold mouldings expose a
    # midnight blue enamel band decorated with a repeating diamond pattern.
    lathe(shadow, [(9.43, -1.46), (9.43, -0.82)], cap=True)
    lathe(gold, [(9.45, -0.988), (9.741, -0.97), (9.779, -0.93),
                 (9.779, -0.891), (9.74, -0.868), (9.425, -0.868)])
    lathe(blue, [(9.458, -1.355), (9.61, -1.326), (9.658, -1.273),
                 (9.658, -1.033), (9.61, -0.996), (9.44, -0.986)])
    lathe(brass, [(9.418, -1.447), (9.738, -1.404), (9.787, -1.369),
                  (9.784, -1.342), (9.76, -1.314), (9.46, -1.303)])
    for i in range(TEETH * 2):
        angle = i * PITCH / 2
        size = 0.112 if i % 2 == 0 else 0.061
        diamond = [polar(angle, 9.66, -1.155 + dz, offset)
                   for dz, offset in [(0, -size), (-size, 0), (0, size), (size, 0)]]
        tip = polar(angle, 9.706, -1.155)
        for k in range(4):
            gold.face(gold.ring([diamond[k - 1], diamond[k], tip]))


def undercarriage():
    lathe(blue, [(8.32, -1.74), (8.91, -1.66), (9.016, -1.567), (9.016, -1.44)], cap=True)
    lathe(gold, [(8.48, -1.77), (9.045, -1.695), (9.11, -1.65),
                 (9.11, -1.606), (9.058, -1.575), (8.929, -1.575)])
    # Coin-edge knurling under the enamel gallery.
    for i in range(TEETH * 4):
        angle = i * PITCH / 4
        points = [(8.981, -0.105), (9.068, -0.075), (9.068, 0.075), (8.981, 0.105)]
        a = brass.ring(polar(angle, r, -1.595, t) for r, t in points)
        b = brass.ring(polar(angle, r, -1.432, t) for r, t in points)
        brass.bridge(a, b)
    lathe(bronze, [(7.32, -2.03), (7.964, -1.95), (8.12, -1.864), (8.12, -1.646)], cap=True)
    lathe(gold, [(7.897, -1.977), (8.13, -1.922), (8.163, -1.856), (8.106, -1.845)])
    lathe(blue, [(7.546, -2.016), (7.306, -2.054), (7.0, -2.038), (7.0, -1.974)])


cut_crown()
dial_marks()
enamel_gallery()
undercarriage()
for material in [brass, gold, bronze, blue, shadow, steel]:
    material.bake()
OUTPUT.parent.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(OUTPUT), export_format='GLB', export_yup=True,
                          export_texcoords=False, export_normals=True, export_materials='EXPORT')
print(f'Exported {OUTPUT} ({OUTPUT.stat().st_size:,} bytes)')
