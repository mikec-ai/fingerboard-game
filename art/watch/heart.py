"""Cycles reference camera for the chamber. Run with scripts/watch-cycles.mjs.

Requires Blender 4.3 with AgX. All placement coordinates below are in the
game's Y-up space. The glTF importer handles the model's axis conversion.
"""
import argparse
from math import radians
from pathlib import Path
import sys

import bpy
import _cycles
from mathutils import Vector


def point(x, y, z):
    return Vector((x, -z, y))


def place(data, position, target):
    obj = bpy.data.objects.new(data.name, data)
    bpy.context.collection.objects.link(obj)
    obj.location = point(*position)
    obj.rotation_euler = (point(*target) - obj.location).to_track_quat('-Z', 'Y').to_euler()
    return obj


def studio(scene):
    camera = bpy.data.cameras.new('Macro')
    camera.sensor_fit = 'VERTICAL'
    camera.sensor_height = 24
    camera.angle = radians(32)
    camera.dof.use_dof = True
    camera.dof.focus_distance = 4.48
    camera.dof.aperture_fstop = .55
    camera.dof.aperture_blades = 9
    scene.camera = place(camera, (1.02, 1.89, 4.28), (0, .95, 0))

    scene.world = bpy.data.worlds.new('Midnight')
    scene.world.color = (.009, .015, .026)

    def softbox(name, position, dimensions, watts, color, target=(0, 1, 0)):
        lamp = bpy.data.lights.new(name, 'AREA')
        lamp.shape = 'RECTANGLE'
        lamp.size, lamp.size_y = dimensions
        lamp.color, lamp.energy = color, watts
        place(lamp, position, target)

    softbox('Work light', (-1.9, 3.6, 2.5), (2.05, 1.15), 216, (1, .73, .45))
    softbox('Window', (2.5, 2.8, -1.3), (.94, 2.6), 210, (.39, .68, 1))
    softbox('Brass return', (-1.9, .78, -.8), (.22, 1.65), 30, (1, .36, .08))
    softbox('Watch glass', (.96, 1.28, 3.1), (.65, 3.3), 40, (.61, .79, 1))
    softbox('Blue return', (-.62, 2.02, -1.02), (.65, 1.12), 29, (.37, .68, 1), (-.67, .9, 0))
    softbox('Recess', (-1.16, 1, -3.32), (2, 2), 47, (.21, .47, .76), (-1, 1, -6))
    softbox('Setting bounce', (.44, .98, .26), (.2, .1), .42, (1, .09, .025), (.2, .7, .15))
    softbox('Jewel glint', (.21, 1.43, -.45), (.22, .09), 4, (1, .85, .7), (.38, .76, 0))


def ruby(tree, pins):
    # Corundum has a high index and strongly absorbs green light. Tint the
    # long internal paths, preserving neutral reflections off the outside.
    pins['Base Color'].default_value = (1, .76, .89, 1)
    pins['IOR'].default_value = 1.765
    pins['Transmission Weight'].default_value = 1
    pins['Roughness'].default_value = .022
    pins['Emission Color'].default_value = (1, .001, .015, 1)
    pins['Emission Strength'].default_value = .09
    absorption = tree.nodes.new('ShaderNodeVolumeAbsorption')
    absorption.inputs['Color'].default_value = (.99, .01, .34, 1)
    absorption.inputs['Density'].default_value = 11
    tree.links.new(absorption.outputs[0], tree.nodes['Material Output'].inputs['Volume'])


def grain(tree, pins):
    # Use physical spacing across all assemblies, including joined meshes
    # without UVs. Preserve the game's linear vertex colours and normals.
    coordinates = tree.nodes.new('ShaderNodeTexCoord')
    noise = tree.nodes.new('ShaderNodeTexNoise')
    noise.inputs['Scale'].default_value = 98
    noise.inputs['Detail'].default_value = 2.5
    tree.links.new(coordinates.outputs['Object'], noise.inputs['Vector'])
    polish = tree.nodes.new('ShaderNodeMapRange')
    base = pins['Roughness'].default_value
    polish.inputs['To Min'].default_value = base * .48
    polish.inputs['To Max'].default_value = base * 1.58
    tree.links.new(noise.outputs['Fac'], polish.inputs['Value'])
    tree.links.new(polish.outputs['Result'], pins['Roughness'])
    bump = tree.nodes.new('ShaderNodeBump')
    bump.inputs['Strength'].default_value = .18
    bump.inputs['Distance'].default_value = .0014
    tree.links.new(noise.outputs['Fac'], bump.inputs['Height'])
    tree.links.new(bump.outputs[0], pins['Normal'])


def finish():
    for material in bpy.data.materials:
        tree = material.node_tree
        if not tree or not tree.nodes.get('Principled BSDF'):
            continue
        pins = tree.nodes['Principled BSDF'].inputs
        if material.name == 'Corundum':
            ruby(tree, pins)
        elif pins['Metallic'].default_value > .5:
            grain(tree, pins)
        elif pins['Roughness'].default_value > .6:
            pins['Sheen Weight'].default_value = .16


def optics(scene):
    scene.use_nodes = True
    tree = scene.node_tree
    glow = tree.nodes.new('CompositorNodeGlare')
    glow.glare_type = 'FOG_GLOW'
    glow.quality = 'HIGH'
    glow.size = 7
    glow.threshold = 2
    glow.mix = -.71
    tree.links.new(tree.nodes['Render Layers'].outputs['Image'], glow.inputs[0])
    tree.links.new(glow.outputs[0], tree.nodes['Composite'].inputs[0])
    scene.view_settings.view_transform = 'AgX'
    scene.view_settings.look = 'AgX - Medium High Contrast'


def render(scene, args):
    scene.render.engine = 'CYCLES'
    scene.render.resolution_x = args.width
    scene.render.resolution_y = round(args.width * 9 / 16)
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGB'
    scene.render.filepath = str(args.output)
    c = scene.cycles
    c.device = 'CPU'
    c.use_denoising = _cycles.with_openimagedenoise and not args.raw
    if c.use_denoising:
        c.denoiser = 'OPENIMAGEDENOISE'
    elif not args.raw:
        print('Native denoising unavailable. See art/watch/heart/denoise.py for the fallback.')
    c.samples = args.samples
    c.adaptive_threshold = .034
    c.max_bounces = 10
    c.transmission_bounces = 9
    c.glossy_bounces = 4
    c.diffuse_bounces = 2
    c.sample_clamp_indirect = 6
    bpy.ops.render.render(write_still=True)


parser = argparse.ArgumentParser()
parser.add_argument('model', type=Path)
parser.add_argument('output', type=Path)
parser.add_argument('--raw', action='store_true', help='Disable native denoising')
parser.add_argument('--width', type=int, default=1600)
parser.add_argument('--samples', type=int, default=18)
args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(args.model))
scene = bpy.context.scene
studio(scene)
finish()
optics(scene)
render(scene, args)
