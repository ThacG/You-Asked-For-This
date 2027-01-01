"""Shows an effect without Studio: particles the way Roblox draws them, over a simple scene, so that baked films can be judged in motion.

    import lens
    shot = lens.Shot(eye=(0, 6, 120), look=(0, 30, 0), sky=("#1f2b30", "#56635f"), ground="#a8814f", light=0.55)
    shot.box((x, y, z), (wide, high, deep), "#a03020")                      things to compare the size with
    shot.sprite(film, frame, at, size, turn, color, clear, glow, influence)  one particle
    shot.save("out.png")

`Emitter` keeps the same numbers as a ParticleEmitter and gives the particles that are alive at a moment. It is close to Roblox, not equal:
the last look is always in Studio. Needs NumPy and Pillow, for example the Python that Flare brings along.
"""
import math

import numpy as np
from PIL import Image, ImageDraw


def rgb(color):
    if isinstance(color, str):
        color = color.lstrip("#")
        return np.array([int(color[i:i+2], 16)/255 for i in (0, 2, 4)])
    return np.array(color, float)


def film(path, grid=8):
    a = np.asarray(Image.open(path).convert("RGBA"), np.float32)/255
    n = a.shape[0]//grid
    return [a[j*n:(j+1)*n, i*n:(i+1)*n] for j in range(grid) for i in range(grid)]


def curve(points, t):
    """A NumberSequence: a number, or a list of (time, value) or (time, value, envelope)."""
    if isinstance(points, (int, float)):
        return float(points)
    return float(np.interp(t, [p[0] for p in points], [p[1] for p in points]))


class Shot:
    def __init__(self, eye, look, wide=960, high=540, fov=70, sky=("#5a7a9a", "#c9d4d8"), ground="#8a7a5a", light=1.0, tint=(1, 1, 1)):
        self.w, self.h, self.eye = wide, high, np.array(eye, float)
        f = np.array(look, float)-self.eye
        self.f = f/np.linalg.norm(f)
        r = np.cross(self.f, (0, 1, 0))
        self.r = r/np.linalg.norm(r)
        self.u = np.cross(self.r, self.f)
        self.k = high/2/math.tan(math.radians(fov)/2)
        self.light = light*np.array(tint, float)                     # what LightInfluence multiplies with
        y, x = np.mgrid[0:high, 0:wide]
        ray = self.f+((x-wide/2)/self.k)[..., None]*self.r-((y-high/2)/self.k)[..., None]*self.u
        up = ray[..., 1]/np.linalg.norm(ray, axis=-1)
        t = np.clip(up*1.6, 0, 1)[..., None]**0.6
        self.img = (rgb(sky[1])*(1-t)+rgb(sky[0])*t).astype(np.float32)
        if ground:
            far = np.where(ray[..., 1] < -1e-4, self.eye[1]/np.maximum(-ray[..., 1], 1e-4), 1e9)
            on = far < 4000
            px, pz = self.eye[0]+ray[..., 0]*far, self.eye[2]+ray[..., 2]*far
            check = 0.95+0.05*np.sign(np.sin(px*math.pi/10)*np.sin(pz*math.pi/10))*np.exp(-far/300)
            haze = np.exp(-far/900)[..., None]
            g = rgb(ground)*check[..., None]*(0.35+0.65*light)
            self.img[on] = (g*haze+rgb(sky[1])*(1-haze))[on]
            self.far = np.where(on, far, 1e9)
        else:
            self.far = np.full((high, wide), 1e9)
        self.todo, self.pixels, self.count = [], 0, 0

    def spot(self, at):
        d = np.asarray(at, float)-self.eye
        z = d@self.f
        return self.w/2+self.k*(d@self.r)/max(z, .01), self.h/2-self.k*(d@self.u)/max(z, .01), z

    def faces(self, tris, colors, clear=0.0, sun=(-.8, .5, .35), rough=.45):
        """Triangles (n, 3, 3) in the world, flat shaded, drawn as one see-through body at its own depth."""
        tris = np.asarray(tris, float)
        mid = (tris.mean(1)-self.eye)@self.f
        self.todo.append((mid.mean(), "faces", (tris, colors, clear, np.array(sun)/np.linalg.norm(sun), rough)))

    def box(self, at, size, color):
        x, y, z = at
        a, b, c = (s/2 for s in size)
        p = [np.array((x+i*a, y+j*b, z+k*c)) for i in (-1, 1) for j in (-1, 1) for k in (-1, 1)]
        t = []
        for q in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)):
            t += [(p[q[0]], p[q[1]], p[q[2]]), (p[q[0]], p[q[2]], p[q[3]])]
        self.faces(t, [rgb(color)]*12)

    def _faces(self, tris, colors, clear, sun, rough):
        layer = Image.new("RGBA", (self.w, self.h))
        d = ImageDraw.Draw(layer)
        deep = ((tris.mean(1)-self.eye)**2).sum(1)
        n = np.cross(tris[:, 1]-tris[:, 0], tris[:, 2]-tris[:, 0])
        n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
        n *= np.sign(((self.eye-tris.mean(1))*n).sum(1))[:, None]
        for i in np.argsort(-deep):
            p = [self.spot(c) for c in tris[i]]
            if min(q[2] for q in p) < .5:
                continue
            c = rgb(colors[i])*(rough+(1-rough)*max(0, n[i]@sun))*(0.35+0.65*self.light)
            d.polygon([q[:2] for q in p], fill=(*(int(255*min(1, v)) for v in c), 255))
        a = np.asarray(layer, np.float32)/255
        k = a[..., 3:]*(1-clear)
        self.img = self.img*(1-k)+a[..., :3]*k

    def sprite(self, pictures, frame, at, size, turn=0.0, color=(1, 1, 1), clear=0.0, glow=0.0, influence=1.0, bright=1.0, z=0.0, squash=0.0, along=None):
        """size in studs, full width. turn in degrees. along: a world direction that the picture's x axis follows."""
        at = np.asarray(at, float)
        deep = (at-self.eye)@self.f
        if deep > .6 and clear < .995:
            self.count += 1
            self.todo.append((deep-z, "sprite", (pictures, frame, at, size, turn, rgb(color), clear, glow, influence, bright, squash, along)))

    def _sprite(self, pictures, frame, at, size, turn, color, clear, glow, influence, bright, squash, along):
        x, y, deep = self.spot(at)
        if along is not None:
            x2, y2, _ = self.spot(at+np.asarray(along, float)*.05)
            turn = math.degrees(math.atan2(-(y2-y), x2-x))
        wide, tall = size*(1-max(squash, 0))*(1 if squash >= 0 else 1-squash), size*(1+max(squash, 0))*(1 if squash <= 0 else 1)
        rx, ry = self.k*wide/deep/2, self.k*tall/deep/2
        c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn))
        ex, ey = abs(rx*c)+abs(ry*s), abs(rx*s)+abs(ry*c)
        x0, x1, y0, y1 = max(0, int(x-ex)), min(self.w, int(x+ex)+2), max(0, int(y-ey)), min(self.h, int(y+ey)+2)
        if x1 <= x0 or y1 <= y0 or rx < .3:
            return
        self.pixels += (x1-x0)*(y1-y0)
        gy, gx = np.mgrid[y0:y1, x0:x1]
        dx, dy = gx-x, gy-y
        a, b = (dx*c-dy*s)/rx, (dx*s+dy*c)/ry
        f0 = int(frame) % len(pictures)
        pic = pictures[f0]
        mix = frame % 1
        if mix > .02:
            pic = pic*(1-mix)+pictures[(f0+1) % len(pictures)]*mix
        n = pic.shape[0]
        u, v = np.clip((a+1)*n/2-.5, 0, n-1.001), np.clip((b+1)*n/2-.5, 0, n-1.001)
        i, j = u.astype(int), v.astype(int)
        p, q = (u-i)[..., None], (v-j)[..., None]
        tex = (pic[j, i]*(1-p)+pic[j, i+1]*p)*(1-q)+(pic[j+1, i]*(1-p)+pic[j+1, i+1]*p)*q
        inside = ((abs(a) < 1) & (abs(b) < 1) & (deep < self.far[y0:y1, x0:x1]+.5))[..., None]
        k = tex[..., 3:]*(1-clear)*inside
        lit = 1-influence+influence*self.light
        src = tex[..., :3]*color*lit*bright*k
        part = self.img[y0:y1, x0:x1]
        self.img[y0:y1, x0:x1] = np.clip(src+part*(1-k*(1-glow)), 0, 1)

    def picture(self):
        for _, kind, data in sorted(self.todo, key=lambda t: -t[0]):
            getattr(self, "_"+kind)(*data)
        self.todo = []
        return Image.fromarray(np.uint8(np.clip(self.img, 0, 1)*255))

    def save(self, path):
        self.picture().save(path, quality=90)


