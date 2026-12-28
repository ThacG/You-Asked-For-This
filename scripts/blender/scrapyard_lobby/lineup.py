"""Review render of exported .glb models. Usage: blender -b -P lineup.py -- <models> <out.png> <spacing> <name>..."""
import bpy, sys, math
from mathutils import Vector
d, out, sp, *names = sys.argv[sys.argv.index('--')+1:]; sp = float(sp)
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; n = len(names); cols = math.ceil(n/2) if n > 3 else n
for i, k in enumerate(names):
    old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=f'{d}/{k}.glb'); x = (i % cols - (cols-1)/2)*sp; y = (i//cols)*sp*1.25
    for o in set(bpy.data.objects)-old:
        if o.parent is None: o.location.x += x; o.location.y += y; o.rotation_mode = 'XYZ'; o.location.z += 0
for m in bpy.data.materials:
    b = m.node_tree and m.node_tree.nodes.get('Principled BSDF')
    if b and m.name.startswith('glass'): b.inputs['Alpha'].default_value = .25
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.5, .56, .7, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .8
s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); s.data.energy = 3; s.rotation_euler = (.9, 0, -.6); sc.collection.objects.link(s)
bpy.ops.mesh.primitive_plane_add(size=600); W = cols*sp; H = sp*1.25*(n > 3)
c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(c); t = Vector((0, H*.5, sp*.28)); c.location = (W*.28, -W*.9-10, W*.42+sp*.2); c.rotation_euler = (t-c.location).to_track_quat('-Z', 'Y').to_euler(); c.data.lens = 34; c.data.clip_end = 2000; sc.camera = c
sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x = 1500; sc.render.resolution_y = 950; sc.view_settings.view_transform = 'Standard'; sc.render.filepath = out; bpy.ops.render.render(write_still=True)
