"""Build the editable fingerboard, mobile glTF and Cycles studio scene.

Run from the repository root with Blender 4.3:
  blender -b --factory-startup -t 5 --python art/build_teak_34.py -- /tmp/board-hero.png

Millimeters below are measured from the deck center. Blender Z maps to glTF Y.
The board has an inferred 97 mm length and documented 34 mm width. Its 8.4 mm
wheel diameter and the other unpublished hardware dimensions are estimates.
"""
from math import cos, pi, sin, sqrt
from pathlib import Path
from struct import pack
from tempfile import TemporaryDirectory
import math
import sys
import zlib

import bpy
import numpy as np
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "public" / "boards" / "teak-34"
MILLIMETER = 0.001
LENGTH = 97
WIDTH = 34
HALF_SPAN = 14.3
AXLE_X = 28
AXLE_HEIGHT = -9.8
WHEEL_RADIUS = 4.2
DECK_THICKNESS = 2.25
SEED = 634
RNG = np.random.default_rng(SEED)


def convert(values):
    return tuple(value * MILLIMETER for value in values)


def srgb(hexcode):
    colors = [int(hexcode[index:index + 2], 16) / 255 for index in (0, 2, 4)]
    return tuple(value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4 for value in colors) + (1.0,)


def png_file(path, rgb):
    height, width = rgb.shape[:2]
    rows = b"".join(b"\x00" + row.tobytes() for row in rgb)

    def chunk(tag, content):
        return pack("!I", len(content)) + tag + content + pack("!I", zlib.crc32(tag + content))

    path.write_bytes(
        b"\x89PNG\r\n\x1a\n" +
        chunk(b"IHDR", pack("!2I5B", width, height, 8, 2, 0, 0, 0)) +
        chunk(b"IDAT", zlib.compress(rows, 7)) + chunk(b"IEND", b"")
    )


def make_image(path, data, data_map=False):
    png_file(path, np.ascontiguousarray(data, dtype=np.uint8))
    image = bpy.data.images.load(str(path))
    image.name = path.stem
    if data_map:
        image.colorspace_settings.name = 'Non-Color'
    image.pack()
    image.filepath = f"//{path.name}"
    return image


def grid_noise(x, y, spacing_x, spacing_y):
    values = RNG.random((128, 128)) * 2 - 1
    x = x * spacing_x
    y = y * spacing_y
    i, j = np.floor(x).astype(np.int32), np.floor(y).astype(np.int32)
    a, b = x - i, y - j
    a = a * a * (3 - 2 * a)
    b = b * b * (3 - 2 * b)
    row0 = values[j % 128, i % 128] * (1 - a) + values[j % 128, (i + 1) % 128] * a
    row1 = values[(j + 1) % 128, i % 128] * (1 - a) + values[(j + 1) % 128, (i + 1) % 128] * a
    return row0 * (1 - b) + row1 * b


def maple_image(folder):
    # Figures and capillaries are synthetic. No reference pixels enter the texture.
    x, y = np.meshgrid(np.linspace(0, 1, 1024), np.linspace(0, 1, 384))
    large = grid_noise(x, y, 6.3, 3.8)
    warp = grid_noise(x, y, 5.8, 4.6)
    warped = y + large * 0.12 + warp * 0.055
    figure = grid_noise(x, warped, 12.5, 9.9)
    curl = np.sin((warped + figure * 0.039) * pi * 21 + x * 12)
    fiber = grid_noise(x, warped, 9.2, 67) * 0.9 + grid_noise(x, warped, 28, 126) * 0.38
    hairline = np.sin((warped + figure * 0.012) * pi * 343 + x * 14)
    burl = np.zeros_like(x)
    eyes = np.zeros_like(x)
    for cx, cy in RNG.uniform(0.035, 0.965, (39, 2)):
        size = RNG.uniform(0.021, 0.051)
        dx = (x - cx) / size
        dy = (y - cy) / (size * RNG.uniform(1.25, 2.35))
        radius = np.sqrt(dx * dx + dy * dy)
        envelope = np.exp(-radius * radius * 1.7)
        rings = np.sin((radius + warp * 0.33) * 12.0 + figure * 2.2)
        burl += envelope * (rings * 0.47 + 0.63) * RNG.uniform(-0.7, 0.9)
        if RNG.random() > 0.4:
            eyes += np.exp(-radius * radius * 34.0) * RNG.uniform(0.14, 0.6)
    value = large * 13 + figure * 10 + curl * 6 + fiber * 4.7 + hairline * 1.7 + burl * 38 - eyes * 37
    pore_scatter = RNG.random(x.shape)
    value += np.where(pore_scatter < 0.023, -RNG.random(x.shape) * 13, 0)
    base = np.array([196, 141, 79])
    multiplier = np.array([0.99, 1.32, 1.45])
    colors = np.clip(base + value[..., None] * multiplier, 0, 255)
    return make_image(folder / "Original_figured_maple.png", colors)


