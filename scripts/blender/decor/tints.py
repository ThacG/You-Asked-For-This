"""Colours and finishes of the decorations, added to the shared tables. Used by Blender and by the bake."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
for folder in ('city', 'gear'):
    if str(HERE.parent / folder) not in sys.path:
        sys.path.append(str(HERE.parent / folder))
import looks  # noqa: E402
import gearpaint  # noqa: E402,F401
import tones  # noqa: E402

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ('dcream', 'F8DDB8', 'cream'), ('dyel', 'F0A218', 'yellow'), ('dyelD', 'E6A02A', 'yellow'), ('dorange', 'E8641E', 'orange'), ('dorangeD', 'C24E16', 'brick'),
    ('dgold', 'C27F26', 'brass'), ('dskin', 'E9AE86', 'tan'), ('dnose', 'D9714E', 'brick'), ('dhair', '5E3020', 'woodD'), ('dsuit', '3B373A', 'charcoal'), ('dwhite', 'F5EFE2', 'snow'),
    ('dred', 'C0241E', 'red'), ('dblack', '1E1C1F', 'ink'), ('dsteel', '6E6863', 'steel'), ('dplinth', '40342E', 'woodD'), ('dpurple', '72287C', 'violet'), ('dcoffee', '4E2817', 'coffee'),
    ('dterra', 'C4602F', 'brick'), ('dsoil', '45291A', 'soil'), ('dleaf', '47801F', 'leafA'), ('dstem', '5C8A2C', 'leafA'), ('dplaster', 'E4B98E', 'tan'),
    ('dwood', '83482A', 'woodM'), ('dwoodL', 'C57A3A', 'woodL'), ('dwoodD', '4B403C', 'woodD'), ('dpaper', 'FADDB0', 'paper'), ('dolive', '6C6638', 'moss'), ('doliveD', '464226', 'moss'),
    ('dfolder', 'F0CD98', 'paper'), ('dcone', '7C4830', 'woodM'), ('dhole', '2A1A12', 'ink')]})
F = looks.Finish
tones.FINISHES.update({
    'dglaze': (F('leather_white', 3, .99, (.1, .25), 0, .1, 'F1EDE5', .1), None),
    'dcoat': (F('blue_metal_plate', 6, .97, (.24, .5), .02, .5, 'D8C6A8', .3), None),
    'dgrain': (F('dark_wood', 6, .88, (.3, .55), 0, .5, 'C48C60', .4), None),
    'dshine': (F('metal_plate_02', 6, .97, (.15, .35), .6, .3, 'F2D890', .2), None),
    'dpaper': (F('white_plaster_02', 3, .96, (.7, .9), 0, .15, 'C9AE7C', .2), None),
    'dclay': (F('sandstone_cracks', 9, .95, (.6, .9), 0, .35, 'E8A478', .3), None),
    'dleafy': (F('leather_white', 4, .99, (.3, .5), 0, .15, 'B8D870', .1), None),
    'dearth': (F('brown_mud', 4, .75, (.7, .95), 0, .6, '', .7), None),
    'dcloth': (F('hessian_230', 2.2, .97, (.6, .9), 0, .15, '8A8488', .3), None)})
tones.add()
KINDS = tuple(k for k in tones.FINISHES if k.startswith('d'))
