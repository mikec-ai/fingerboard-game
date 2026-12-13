"""Turned hunter-watch case. Rebuild from the repository root using
blender -b --factory-startup -t 4 --python art/watch/case.py

Blender +Z becomes +Y in the game. The pendant points to twelve (-Z).
Profiles run anticlockwise in radius/height space, outside to inside.
"""
from math import asin, cos, pi, sin, tau
from pathlib import Path

import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
OUTPUT = Path(__file__).resolve().parents[2] / 'public/watch/case.glb'
X, Y, Z = (Vector(v) for v in ((1, 0, 0), (0, 1, 0), (0, 0, 1)))


class Finish:
    """Each alloy becomes one static mesh with its own PBR finish."""

    def __init__(self, label, hex_color, metallic, roughness):
        self.label = label
        rgb = [c / 255 for c in bytes.fromhex(hex_color)]
        self.color = tuple(c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4
                           for c in rgb) + (1,)
        self.metallic, self.roughness = metallic, roughness
        self.vertices, self.faces, self.smooth = [], [], []

    def row(self, points):
        first = len(self.vertices)
        self.vertices.extend(points)
        return range(first, len(self.vertices))

    def face(self, indices, smooth=False):
        self.faces.append(tuple(indices))
        self.smooth.append(smooth)

    def join(self, a, b, smooth=True):
        for i in range(len(a)):
            self.face((a[i - 1], a[i], b[i], b[i - 1]), smooth)

    def bake(self):
        geo = bpy.data.meshes.new(self.label)
        geo.from_pydata(self.vertices, [], self.faces)
        geo.update()
        geo.polygons.foreach_set('use_smooth', self.smooth)
        mat = bpy.data.materials.new(self.label)
        mat.use_nodes = True
        pins = mat.node_tree.nodes['Principled BSDF'].inputs
        pins['Base Color'].default_value = self.color
        pins['Metallic'].default_value = self.metallic
        pins['Roughness'].default_value = self.roughness
        geo.materials.append(mat)
        bpy.context.collection.objects.link(bpy.data.objects.new(self.label, geo))


gold = Finish('Eighteen carat gold', 'edb261', .88, .235)
polish = Finish('Burnished edges', 'ffda8d', .93, .164)
brass = Finish('Antique brass', 'b77635', .83, .325)
bronze = Finish('Movement plate', '92522f', .78, .39)
blue = Finish('Deep blue lacquer', '102938', .33, .255)
blued = Finish('Tempered steel', '1c4059', .76, .205)
dark = Finish('Oxidized recesses', '271919', .75, .41)
gem = Finish('Sapphire cabochon', '164367', .43, .115)


def turn(finish, profile, n=224, origin=(0, 0, 0), axis=Z, cap=False, relief=None):
    """Sweep a turned profile around a local spindle, optionally milling flutes.

    The optional third coordinate at a station controls the depth of cut.
    """
    center = Vector(origin)
    u = Y if abs(axis.x) > .95 else X
    v = axis.cross(u)
    rays = [u * cos(i*tau/n) + v * sin(i*tau/n) for i in range(n)]
    rings = []
    for r, h, *depth in profile:
        at = center + axis * h
        ring = finish.row(at + direction * (r - (depth[0]*relief(i) if depth else 0))
                          for i, direction in enumerate(rays))
        if rings:
            finish.join(rings[-1], ring)
        rings.append(ring)
    if cap:
        finish.face(reversed(rings[0]))
        finish.face(rings[-1])