def foam_images(folder):
    x, y = np.meshgrid(np.linspace(0, 1, 480), np.linspace(0, 1, 224))
    variation = grid_noise(x, y, 59, 43) * 1.9 + grid_noise(x, y, 121, 113) * 2.8
    cells = RNG.random(x.shape)
    pores = np.where(cells > 0.82, -RNG.random(x.shape) * 14, 0)
    tint = variation + pores + (RNG.random(x.shape) - 0.5) * 7.4
    colors = np.clip(np.array([34, 34, 33]) + tint[..., None], 0, 255)
    dy, dx = np.gradient(tint * 0.12)
    normal = np.stack([-dx, dy, np.ones_like(dx)], axis=-1)
    normal /= np.linalg.norm(normal, axis=-1)[..., None]
    normal = (normal * 0.5 + 0.5) * 255
    return (
        make_image(folder / "Original_open_cell_foam.png", colors),
        make_image(folder / "Original_foam_micro_normal.png", normal, data_map=True),
    )


def material(name, color, metal=0.0, roughness=0.45, coat=0.0, image=None, normal=None):
    result = bpy.data.materials.new(name)
    result.use_nodes = True
    shader = result.node_tree.nodes.get('Principled BSDF')
    shader.inputs['Base Color'].default_value = srgb(color)
    shader.inputs['Metallic'].default_value = metal
    shader.inputs['Roughness'].default_value = roughness
    shader.inputs['Coat Weight'].default_value = coat
    shader.inputs['Coat Roughness'].default_value = 0.25
    result.diffuse_color = srgb(color)
    if image:
        image_node = result.node_tree.nodes.new('ShaderNodeTexImage')
        image_node.image = image
        result.node_tree.links.new(image_node.outputs['Color'], shader.inputs['Base Color'])
    if normal:
        image_node = result.node_tree.nodes.new('ShaderNodeTexImage')
        image_node.image = normal
        bump = result.node_tree.nodes.new('ShaderNodeNormalMap')
        bump.inputs['Strength'].default_value = 0.35
        result.node_tree.links.new(image_node.outputs['Color'], bump.inputs['Color'])
        result.node_tree.links.new(bump.outputs['Normal'], shader.inputs['Normal'])
    return result


def group(name, parent=None, origin=(0, 0, 0)):
    entry = bpy.data.objects.new(name, None)
    ASSEMBLY.objects.link(entry)
    entry.empty_display_type = 'PLAIN_AXES'
    entry.empty_display_size = 0.006
    entry.parent = parent
    entry.location = convert(origin)
    return entry


def mesh(name, vertices, faces, mat, parent, uvs=None, smooth=False):
    data = bpy.data.meshes.new(name)
    data.from_pydata([convert(vertex) for vertex in vertices], [], faces)
    data.update()
    data.materials.append(mat)
    part = bpy.data.objects.new(name, data)
    ASSEMBLY.objects.link(part)
    part.parent = parent
    for face in data.polygons:
        face.use_smooth = smooth
    if uvs:
        uv = data.uv_layers.new(name='UVMap')
        for polygon in data.polygons:
            for loop_index in polygon.loop_indices:
                uv.data[loop_index].uv = uvs[data.loops[loop_index].vertex_index]
    return part


def bevel(obj, mm, steps=2):
    modifier = obj.modifiers.new("Rounded machining edge", 'BEVEL')
    modifier.width = mm * MILLIMETER
    modifier.segments = steps
    modifier.affect = 'EDGES'
    modifier = obj.modifiers.new("Weighted face normals", 'WEIGHTED_NORMAL')
    modifier.keep_sharp = True


def deck_z(x, y):
    # The raised nose is a little longer and higher than the tail.
    start = 28.9 if x > 0 else 30.5
    progress = max(0.0, (abs(x) - start) / (LENGTH / 2 - start))
    kick = (6.7 if x > 0 else 6.0) * progress ** 1.53
    rail_concave = 1.22 * (y / (WIDTH / 2)) ** 2
    return kick + rail_concave * (1 - 0.31 * progress)


