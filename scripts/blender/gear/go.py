"""python scripts/blender/gear/go.py [names] [--build|--bake|--look|--quick|--audit|--check]

Builds, bakes and shows the models of the gear (set GearPieces). Without a flag it builds, bakes and looks. --quick shows them without the bake.
Hand pieces are modelled five times as large. FIT makes the baked ones as large as they are in the game, puts their origin where the
hand holds them, and turns what has a direction so that it looks to -Z, the way CFrame.lookAt does. The ones in models/ stay large."""
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
PLACE = 'Gear'
sys.path[:0] = [str(HERE), str(HERE.parent / 'city'), str(ROOT / 'scripts/materials'), str(ROOT / 'scripts/quality')]
import numpy as np  # noqa: E402
import bake, gate, surface  # noqa: E401,E402
OUT = gate.LOCAL / 'CapsuleRun' / PLACE                              # in the main folder, also from a worktree
import gearpaint as P  # noqa: E402
sys.path.append(str(HERE.parent / 'farm'))
exe = 'C:/Program Files/Blender Foundation/Blender 5.2/blender.exe'
os.environ.update(BLENDER=exe, PYTHONDONTWRITEBYTECODE='1')
BOOK = json.loads((HERE / 'sheet.json').read_text())
# how many times too large, where the hand or the chain holds it (x, y, z in the large model), and whether it is turned: 'nose' -y looks to -Z, 'down' -z looks to -Z
FIT = {'GearStampGiant': (1, (0, 0, 0), None), 'GearStampHand': (5, (0, 0, 4.4), None), 'GearWrapRoll': (5, (0, 0, 2.1), None), 'GearWrapWorn': (2, (0, 0, 4.9), None),
       'GearStapler': (5, (0, .6, 9.0), 'nose'), 'GearHook': (5, (0, 0, 5.72), 'down'), 'GearClip': (5, (0, 0, 2.405), 'down'), 'GearCard': (5, (0, .07, .5), None), 'GearClock': (5, (0, .05, 1.4), None),
       'GearGlueBottle': (5, (0, 0, 2.9), None), 'GearGluePuddle': (1, (0, 0, 0), None), 'GearGlueDry': (1, (0, 0, 0), None), 'GearGlueCrown': (1, (0, 0, 0), None), 'GearGlueBlob': (1, (0, 0, 0), 'nose'), 'GearGlueLump': (1, (0, 0, 0), None),
       **{'GearGlue' + n: (1, (0, 0, 0), 'nose' if n in ('String', 'Torn', 'Mound') else None) for n in ('Mound', 'Blot', 'Core', 'Gleam', 'GleamB', 'Bubble', 'BubbleGleam', 'Note', 'String', 'Torn')},
       'GearPaperStack': (5, (0, -1.2, .8), None), **{'GearPaper' + n: (1, (0, 0, 0), 'nose' if n in ('Bird', 'Sheet') else None) for n in ('Bird', 'Sheet', 'Core', 'Coat', 'Flock', 'Dust', 'Litter')},
       'GearFan': (2, (0, 0, 0), 'nose'), 'GearFanBlades': (2, (0, 0, 0), 'nose'), 'GearFanHand': (6, (0, .2, 3.6), 'nose'), 'GearFanBurst': (1, (0, 0, 0), 'nose'), 'GearFanCurl': (1, (0, 0, 0), 'nose'),
       'GearSwapCards': (5, (.3, 0, -2.6), None), 'GearSwapTwist': (1, (0, 0, 0), 'nose'), 'GearSwapFigure': (1, (0, 0, 0), None), 'GearSwapRag': (1, (0, 0, 0), None),
       'GearBossPack': (5, (0, 0, .9), None), **{'GearBoss' + n: (1, (0, 0, 0), 'nose') for n in ('Body', 'Head', 'Arm', 'Tie', 'Tape', 'Plug', 'Rag', 'Moustache', 'Limp')},
       'GearOpenerBlade': (4, (0, .9, 0), 'nose'), 'GearOpenerSheath': (4, (0, .9, 0), 'nose'), 'GearOpenerCrescent': (1, (0, 0, 0), 'nose'), 'GearOpenerEdge': (1, (0, 0, 0), 'nose'), 'GearOpenerLetter': (2, (0, 0, 0), 'nose'),
       **{'GearSlide' + n: (1, (0, 0, 0), 'nose') for n in ('Segment', 'End', 'Flat', 'Roll')}, 'GearSlideCase': (5, (0, 0, 4.2), 'nose'), 'GearSlideBox': (1.6, (0, 0, 0), 'nose'), 'GearSlideLid': (1.6, (0, 1.65, 2.33), 'nose'),
       **{'GearDoors' + n: (1, (0, 0, 0), 'nose') for n in ('Foot', 'Canopy', 'Side', 'Pane', 'Wings', 'Seam', 'Whirl', 'Rubble')}, 'GearDoorsHub': (3, (0, 0, 0), 'nose'), 'GearDoorsPack': (5, (0, 0, 1.2), 'nose'), 'GearDoorsShoe': (3, (0, 0, -.47), 'nose'),
       **{'GearLunch' + n: (1, (0, 0, 0), 'nose') for n in ('Dial', 'Long', 'Short', 'WheelA', 'WheelB', 'GlassA', 'GlassB', 'GlassC', 'GlassD', 'FloorA', 'FloorB', 'FloorC', 'Figures', 'Sweep', 'Wall', 'Hoop', 'PaneA', 'PaneB', 'PaneC', 'Leads', 'Crown', 'Clods', 'Bolt', 'Star', 'Step')},
       **{n: (1, (0, 0, 0), 'nose') for n in ('GearShockSlabA', 'GearShockSlabB', 'GearShockSlabC', 'GearShockSlabD', 'GearShockStones', 'GearShockPuffsA', 'GearShockPuffsB', 'GearShockRays', 'GearShockWind', 'GearSpaceSign', 'GearShakeNose', 'GearShakeStreaks', 'GearShakeTrough', 'GearShakeCloud', 'GearShakeRag')}, 'GearShakeCuff': (5, (0, 0, 0), 'nose'),
       **{'GearLift' + n: (1, (0, 0, 0), 'nose') for n in ('Deck', 'Frame', 'Arrow', 'ArmA', 'ArmB', 'Gate', 'Cabin', 'Lamp', 'Cable', 'Button')},
       **{'GearNote' + n: (1, (0, 0, 0), 'nose') for n in ('', 'Streak', 'Leaf', 'Top', 'Legs')}, 'GearNotePad': (5, (0, 0, .9), None), **{'GearUndo' + n: (1, (0, 0, 0), None) for n in ('KeyA', 'KeyB', 'RunA', 'RunB', 'Fall', 'Stand', 'Dots', 'Ball', 'Board')}, 'GearUndoKeys': (5, (0, 0, .7), None),
       **{'GearDrill' + n: (1, (0, 0, 0), 'nose') for n in ('Bell', 'Hammer', 'Strap', 'Pipe', 'Knee', 'Head', 'Umbrella', 'Man', 'Arc', 'Puddle')}, 'GearDrillHandbell': (5, (0, 0, -1.5), None), **{'GearHits' + n: (1, (0, 0, 0), 'nose') for n in ('Stroke', 'Torn', 'Edge', 'Drop', 'Receipt', 'ManA', 'ManB', 'ManC', 'ManD')}, **{'GearHits' + n: (5, (0, 0, 0), 'nose') for n in ('Pen', 'Cap')},
       **{'GearPromotion' + n: (1, (0, 0, 0), 'nose') for n in ('Badge', 'Tie', 'Tip', 'Knot', 'CloudA', 'CloudB', 'Button', 'Letter')},
       **{'GearNotice' + n: (1, (0, 0, 0), 'nose') for n in ('Board', 'Clock', 'Hand', 'Box', 'Mug')},
       **{'GearClause' + n: (1, (0, 0, 0), 'nose') for n in ('WingArmR', 'WingArmL', 'WingHandR', 'WingHandL', 'TrimArmR', 'TrimArmL', 'TrimHandR', 'TrimHandL', 'Seal', 'Band', 'Ring', 'Pen', 'Worn')},
       **{'GearDeadline' + n: (1, (0, 0, 0), 'nose') for n in ('Ball', 'Ink', 'Vein', 'Core', 'InkMouth', 'VeinMouth', 'CoreMouth', 'SheetA', 'SheetB', 'Scrap', 'Corner', 'Ember')},
       **{'GearStaff' + n: (1, (0, 0, 0), 'nose') for n in ('Frame', 'Leaf', 'Handle', 'Lamp', 'Lens')},
       **{'GearScroll' + n: (1, (0, 0, 0), 'nose' if n in ('Shadow', 'Page') else None) for n in ('BandA', 'BandB', 'Roller', 'Sign', 'Ticks', 'Seal', 'Staple', 'Page', 'Shadow', 'Crack', 'Streaks')},
       **{'GearMagnet' + n: (1, (0, 0, 0), 'nose' if n == 'Tail' else None) for n in ('', 'Arch', 'Lobe', 'Furrow', 'Tuft', 'Tail', 'Spoon', 'Fork', 'Pan', 'Can')}, 'GearEspressoCup': (5, (0, 0, 2.6), None), **{'GearEspresso' + n: (1, (0, 0, 0), 'nose') for n in ('Wave', 'Crown', 'Drop', 'Wheel', 'Eye', 'Bean')},
       **{'GearMeet' + n: (1, (0, 0, 0), 'nose') for n in ('Row', 'Crust', 'Mud', 'FlowerA', 'FlowerB', 'Hole', 'Floe', 'Drop')}, 'GearLunchWatch': (5, (0, 0, 0), 'nose'), 'GearLunchSandwich': (5, (0, -.9, 0), 'nose')}