class Emitter:
    """rate per second, life (least, most), size and clear as curves, speed (least, most), way as a function of a random generator."""
    def __init__(self, pictures, rate, life, size, clear, color="#ffffff", speed=(0, 0), way=None, at=None, drag=0.0, pull=(0, 0, 0), turn=(0, 0), spin=(0, 0),
                 glow=0.0, influence=1.0, bright=1.0, z=0.0, squash=0.0, fps=None, vary=0.0, seed=1, along=False, bursts=None, locked=None, color2=None):
        self.__dict__.update(locals())

    def alive(self, now, warm=0.0):
        """Draw with: for p in e.alive(t): shot.sprite(**p). bursts: a list of (time, count) in place of the rate."""
        out = []
        if self.bursts:
            births = [(t, n, i) for n, (t, c) in enumerate(self.bursts) for i in range(c)]
        else:
            births = [(i/self.rate, 0, i) for i in range(max(0, int((now-self.life[1])*self.rate)), int(now*self.rate)+1)]
        for born, group, i in births:
            r = np.random.default_rng((self.seed, group, i))
            life, age = r.uniform(*self.life), now-born
            if age < 0 or age >= life:
                continue
            t = age/life
            start = np.array(self.at(r) if self.at else (0, 0, 0), float)
            way = np.array(self.way(r) if self.way else (0, 1, 0), float)
            v = way*r.uniform(*self.speed)
            k = self.drag*math.log(2)
            go = v*((1-math.exp(-k*age))/k if k else age)
            p = start+go+np.array(self.pull)*age*age/2
            if self.locked:
                p = self.locked(p, now)
            n = len(self.pictures)
            frame = t*(n-1) if self.fps is None else r.uniform(0, n)+age*self.fps
            tint = rgb(self.color) if self.color2 is None else rgb(self.color)*(1-t)+rgb(self.color2)*t
            out.append(dict(pictures=self.pictures, frame=frame, at=p, size=curve(self.size, t)*(1+r.uniform(-self.vary, self.vary)), turn=r.uniform(*self.turn)+r.uniform(*self.spin)*age,
                            color=tint, clear=curve(self.clear, t), glow=self.glow, influence=self.influence, bright=self.bright, z=self.z, squash=self.squash,
                            along=v*math.exp(-k*age)+np.array(self.pull)*age if self.along else None))
        return out