def deck_profile(x, length, width):
    radius = 15.8 if x > 0 else 15.2
    zone = max(0.0, (abs(x) - (length / 2 - radius)) / radius)
    return width / 2 * sqrt(max(0.00028, 1.0 - zone * zone))


def deck_faces(parent, grip, top_mat, bottom_mat, ply_materials):
    length = LENGTH - (1.32 if grip else 0.0)
    width = WIDTH - (1.24 if grip else 0.0)
    path = [-cos(pi * index / 62) * length / 2 for index in range(63)]
    across = 15
    skin_y = [2 * index / (across - 1) - 1 for index in range(across)]
    base_top = DECK_THICKNESS / 2
    surface_positions = (base_top + 0.56, base_top + 0.045) if grip else (base_top, -base_top)
    for upper, offset in enumerate(surface_positions):
        vertices, uv, quads = [], [], []
        for x in path:
            half = deck_profile(x, length, width)
            for across_coordinate in skin_y:
                y = half * across_coordinate
                vertices.append((x, y, deck_z(x, y) + offset))
                uv.append((0.5 + x / length, 0.5 + y / width))
        for row in range(len(path) - 1):
            for col in range(across - 1):
                left = row * across + col
                right = left + across
                quad = (left, right, right + 1, left + 1)
                quads.append(quad if not upper else quad[::-1])
        mesh("Foam · die-cut surface" if grip else ("Maple · face veneer" if not upper else "Maple · lacquered underside"),
             vertices, quads, top_mat if not upper else bottom_mat, parent, uv, smooth=True)
        if grip:
            break

    contour = [(x, -deck_profile(x, length, width)) for x in path]
    contour.extend((x, deck_profile(x, length, width)) for x in path[::-1])
    for i, ply in enumerate(ply_materials):
        if grip:
            high, low = surface_positions
        else:
            high = base_top - i * DECK_THICKNESS / 5
            low = high - DECK_THICKNESS / 5

        vertices, uv, quads = [], [], []
        for index, (x, y) in enumerate(contour):
            z = deck_z(x, y)
            vertices.extend([(x, y, z + high), (x, y, z + low)])
            uv.extend([(index / len(contour), 1), (index / len(contour), 0)])
        for index in range(len(contour)):
            a = index * 2
            b = ((index + 1) % len(contour)) * 2
            quads.append((a, a + 1, b + 1, b))
        mesh("Foam · cut edge" if grip else f"Maple · ply {i+1}",
             vertices, quads, ply, parent, uv, smooth=True)


def ring(name, profile, mat, parent, axis='Z', center=(0, 0, 0), segments=24, smooth=True):
    """Lathe a part from (axial position in mm, radius in mm) pairs."""
    vertices, faces = [], []
    for distance, radius in profile:
        for sector in range(segments):
            angle = sector / segments * 2 * pi
            radial = (radius * cos(angle), radius * sin(angle))
            vertex = (radial[0], radial[1], distance) if axis == 'Z' else (radial[0], -distance, radial[1])
            vertices.append(tuple(value + offset for value, offset in zip(vertex, center)))
    for row in range(len(profile) - 1):
        for col in range(segments):
            a = row * segments + col
            b = row * segments + (col + 1) % segments
            c, d = a + segments, b + segments
            faces.append((b, d, c, a))
    return mesh(name, vertices, faces, mat, parent, smooth=smooth)


def cylinder(name, radius, length, mat, holder, center, axis='Z', segments=20, soft=0.0):
    half = length / 2
    edge = min(soft, half * 0.45, radius * 0.3)
    inset = 0.0001
    profile = [
        (-half, inset), (-half, radius - edge), (-half + edge, radius),
        (half - edge, radius), (half, radius - edge), (half, inset),
    ] if edge else [(-half, inset), (-half, radius), (half, radius), (half, inset)]
    return ring(name, profile, mat, holder, axis, center, segments, smooth=segments > 6)


def block(name, size, center, mat, parent, rounded=0.0):
    x, y, z = [dimension / 2 for dimension in size]
    cx, cy, cz = center
    vertices = [(cx + a, cy + b, cz + c) for a, b, c in [
        (-x, -y, -z), (x, -y, -z), (x, y, -z), (-x, y, -z),
        (-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z),
    ]]
    result = mesh(name, vertices, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4),
                                  (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], mat, parent)
    if rounded:
        bevel(result, rounded, 3)
    return result