TURN = {None: np.eye(3), 'nose': np.diag([-1., 1, -1]), 'down': np.array([[1., 0, 0], [0, 0, -1], [0, 1, 0]])}      # rows give x, y, z of Roblox
bake.LOCAL = gate.LOCAL
original = surface.paint
local_blender = bake.blender


def blender(tmp, review=False, cpu=False):
    old = bake.LOCAL
    try:
        bake.LOCAL = OUT
        return local_blender(tmp, review, cpu)
    finally:
        bake.LOCAL = old


bake.blender = blender


def paint(model, baked, out):
    """The bake, and then the brush."""
    y, x = original(model, baked, out)
    px, py, ids, w = surface.pixels(model)
    keen, high = corners(model)
    centre = np.array(model.meta['parts']['Body']['centre'])
    k = 5 / FIT[model.name][0]                                           # noise as fine as on the hand pieces
    k = {1: .42, 2: .8}.get(FIT[model.name][0], 1.)
    full = lambda v: np.column_stack([v[:, 0], -v[:, 2], v[:, 1]])        # from the axes of Roblox to those of the model
    labels = np.array([a for a, _ in model.labels])[ids]
    kinds = np.array([b for _, b in model.labels])[ids]
    at = {}
    for key in sorted(set(zip(labels, kinds))):
        pick = np.flatnonzero((labels == key[0]) & (kinds == key[1]))
        for begin in range(0, len(pick), 200000):
            i = pick[begin:begin + 200000]
            tri = ids[i]
            put = lambda a: np.einsum('ij,ijk->ik', w[i], a[tri].astype('f'))
            n = put(model.normals)
            c = {'c': out[y[i], x[i], :3].astype('f'), 'p': full(put(model.points) + centre).astype('f'), 'key': key[0],
                 'n': full(n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-6)).astype('f'),
                 'edge': (keen[tri] * np.clip(1 - w[i] * high[tri] / (.2 if FIT[model.name][0] > 1 else .5), 0, 1)).max(1)}
            kind = key[1]
            if kind == 'lacquer':
                marks = {'GearStampGiant': ((-28, 14.6, 34, 1.5, 1), (152, 15.6, 42, 1.3, 1), (62, 17.6, 22, 1.3, .9), (-100, 16.6, 20, 1.0, .9), (20, 8.0, 50, .55, .9), (175, 8.1, 60, .5, .9), (-120, 8.3, 30, .5, .8), (-22, 11.3, 42, .45, .9), (150, 11.3, 50, .45, .9)),
                         'GearStampHand': ((12, 17.2, 32, 1.5, 1), (165, 16.4, 42, 1.4, 1), (80, 15.2, 26, 1.0, .9), (-95, 17.4, 24, 1.1, .9), (40, 8.4, 50, .5, .8), (-140, 8.4, 50, .5, .8))}[model.name]
                P.lacquer(c, 1 if model.name == 'GearStampGiant' else 3.85, marks if key[0] == 'glacq' else ())
            elif key[0] == 'gwire' and kind == 'polished':
                P.wire(c, k)
            elif kind in ('polished', 'brushed'):
                P.metal(c, k)
            elif kind == 'wet':
                P.wet(c, k, model.name.startswith('GearStamp'))
            elif kind == 'enamel':
                P.enamel(c, k)
            elif kind == 'bubble':
                c['local'] = local(model, tri, w[i], at)
                P.glossy(c)
            elif kind == 'film':
                P.film(c, k)
            elif kind == 'chained':
                P.chained(c)
            elif kind == 'layers':
                P.layers(c, k)
            elif kind == 'hide':
                P.hide(c, k)
            elif kind == 'glue':
                P.glue(c, 1, model.name in ('GearGluePuddle', 'GearGlueCore'))
            elif kind == 'shine':
                c['c'][:] = P.rgb('FFF6E2')
            elif kind == 'air':
                P.air(c)
            elif kind == 'dust':
                P.dust(c)
            elif kind == 'dried':
                P.dried(c, 1)
            elif kind in ('form', 'carbon'):
                piece = model.piece[tri]
                own = model.frames[piece]                              # its long way, across, and through
                if 'span' not in at:
                    at['span'] = {}
                c['q'], c['half'] = np.zeros((len(tri), 2), 'f'), np.zeros((len(tri), 2), 'f')
                place = put(model.points)
                for one in np.unique(piece):
                    here = piece == one
                    if one not in at['span']:
                        corners_ = model.points[model.piece == one].reshape(-1, 3) @ model.frames[one][:, :2]
                        at['span'][one] = (corners_.min(0) + corners_.max(0)) / 2, np.maximum(np.ptp(corners_, axis=0) / 2, 1e-3)
                    mid, half = at['span'][one]
                    c['q'][here] = ((place[here] @ model.frames[one][:, :2] - mid) / half)[:, ::-1]
                    c['half'][here] = half[::-1]
                size = FIT[model.name][0]
                if model.name in ('GearPaperCore', 'GearPaperCoat'):       # one of many sheets: each has its own tone and a line of ink round it
                    c['tone'] = (piece * 7919 % 97 / 97.).astype('f')
                c['half'] = c['half'] / size
                if kind == 'form':
                    c['half'] = c['half'] * (2.4 if size > 1 else 1)        # the small sheets of the hand have as many lines
                    P.form(c, k, key[0] == 'gfold')
                else:
                    P.carbon(c, k)
            elif kind == 'stroke':
                P.stroke(c, k)
            elif kind == 'hilt':
                P.hilt(c)
            elif kind == 'royal':
                P.royal(c)
            elif kind == 'letter':
                P.letter(c)
            elif kind == 'raft':
                P.raft(c, model.name)
            elif kind == 'walnut':
                P.walnut(c)
            elif kind == 'leather':
                P.leather(c, model.name)
            elif kind == 'plaster':
                P.plaster(c)
            elif kind == 'inlay':
                P.inlay(c)
            elif kind == 'panes':
                P.glass(c)
            elif kind in ('rock', 'puff', 'gust', 'cloud', 'cloth', 'meet'):
                getattr(P, kind)(c)
            elif kind == 'slate':
                P.slate(c)
            elif kind == 'food':
                P.food(c)
            elif kind == 'vinyl':
                P.vinyl(c, model.name)
            elif kind == 'note':
                P.note(c, k)
            elif kind == 'iron':
                P.iron(c, k)
            elif kind == 'drill':
                P.drill(c, k)
            elif kind == 'hits':
                P.hits(c, k)
            elif kind == 'promo':
                P.promo(c, k)
            elif kind == 'notice':
                P.notice(c, k)
            elif kind == 'clause':
                if key[0] in ('gclP', 'gclC', 'gclB'):
                    c['q'], c['half'], c['tone'] = plumes(model, tri, put(model.points), at)
                P.clause(c, k)
            elif kind == 'late':
                P.late(c, k)
            elif kind == 'scroll':
                P.scroll(c, k)
            elif kind == 'undo':
                P.undo(c, k)
            elif kind == 'coffee':
                P.coffee(c, k)
            elif kind == 'torn':
                P.torn(c, k)
            elif kind == 'stock':
                P.stock(c, k)
                if model.name == 'GearCard':
                    c['flat'], c['side'] = c['p'][:, [0, 2]], np.where(model.flat[tri][:, 2] > .55, -1, np.where(model.flat[tri][:, 2] < -.55, 1, 0))
                    P.printed(c)
            if model.name.startswith('GearStamp') and key[0] in ('grub', 'grubD'):
                big = model.name == 'GearStampGiant'
                far = frame(big)
                if key[0] == 'grub':
                    P.soaked(c, (lambda q: np.maximum(0, q[:, 2] - .8) * 1.9 - .1) if big else (lambda q: np.maximum(0, q[:, 2] - .24) * 7 - .1))
                else:
                    P.soaked(c, lambda q: np.maximum(far(q), 0) * .9 + .25, 1, lambda q: P.step(.02, -.25, far(q)))
            out[y[i], x[i], :3] = c['c'].round().clip(0, 255).astype('uint8')
    return y, x