def housing():
    # The solid plate spans the entire movement. Keep the top optically flat.
    # Radial texture coordinates are projected on load. Splitting this face
    # into rings keeps lathe marks concentric rather than stretching the outer
    # radius across a single broad polygon.
    wall = bronze.row((17.66*cos(i*tau/224),17.66*sin(i*tau/224),-4.21) for i in range(224))
    rim = bronze.row((17.66*cos(i*tau/224),17.66*sin(i*tau/224),-3.40) for i in range(224))
    bronze.face(reversed(wall))
    bronze.join(wall,rim)
    turn(bronze, [(r,-3.40) for r in (17.66,17,16,15,14,13,12,11,10,8,6,4,2,1)])
    bronze.face(bronze.row((cos(i*tau/224),sin(i*tau/224),-3.40) for i in range(224)))
    turn(gold, [(14.77,-4.25), (17.82,-4.25), (18.27,-4.21), (18.73,-4.09),
                (19.03,-3.91), (19.13,-3.78), (19.14,-3.69)])
    turn(polish, [(19.14,-3.69), (19.12,-3.65), (19.03,-3.59), (18.98,-3.59)])
    turn(dark, [(18.98,-3.59), (18.98,-3.49), (19.10,-3.48)])
    turn(gold, [(19.10,-3.48), (19.29,-3.46), (19.43,-3.38), (19.52,-3.26),
                (19.55,-3.13), (19.53,-3.06), (19.48,-2.99)])
    turn(polish, [(19.48,-2.99), (19.41,-2.95), (19.29,-2.95)])
    turn(brass, [(19.29,-2.95), (19.29,-2.84), (19.40,-2.82)])
    # Enamel case middle. Narrow milling cuts stop just short of the gilt rims.
    flute = lambda i: (0, .12, .96, .96, .12)[i % 5]
    turn(blue, [(19.40,-2.82), (19.465,-2.74,.028), (19.50,-2.63,.135),
                (19.50,-1.82,.135), (19.465,-1.71,.028), (19.40,-1.63)],
         n=5*192, relief=flute)
    turn(brass, [(19.40,-1.63), (19.30,-1.62), (19.30,-1.51)])
    turn(polish, [(19.30,-1.51), (19.45,-1.49), (19.52,-1.43)])
    turn(gold, [(19.52,-1.43), (19.55,-1.34), (19.54,-1.22),
                (19.46,-1.09), (19.34,-1.0), (19.20,-.97)])
    turn(dark, [(19.20,-.97), (19.18,-.90), (19.21,-.87)])
    turn(gold, [(19.21,-.87), (19.33,-.84), (19.39,-.76), (19.39,-.69),
                (19.36,-.59), (19.30,-.48), (19.18,-.35)])
    turn(polish, [(19.18,-.35), (19.134,-.31), (19.102,-.3), (19.079,-.302),
                  (19.06,-.32)])
    # All dial markings are supplied by the runtime. No relief in the text area.
    turn(blue, [(19.06,-.32), (17.45,-.32)])
    turn(polish, [(17.45,-.32), (17.43,-.30), (17.39,-.30), (17.355,-.34), (17.35,-.39)])
    turn(gold, [(17.35,-.39), (17.35,-.57), (17.40,-.72), (17.56,-.86)])
    turn(brass, [(17.56,-.86), (17.56,-1.08), (17.47,-1.15), (17.47,-1.28)])
    turn(polish, [(17.47,-1.28), (17.39,-1.29), (17.36,-1.36), (17.39,-1.42), (17.55,-1.47)])
    turn(bronze, [(17.55,-1.47), (17.55,-3.18), (17.49,-3.30), (17.39,-3.40)])
    turn(brass, [(17.55,-2.96), (17.41,-3.02), (17.36,-3.11), (17.36,-3.22), (17.42,-3.28)])
    # Bottom engine-turned rim and the dust cover's narrow shadow groove.
    turn(brass, [(14.44,-4.21), (14.53,-4.24), (14.77,-4.25)])