def fasteners(deck, steel, dark):
    for truck_x in (-AXLE_X, AXLE_X):
        for offset_x in (-3.7, 3.7):
            for y in (-4, 4):
                x = truck_x + offset_x
                z = deck_z(x, y) + 1.67
                cylinder("Countersunk black screw", 0.88, 0.35, dark, deck, (x, y, z),
                         segments=16, soft=0.12)
                groove = block("Phillips recess", (0.75, 0.12, 0.037), (0, 0, 0), steel, deck)
                groove.location = convert((x, y, z + 0.179))
                groove.rotation_euler.z = 0.19 * x
                groove = block("Phillips recess", (0.12, 0.75, 0.037), (0, 0, 0), steel, deck)
                groove.location = convert((x, y, z + 0.179))
                groove.rotation_euler.z = 0.19 * x


def truck(index, x, direction, group_trucks, group_bushings, mats):
    steel, hanger_metal, dark, bubble, insert = mats
    assembly = group(f"Truck_{index}", group_trucks, (x, 0, 0))
    pad = block("Polished baseplate", (11.9, 12.7, 1.25), (0, 0, -1.72), steel, assembly, 0.38)
    pad['finish'] = 'Polished silver'
    # Build the tapered casting and lower rocker as editable shapes.
    steps = [
        [(direction * longitudinal, side * across, height)
         for longitudinal, side in [(-1, -1), (-1, 1), (1, 1), (1, -1)]]
        for across, height in [(4.55, -2.05), (3.0, -4.95)]
    ]
    for row, length in zip(steps, [4.2, 3.2]):
        for index_of_point, point in enumerate(row):
            row[index_of_point] = (point[0] * length + 0.7 * direction, point[1], point[2])
    points = steps[0] + steps[1]
    faces = [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]
    if direction > 0:
        faces = [face[::-1] for face in faces]
    rocker = mesh("Cast pivot saddle", points, faces, steel, assembly)
    bevel(rocker, 0.42, 3)
    axle_profile = [(-15.1, .0001), (-15.1, 0.87), (-11.5, 0.87), (-10.95, 1.33),
                    (-8.6, 1.4), (-4.1, 1.52), (-2.55, 1.95), (-0.35, 2.1),
                    (0.35, 2.1), (2.55, 1.95), (4.1, 1.52), (8.6, 1.4),
                    (10.95, 1.33), (11.5, 0.87), (15.1, 0.87), (15.1, .0001)]
    ring("Brushed axle hanger", axle_profile, hanger_metal, assembly, 'Y', (0, 0, AXLE_HEIGHT), 22)

    for side in (-1, 1):
        cylinder("Exposed stainless steel axle", 0.72, 4.5, steel, assembly,
                 (0, side * 14.3, AXLE_HEIGHT), 'Y', 18, 0.06)
    for side in (-1, 1):
        for dx in (-3.7, 3.7):
            cylinder("Black baseplate hardware", 0.69, 0.65, dark, assembly,
                     (dx, side * 4, -2.54), segments=12, soft=0.1)

    pivot = block("Hanger pivot crown", (5.55, 6.25, 3.7), (direction * 1.1, 0, -8.0),
                  hanger_metal, assembly, 0.85)
    pivot.rotation_euler.y = -direction * 0.09
    bushing_stack = group(f"Bushing_{index}", group_bushings, (x - direction * 3.25, 0, -5.4))
    bushing_stack.rotation_euler.y = direction * math.radians(15)
    cylinder("Kingpin shaft", 0.77, 7.25, steel, bushing_stack, (0, 0, -1.05), segments=16, soft=0.11)
    profile = [(-1.03, 0.78), (-1.03, 1.77), (-0.83, 1.98), (-0.46, 2.09), (0.31, 2.09),
               (0.81, 1.89), (1.03, 1.64), (1.03, 0.78), (-1.03, 0.78)]
    for height, scale in [(0.65, 1.0), (-1.9, 0.86)]:
        scaled = [(axis * scale, radius * scale) for axis, radius in profile]
        ring("61A bubble bushing", scaled, bubble, bushing_stack, center=(0, 0, height), segments=26)
    cylinder("Steel cup washer", 1.81, 0.37, steel, bushing_stack, (0, 0, -3.09),
             segments=26, soft=0.11)
    cylinder("Kingpin hex locknut", 1.46, 1.17, steel, bushing_stack, (0, 0, -3.74),
             segments=6, soft=0.13)
    cylinder("Nylon kingpin insert", 0.89, 0.21, insert, bushing_stack, (0, 0, -4.33),
             segments=16, soft=0.07)