def corners(model):
    """surface.edges, without the sides between the facets of something round: those turn less than 24 degrees each."""
    keen, high = surface.edges(model)
    turn = np.where(keen > 0, keen * 34 + 14, 0)
    return np.clip((turn - 24) / 20, 0, 1).astype('f'), high


def frame(big):
    """How far a place on the print is from the frame around APPROVED."""
    w, h, turn = (11.7, 4.2, 9) if big else (3.05, 1.06, 7)
    a = np.radians(turn)
    def far(q):
        x, y = q[:, 0] * np.cos(a) + q[:, 1] * np.sin(a), -q[:, 0] * np.sin(a) + q[:, 1] * np.cos(a)
        a_, b_ = np.abs(x) - w / 2, np.abs(y) - h / 2
        d = np.hypot(np.maximum(a_, 0), np.maximum(b_, 0)) + np.minimum(np.maximum(a_, b_), 0)      # below 0 inside
        return d * (1 if big else 3.4)
    return far


def local(model, tri, w, seen):
    """Where a pixel lies on its own bubble: to the right, up, and how high, all from -1 to 1."""
    full = lambda v: np.stack([v[..., 0], -v[..., 2], v[..., 1]], -1)
    out = np.zeros((len(tri), 4), 'f')
    piece = model.piece[tri]
    for k in np.unique(piece):
        if k not in seen:
            own = full(model.points[model.piece == k])
            nn = np.cross(own[:, 1] - own[:, 0], own[:, 2] - own[:, 0]).sum(0)
            nn /= np.linalg.norm(nn)
            pts = own.reshape(-1, 3)
            high = pts @ nn
            foot = pts[high < high.min() + .02 * np.ptp(high) + 1e-4].mean(0)
            up = np.array([0, 0, 1.]) - nn * nn[2] if abs(nn[2]) < .9 else np.array([0, 1., 0]) - nn * nn[1]
            up /= np.linalg.norm(up)
            right = np.cross(up, nn)
            r = np.linalg.norm(pts - foot - ((pts - foot) @ nn)[:, None] * nn, axis=1).max()
            seen[k] = foot, right, up, nn, r, np.ptp(high)
        foot, right, up, nn, r, tall = seen[k]
        here = piece == k
        q = full(np.einsum('ij,ijk->ik', w[here], model.points[tri[here]])) - foot
        out[here] = np.column_stack([q @ right / r, q @ up / r, np.zeros(here.sum()), q @ nn / tall])
    return out