def pendant():
    # Axis through the stem and crown, pointing to twelve o'clock.
    def spindle(finish, profile, **kwargs):
        turn(finish, profile, origin=(0, 0, -2.18), axis=Y, **kwargs)

    spindle(gold, [(1.19,19.05), (1.23,19.43), (1.19,19.63), (1.08,19.74),
                   (.91,19.79), (.77,19.91), (.70,20.05), (.71,20.22)], n=64)
    spindle(polish, [(.71,20.22), (.80,20.28), (.82,20.34), (.77,20.41)], n=64)
    spindle(brass, [(.77,20.41), (.67,20.44), (.70,20.50)], n=64)
    spindle(gold, [(.70,20.50), (.80,20.64), (.85,20.84), (.80,21.05),
                   (.68,21.22), (.52,21.26)], n=64)
    spindle(dark, [(.52,21.26), (.46,21.33), (.46,21.51)], n=48)
    spindle(polish, [(.46,21.44), (.81,21.45), (.88,21.51), (.88,21.56)], n=64)
    # An onion-shaped winding crown with 40 separately milled scallops.
    spindle(gold, [(.88,21.56), (1.11,21.69,.065), (1.31,21.91,.14),
                   (1.39,22.20,.17), (1.38,22.39,.17), (1.28,22.59,.13),
                   (1.14,22.75,.086), (.90,22.88,.035), (.73,22.90)],
            n=240, relief=lambda i: (0,.15,.69,1,.69,.15)[i%6])
    spindle(polish, [(.73,22.90), (.71,22.95), (.65,22.99), (.56,22.99), (.51,22.94)], n=52)
    spindle(gem, [(.53,22.94), (.46,23.015), (.32,23.09), (.15,23.13), (.03,23.14)],
            n=52, cap=True)
    bow()


def bow():
    # Hollow oval bow with a relieved inside edge, pivoted between two lugs.
    pivot = Vector((0,20.84,-2.18))
    for sign in (-1, 1):
        def pin(finish, profile, **kwargs):
            turn(finish, profile, n=32, origin=pivot, axis=X*sign, **kwargs)
        pin(gold, [(.42,.53), (.46,.73), (.44,.93), (.31,1.03), (.30,1.46)])
        pin(brass, [(.31,1.03), (.33,1.09), (.33,1.20), (.31,1.23)])
        pin(gold, [(.38,1.21), (.51,1.34), (.56,1.55), (.53,1.76), (.41,1.90), (.28,1.93)])
        pin(polish, [(.28,1.93), (.22,1.99), (.19,1.97)])
        pin(blued, [(.20,1.96), (.16,2.015)], cap=True)
    # Ellipse in a gently tilted plane, with each end set into its pivot boss.
    width, height = 3.49, 2.81
    inset = asin(1.55/width)
    vertical = Y*cos(.15) + Z*sin(.15)
    normal = X.cross(vertical)
    start_height = height*cos(inset)
    previous = None
    for i in range(113):
        t = inset + (tau-2*inset)*i/112
        center = pivot + X*(width*sin(t)) + vertical*(start_height-height*cos(t))
        radial = (X*(sin(t)/width) - vertical*(cos(t)/height)).normalized()
        r = .258 + .067*sin(t*.5)**2
        section = gold.row(center + radial*(r*cos(j*tau/16)) + normal*(.86*r*sin(j*tau/16))
                           for j in range(16))
        if previous:
            gold.join(section, previous)
        previous = section


def hinge():
    # Three interleaving hinge barrels on a soldered foot, with a continuous pin.
    center = Vector((0,-19.37,-1.40))

    def barrel(finish, profile, cap=False):
        turn(finish, profile, n=40, origin=center, axis=X, cap=cap)

    barrel(dark, [(.28,-2.19), (.28,2.19)], cap=True)
    for left, right in [(-2.07,-.87), (-.82,.82), (.87,2.07)]:
        barrel(gold, [(.32,left), (.40,left), (.46,left+.06),
                      (.46,right-.06), (.40,right), (.32,right)], cap=True)
        for x in (left+.135, right-.135):
            barrel(polish, [(.46,x-.04), (.479,x-.016), (.479,x+.016), (.46,x+.04)])
    for sign in (-1,1):
        turn(polish, [(.28,2.065), (.33,2.09), (.34,2.15), (.295,2.22), (.22,2.24)],
             n=32, origin=center, axis=X*sign)
        turn(blued, [(.22,2.21), (.21,2.265), (.14,2.30)], n=32, origin=center, axis=X*sign, cap=True)


housing()
pendant()
hinge()
for finish in (gold, polish, brass, bronze, blue, blued, dark, gem):
    finish.bake()
OUTPUT.parent.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(OUTPUT), export_format='GLB', export_yup=True,
                          export_texcoords=False, export_normals=True, export_materials='EXPORT')
print(f'Exported {OUTPUT} ({OUTPUT.stat().st_size:,} bytes)')