def wheel(label, x, side, wheels, tire, bearing, shield, steel, nylon):
    # The group's exported axes remain aligned with the deck, including local +Z.
    wheel_pivot = group(f"Wheel_{label}", wheels, (x, side * HALF_SPAN, AXLE_HEIGHT))
    wheel_pivot['radius_mm'] = WHEEL_RADIUS
    strip = [
        (-2.25, 1.94), (-2.25, 2.68), (-2.12, 3.21), (-1.89, 3.69), (-1.64, 4.01),
        (-1.31, 4.15), (-1.0, WHEEL_RADIUS), (1.0, WHEEL_RADIUS), (1.39, 4.13),
        (1.76, 3.94), (2.02, 3.61), (2.19, 3.25), (2.23, 2.72), (2.23, 2.31),
        (1.91, 2.24), (1.41, 2.07), (0.44, 1.87), (-2.25, 1.94),
    ]
    # Imitate the actual countersunk outer face on both sides.
    outer = -side
    band = [(axis * outer, radius) for axis, radius in strip]
    if outer < 0:
        band.reverse()
    ring("Lathed wheel · smoke", band, tire, wheel_pivot, 'Y', segments=36)
    center_y = side * 1.35
    cylinder("Bearing race", 2.075, 1.27, bearing, wheel_pivot, (0, center_y, 0), 'Y', 28, 0.10)
    cylinder("Dark bearing shield", 1.76, .105, shield, wheel_pivot, (0, side * 2.04, 0), 'Y', 28, .03)
    cylinder("Stainless inner bearing race", 1.293, 0.40, bearing, wheel_pivot, (0, side * 2.16, 0),
             'Y', 24, .069)
    cylinder("Hex axle locknut", 1.14, 0.78, steel, wheel_pivot, (0, side * 2.49, 0),
             'Y', 6, .13)
    cylinder("Nylon axle insert", .68, .24, nylon, wheel_pivot, (0, side * 2.89, 0), 'Y', 18, .045)
    cylinder("Axle button", .47, .1, bearing, wheel_pivot, (0, side * 2.98, 0), 'Y', 16, .03)


def assembly(folder):
    board = group("Fingerboard")
    board["reference"] = 'Teak Tuning 34 mm PROlific Gen2 "Out of the Woods", TK34COMPLETE0003'
    board["units"] = "meters"
    deck = group("Deck", board)
    grip = group("Grip", board)
    trucks = group("Trucks", board)
    wheels = group("Wheels", board)
    bushings = group("Bushings", board)
    grain = maple_image(folder)
    colors, normals = foam_images(folder)
    face = material("Figured maple · satin lacquer", "d5a36e", roughness=0.31, coat=0.3, image=grain)
    ply_mats = [
        material(f"Maple ply {index + 1}", color, roughness=0.51, coat=0.10)
        for index, color in enumerate(("d3a778", "a57745", "c08e56", "a8794f", "d6a36c"))
    ]
    foam = material("Black open-cell foam", "252525", roughness=0.91, image=colors, normal=normals)
    foam_edge = material("Black foam die-cut edge", "1b1a19", roughness=0.93)
    steel = material("Polished nickel-plated steel", "d7d5cf", metal=0.94, roughness=0.235, coat=0.16)
    hanger = material("Fine-polished silver hanger", "c5c3b9", metal=0.94, roughness=0.29, coat=0.14)
    bearing = material("Ground stainless steel", "b8bec0", metal=0.92, roughness=0.31)
    dark = material("Blackened steel screws", "242a2b", metal=0.76, roughness=0.36)
    nylon = material("Graphite nylon insert", "282727", roughness=0.52)
    shield = material("Warm dark bearing shield", "292622", metal=0.42, roughness=0.36)
    tire = material("Warm smoke lathed plastic", "443a33", roughness=0.38, coat=0.22)
    bubble = material("Pale translucent silicone", "c0c0b4", roughness=0.46, coat=0.15)
    bubble.node_tree.nodes.get('Principled BSDF').inputs['Subsurface Weight'].default_value = 0.07
    deck_faces(deck, False, face, face, ply_mats)
    deck_faces(grip, True, foam, foam, [foam_edge])
    fasteners(deck, steel, dark)
    truck("F", AXLE_X, 1, trucks, bushings, (steel, hanger, dark, bubble, nylon))
    truck("R", -AXLE_X, -1, trucks, bushings, (steel, hanger, dark, bubble, nylon))
    for front, x in (("F", AXLE_X), ("R", -AXLE_X)):
        for side, lateral in ((1, "L"), (-1, "R")):
            wheel(front + lateral, x, side, wheels, tire, bearing, shield, steel, nylon)