def plumes(model, tri, place, seen):
    """Where a pixel lies on its own feather: from its root (0) to its tip (1), and across from edge (-1) to edge (1), although it is bent."""
    piece = model.piece[tri]
    q, half, tone = np.zeros((len(tri), 2), 'f'), np.zeros((len(tri), 2), 'f'), (piece * 7919 % 97 / 97.).astype('f')
    for one in np.unique(piece):
        if ('plume', one) not in seen:
            pts = np.unique(model.points[model.piece == one].reshape(-1, 3).round(5), axis=0)
            mid = pts.mean(0)
            _, _, axes = np.linalg.svd(pts - mid, full_matrices=False)
            s, a = (pts - mid) @ axes[0], (pts - mid) @ axes[1]
            lo, hi = s.min(), s.max()
            wide = lambda here: np.ptp(a[here]) if here.sum() > 1 else 0
            if wide(s < lo + .03 * (hi - lo)) < wide(s > hi - .03 * (hi - lo)):               # the tip is the narrow end
                axes[0], s, lo, hi = -axes[0], -s, -hi, -lo
            line = np.polyfit(s, a, 2)
            off = np.abs(a - np.polyval(line, s))
            bins = np.linspace(lo, hi, 9)
            top = np.array([max(off[np.abs(s - b) < .09 * (hi - lo)].max(initial=0), .01) for b in bins])
            across = axes[1] * np.sign(axes[1][0] * axes[0][1] - axes[1][1] * axes[0][0] or 1) # the same side is in the shade everywhere
            seen['plume', one] = mid, axes[0], axes[1], across @ axes[1], lo, hi, line, bins, top
        mid, way, side, sign, lo, hi, line, bins, top = seen['plume', one]
        here = piece == one
        d = place[here] - mid
        s = d @ way
        q[here] = np.column_stack([(s - lo) / (hi - lo), np.clip(sign * (d @ side - np.polyval(line, s)) / np.interp(s, bins, top), -1, 1)])
        half[here] = (hi - lo) / 2, top.max()
    return q, half, tone