def export_web_model():
    """Batch web draw calls while keeping individual source parts editable."""
    source = list(ASSEMBLY.objects)
    originals = {obj: obj.name for obj in source}
    web_collection = bpy.data.collections.new("Temporary glTF bake")
    bpy.context.scene.collection.children.link(web_collection)
    depsgraph = bpy.context.evaluated_depsgraph_get()
    copies = {}
    copy_data = []
    for obj in source:
        obj.name = f"Unbaked · {originals[obj]}"
        obj.select_set(False)

    try:
        for obj in source:
            data = None
            if obj.type == 'MESH':
                data = bpy.data.meshes.new_from_object(
                    obj.evaluated_get(depsgraph), preserve_all_data_layers=True, depsgraph=depsgraph
                )
                copy_data.append(data)
            baked = bpy.data.objects.new(originals[obj], data)
            web_collection.objects.link(baked)
            baked.matrix_basis = obj.matrix_basis.copy()
            for key in obj.keys():
                baked[key] = obj[key]
            copies[obj] = baked
        for obj, baked in copies.items():
            if obj.parent:
                baked.parent = copies[obj.parent]

        bpy.context.view_layer.update()
        for group_obj in [entry for entry in copies.values() if entry.type == 'EMPTY']:
            materials = {}
            for child in group_obj.children:
                if child.type == 'MESH':
                    materials.setdefault(child.data.materials[0], []).append(child)
            for mat, same_material in materials.items():
                if len(same_material) < 2:
                    continue
                active = same_material[0]
                bpy.context.view_layer.objects.active = active
                for part in same_material:
                    part.select_set(True)
                bpy.ops.object.join()
                active.name = f"{group_obj.name} · {mat.name}"
                active.select_set(False)

        for side in ("L", "R"):
            front = web_collection.objects[f"Wheel_F{side}"]
            rear = web_collection.objects[f"Wheel_R{side}"]
            front_materials = {obj.data.materials[0].name: obj.data for obj in front.children}
            for part in rear.children:
                part.data = front_materials[part.data.materials[0].name]

        for baked in web_collection.objects:
            baked.select_set(True)
        bpy.context.view_layer.objects.active = web_collection.objects["Fingerboard"]
        bpy.ops.export_scene.gltf(
            filepath=str(ASSETS / "board.glb"), export_format='GLB',
            use_selection=True, export_yup=True, export_extras=True,
            export_cameras=False, export_lights=False,
        )
    finally:
        for baked in list(web_collection.objects):
            bpy.data.objects.remove(baked, do_unlink=True)
        for data in copy_data:
            if not data.users:
                bpy.data.meshes.remove(data)
        bpy.data.collections.remove(web_collection)
        for obj, old_name in originals.items():
            obj.name = old_name


def aim(node, target):
    node.rotation_euler = (Vector(target) - node.location).to_track_quat('-Z', 'Y').to_euler()


def light(scene, name, location, target, watts, color, dimensions):
    data = bpy.data.lights.new(name, 'AREA')
    data.shape = 'RECTANGLE'
    data.energy = watts
    data.color = color
    data.size, data.size_y = dimensions
    obj = bpy.data.objects.new(name, data)
    scene.collection.objects.link(obj)
    obj.location = location
    aim(obj, target)