surface.paint = paint
TINTED = re.compile('GearShock(Slab|Stones|Puffs)|GearShakeTrough|GearDeadlineCorner')     # these take the colour of the floor, so stage.py paints their sheets in several
batches = bake.atlas.batches


def apart(models):
    mine = [m for m in models if TINTED.match(m.name)]
    return batches([m for m in models if m not in mine]) + (batches(mine) if mine else [])


bake.atlas.batches = apart


def enter(names):
    """Writes the models into the book of the quality gate, with the piece of the picture they are built after."""
    path = gate.BOOK / f'{PLACE}.json'
    data = json.loads(path.read_text(encoding='utf-8')) if path.exists() else {'models': {}}
    for name in names:
        row = {'picture': BOOK['models'][name].get('picture', BOOK['picture']), **BOOK['models'][name]}
        row['box'] = [round(p / d, 5) for p, d in zip(row.pop('px'), BOOK['pixels'][row['picture']] * 2)]
        data['models'].setdefault(name, {}).update(row)
    path.write_text(json.dumps(data, indent=1), encoding='utf-8', newline='\n')


def fit():
    """Makes the baked models as large as they are in the game."""
    for file in sorted((OUT / 'baked/models').glob('*.json')):
        meta = json.loads(file.read_text())
        if meta.get('fit'):
            continue
        k, (gx, gy, gz), turn = FIT[file.stem]
        m, grip = TURN[turn], np.array([gx, gz, -gy])
        with np.load(file.with_suffix('.npz')) as z:
            blob = dict(z)
        for part, a in blob.items():
            a = a.astype('f8')
            p = (a[:, :3] + meta['parts'][part]['centre'] - grip) / k @ m.T
            lo, hi = p.min(0), p.max(0)
            a[:, :3], a[:, 3:6], a[:, 8:11] = p - (lo + hi) / 2, a[:, 3:6] @ m.T, a[:, 8:11] @ m.T
            blob[part] = a.astype('f4')
            meta['parts'][part].update(centre=((lo + hi) / 2).round(5).tolist(), size=(hi - lo).round(5).tolist())
        c, s = (np.array([p[key] for p in meta['parts'].values()]) for key in ('centre', 'size'))
        lo, hi = (c - s / 2).min(0), (c + s / 2).max(0)
        meta.update(centre=((lo + hi) / 2).round(5).tolist(), size=(hi - lo).round(5).tolist(), fit=k)
        np.savez_compressed(file.with_suffix('.npz'), **blob)
        file.write_text(json.dumps(meta))