def studio_floor(scene):
    floor_mat = material("Studio · honed charcoal slate", "333a38", roughness=0.69)
    texture_nodes = floor_mat.node_tree.nodes
    shader = texture_nodes.get('Principled BSDF')
    links = floor_mat.node_tree.links
    coordinate = texture_nodes.new('ShaderNodeTexCoord')
    texture = texture_nodes.new('ShaderNodeTexNoise')
    texture.inputs['Scale'].default_value = 420
    texture.inputs['Detail'].default_value = 4.2
    texture.inputs['Roughness'].default_value = 0.62
    links.new(coordinate.outputs['Object'], texture.inputs['Vector'])
    bump = texture_nodes.new('ShaderNodeBump')
    bump.inputs['Strength'].default_value = 0.24
    bump.inputs['Distance'].default_value = 0.00017
    links.new(texture.outputs['Fac'], bump.inputs['Height'])
    links.new(bump.outputs['Normal'], shader.inputs['Normal'])
    ramp = texture_nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].position = 0.19
    ramp.color_ramp.elements[0].color = srgb("29312f")
    ramp.color_ramp.elements[1].position = 0.86
    ramp.color_ramp.elements[1].color = srgb("3b4642")
    links.new(texture.outputs['Fac'], ramp.inputs['Fac'])
    links.new(ramp.outputs['Color'], shader.inputs['Base Color'])
    data = bpy.data.meshes.new("Slate floor")
    data.from_pydata([(-2,-2,0), (2,-2,0), (2,2,0), (-2,2,0)], [], [(0,1,2,3)])
    data.materials.append(floor_mat)
    obj = bpy.data.objects.new("Slate floor", data)
    scene.collection.objects.link(obj)


def studio_scene():
    scene = bpy.data.scenes.new("Studio · underside macro")
    scene.unit_settings.system = 'METRIC'

    pose = bpy.data.objects.new("Inverted product pose", None)
    scene.collection.objects.link(pose)
    pose.instance_type = 'COLLECTION'
    pose.instance_collection = ASSEMBLY
    pose.location.z = 0.00863
    pose.rotation_euler = (pi - 0.027, 0.0024, math.radians(10))

    studio_floor(scene)
    camera_data = bpy.data.cameras.new("Macro camera")
    camera_data.lens = 57
    camera_data.clip_start = 0.006
    camera_data.dof.use_dof = True
    camera_data.dof.aperture_fstop = 15
    camera = bpy.data.objects.new("Macro camera", camera_data)
    scene.collection.objects.link(camera)
    camera.location = (-0.066, -0.122, 0.131)
    target = (-0.0008, 0, 0.010)
    aim(camera, target)
    camera_data.dof.focus_distance = (camera.location - Vector(target)).length
    scene.camera = camera

    light(scene, "Key · warm softbox", (-0.032, -0.033, 0.185), (0.003, 0.0, 0.01),
          0.44, (1.0, 0.86, 0.70), (0.13, 0.068))
    light(scene, "Rim · full-height strip", (0.058, 0.042, 0.085), (0, 0.0, 0.01),
          0.40, (0.73, 0.88, 1.0), (0.057, 0.156))
    light(scene, "Fill · matte bounce", (-0.095, 0.016, 0.063), (0, 0, 0.012),
          0.125, (1.0, 0.95, 0.88), (0.093, 0.065))
    light(scene, "Axle edge · strip reflection", (0.017, -0.100, 0.046), (0, 0.003, 0.014),
          0.13, (0.91, 0.98, 1.0), (0.115, 0.021))
    world = bpy.data.worlds.new("Soft studio ambient")
    world.use_nodes = True
    world.node_tree.nodes.get('Background').inputs[0].default_value = (0.30, 0.38, 0.48, 1)
    world.node_tree.nodes.get('Background').inputs[1].default_value = 0.13
    scene.world = world
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 160
    scene.cycles.use_denoising = False
    scene.cycles.max_bounces = 8
    scene.view_settings.view_transform = 'AgX'
    scene.view_settings.look = 'AgX - Medium High Contrast'
    scene.render.resolution_x = 1360
    scene.render.resolution_y = 928
    scene.render.resolution_percentage = 100
    return scene


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
authoring = bpy.context.scene
authoring.name = "Fingerboard · editable assembly"
authoring.unit_settings.system = 'METRIC'
ASSEMBLY = bpy.data.collections.new("Fingerboard assembly")
authoring.collection.children.link(ASSEMBLY)
ASSETS.mkdir(exist_ok=True, parents=True)

with TemporaryDirectory(prefix="fingerboard-textures-") as texture_folder:
    assembly(Path(texture_folder))
    export_web_model()
    hero = studio_scene()
    bpy.context.window.scene = hero
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "art" / "teak-34.blend"))
    if '--' in sys.argv:
        hero.render.image_settings.file_format = 'PNG'
        hero.render.filepath = sys.argv[sys.argv.index('--') + 1]
        bpy.ops.render.render(write_still=True, scene=hero.name)