if __name__ == '__main__':
    flags = {a for a in sys.argv[1:] if a.startswith('--')}
    names = [n for n in sys.argv[1:] if not n.startswith('--')] or list(BOOK['models'])
    (OUT / 'models').mkdir(parents=True, exist_ok=True)
    if not flags or '--build' in flags:
        done = subprocess.run([exe, '-b', '--factory-startup', '-t', '5', '--python-exit-code', '1', '-P', str(HERE / 'models.py'), '--', str(OUT / 'models'), *names], capture_output=True, text=True)
        print('\n'.join(r for r in done.stdout.splitlines() if r.startswith('MODEL')) if not done.returncode else done.stdout[-3000:] + done.stderr[-3000:], flush=True)
        if done.returncode:
            sys.exit(1)
        enter(names)
    if not flags or '--bake' in flags:
        from local import inherited
        state = OUT / 'baked/sheets.json'
        some = '--all' not in flags and state.exists() and len(names) < len(BOOK['models'])
        if some:                                                        # only the sheets these models lie on. --all after a change to the brush
            old = json.loads(state.read_text())
            for sheet in old.values():
                if set(names) & set(sheet['names']):
                    sheet['source'] = {}
            state.write_text(json.dumps(old))
        else:
            shutil.rmtree(OUT / 'baked', ignore_errors=True)
        with inherited(OUT):
            bake.run(PLACE, names if some else [])
        fit()
    if flags & {'--look', '--quick'} or not flags:
        import show
        show.compare(OUT, BOOK, names, '--quick' in flags)
    if '--audit' in flags:
        import check
        sys.exit(not check.run(OUT, BOOK, names, FIT))
    if '--check' in flags:
        sys.exit(bool(gate.check(PLACE)))
