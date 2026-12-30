"""Layered interface artwork with PhotoCraft, through its own MCP server. Setup and rules are in docs/ai/TOOLCHAIN.md.

    from photocraft import Canvas
    c = Canvas(1920, 1080)
    with c.group("Panel"):
        c.shape("Plate", rect=(100, 100, 600, 300), radius=20, fill="#EFE6D2", shadow=dict(distance=10, size=12, opacity=45))
        c.letters("Title", "CREW UP!", 130, 190, 90, "#20262D")          the game's own fonts, as vector shapes
        c.text("Hint", "Anyone on the desk", 130, 240, 26, "#4B565F")    live text, Montserrat
        c.art("Handset", "parts/handset.png", center=(700, 150), width=900)
    c.save("source/party_phone.pcraft"); c.export("export/party_phone.png")

Paths are inside the art folder. Every call makes one layer that stays editable. letters() needs fonttools."""
import contextlib
import json
import math
import os
import pathlib
import subprocess
import threading

LOCAL = pathlib.Path(os.environ["LOCALAPPDATA"])
ART = LOCAL / "RobloxArt/You-Asked-For-This"


def program():
    found = sorted((LOCAL / "Programs/PhotoCraftPortable").glob("*/photocraft-cli.exe"))
    if not found:
        raise SystemExit("PhotoCraft is not installed. See docs/ai/TOOLCHAIN.md.")
    return found[-1]


class Server:
    def __init__(self):
        roots = ["--automation-read-root", str(ART), "--automation-write-root", str(ART)]
        self.process = subprocess.Popen([str(program()), "mcp", "--headless", *roots], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                        stderr=subprocess.PIPE, text=True, encoding="utf-8", bufsize=1)
        self.count, self.errors = 0, []
        threading.Thread(target=lambda: self.errors.extend(self.process.stderr), daemon=True).start()
        self.ask("initialize", {"protocolVersion": "2025-06-18", "capabilities": {}, "clientInfo": {"name": "artwork", "version": "1"}})
        self.send({"jsonrpc": "2.0", "method": "notifications/initialized"})

    def send(self, message):
        self.process.stdin.write(json.dumps(message) + "\n")
        self.process.stdin.flush()

    def ask(self, method, params):
        self.count += 1
        self.send({"jsonrpc": "2.0", "id": self.count, "method": method, "params": params})
        for line in self.process.stdout:
            answer = json.loads(line)
            if answer.get("id") == self.count:
                if "error" in answer:
                    raise RuntimeError(answer["error"])
                return answer["result"]
        raise RuntimeError("PhotoCraft stopped. " + "".join(self.errors)[-600:])

    def tool(self, tool, **values):
        answer = self.ask("tools/call", {"name": tool, "arguments": values})
        text = "".join(part.get("text", "") for part in answer.get("content", []))
        if answer.get("isError"):
            raise RuntimeError(f"{tool} {json.dumps(values)[:300]}: {text[:600]}")
        try:
            return json.loads(text)
        except ValueError:
            return text

    def run(self, command, **values):
        return self.tool("command_run", id=command, params=values)


def font_file(name):
    found = sorted((LOCAL / "Roblox/Versions").glob(f"*/content/fonts/{name}.ttf"), key=lambda path: path.stat().st_mtime)
    if not found:
        raise SystemExit(f"Studio has no font called {name}.")
    return found[-1]


def outline(font, words, size, track=0):
    """The letters as closed curves around a baseline at 0, 0. Returns the curves and the width."""
    from fontTools.pens.recordingPen import DecomposingRecordingPen
    from fontTools.pens.basePen import decomposeQuadraticSegment
    from fontTools.ttLib import TTFont
    face = TTFont(font_file(font))
    glyphs, names, scale = face.getGlyphSet(), face.getBestCmap(), size / face["head"].unitsPerEm
    at, curves = 0, []
    for letter in words:
        name = names.get(ord(letter), ".notdef")
        pen = DecomposingRecordingPen(glyphs)
        glyphs[name].draw(pen)
        now, knots = None, []

        def spot(point, left=at):
            return (left + point[0] * scale, -point[1] * scale)

        def bend(one, two, end):
            knots[-1]["out"] = one
            knots.append({"anchor": end, "in": two, "out": end})

        for verb, points in pen.value:
            if verb == "moveTo":
                knots = [{"anchor": spot(points[0]), "in": spot(points[0]), "out": spot(points[0])}]
            elif verb == "lineTo":
                knots.append({"anchor": spot(points[0]), "in": spot(points[0]), "out": spot(points[0])})
            elif verb == "curveTo":
                bend(spot(points[0]), spot(points[1]), spot(points[2]))
            elif verb == "qCurveTo":
                if points[-1] is None:                        # a contour with no point on the curve
                    start = tuple((a + b) / 2 for a, b in zip(points[-2], points[0]))
                    knots, points = [{"anchor": spot(start), "in": spot(start), "out": spot(start)}], points[:-1] + (start,)
                for middle, end in decomposeQuadraticSegment(points):
                    first, middle, end = knots[-1]["anchor"], spot(middle), spot(end)
                    bend(tuple(a + (m - a) * 2 / 3 for a, m in zip(first, middle)), tuple(b + (m - b) * 2 / 3 for b, m in zip(end, middle)), end)
            elif verb == "closePath":
                if len(knots) > 1 and math.dist(knots[0]["anchor"], knots[-1]["anchor"]) < 0.01:
                    knots[0]["in"] = knots.pop()["in"]
                curves.append(knots)
        at += glyphs[name].width * scale + track
    return curves, at - track


def holes(curves):
    """Curves that run against the biggest one are cut out, such as the middle of an O."""
    def area(knots):
        spots = [k["anchor"] if isinstance(k, dict) else k for k in knots]
        return sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(spots, spots[1:] + spots[:1]))
    outside = max(map(area, curves), key=abs) if curves else 1
    return [{"closed": True, "op": "combine" if area(knots) * outside >= 0 else "subtract", "knots": knots} for knots in curves]


class Canvas:
    def __init__(self, width, height, background="transparent", server=None):
        self.server = server or Server()
        self.server.tool("doc_new", width=width, height=height, background=background)
        self.made = []

    def run(self, command, **values):
        return self.server.run(command, **values)

    def active(self):
        return self.run("layer.list")["activeLayer"]

    def style(self, layer, shadow=None, inner=None, glow=None, stroke=None, fade=None):
        """shadow, inner, glow, stroke and fade take the values of the PhotoCraft layer styles."""
        named = {"dropShadow": shadow, "innerShadow": inner, "outerGlow": glow, "stroke": stroke, "gradientOverlay": fade}
        for name, values in named.items():
            if values:
                standard = {"dropShadow": dict(color="#0B0F16", angle=90), "innerShadow": dict(color="#0B0F16", angle=90)}.get(name, {})
                self.run(f"layer.layerStyle.{name}", layer=layer, **{**standard, **values})

    def keep(self, layer, name, opacity=None, blend=None, clip=False, **styles):
        if opacity is not None or blend or clip:
            values = {"opacity": opacity, "blend": blend, "clipped": clip or None}
            self.run("layer.setProps", layer=layer, **{key: value for key, value in values.items() if value is not None})
        self.style(layer, **styles)
        self.made[-1].append(layer) if self.made else None
        return layer

    def shape(self, name, rect=None, radius=0, fill=None, line=None, points=None, curves=None, turn=0, kind=None, **more):
        """rect with radius, kind="ellipse", points for a polygon, or curves from outline(). line is (width, colour)."""
        stroke = {"width": line[0], "color": line[1], "align": "center", "join": "round", **(line[2] if len(line) > 2 else {})} if line else None
        values = dict(name=name, fill=fill, stroke=stroke)
        if points or curves:
            values |= dict(kind="path", path={"subpaths": [{"closed": True, "knots": [list(p) for p in points]}] if points else
                                              holes(curves), "fillRule": "nonzero"})
        else:
            values |= dict(kind=kind or ("roundedRect" if radius else "rect"), rect=list(rect))
            if radius and not kind:
                values["radii"] = radius if isinstance(radius, (int, float)) else list(radius)
        layer = self.run("shape.create", **values)["layer"]
        if turn:
            x, y, w, h = rect
            c, s, cx, cy = math.cos(math.radians(turn)), math.sin(math.radians(turn)), x + w / 2, y + h / 2
            self.run("shape.edit", layer=layer, transform=[c, s, -s, c, cx - c * cx + s * cy, cy - s * cx - c * cy])
        return self.keep(layer, name, **more)

    def letters(self, name, words, x, y, size, fill, font="LuckiestGuy-Regular", align="left", turn=0, track=0, line=None, wide=None, **more):
        """Title lettering as vector shapes. y is the baseline. wide squeezes the words into that width."""
        curves, width = outline(font, words, size, track)
        if wide and width > wide:
            return self.letters(name, words, x, y, size * wide / width, fill, font, align, turn, track, line, None, **more)
        shift = {"left": 0, "center": -width / 2, "right": -width}[align]
        c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn))

        def put(point):
            px, py = point[0] + shift, point[1]
            return [round(x + c * px - s * py, 3), round(y + s * px + c * py, 3)]

        turned = [[{key: put(value) for key, value in knot.items()} for knot in knots] for knots in curves]
        return self.shape(name, fill=fill, curves=turned, line=line, **more)

    def text(self, name, words, x, y, size, color, weight=700, align="left", font="Montserrat", **more):
        self.run("type.create", x=x, y=y, text=words, name=name, size=size, color=color, font=font, weight=weight, align=align)
        return self.keep(self.active(), name, **more)

    def art(self, name, path, center, width=None, turn=0, **more):
        from PIL import Image
        scale = 100 if width is None else width / Image.open(ART / path).width * 100
        self.server.tool("doc_place", path=path, scale=scale, center=list(center))
        layer = self.active()
        self.run("layer.setProps", layer=layer, name=name)
        if turn:
            self.run("edit.transform", layer=layer, rotate=turn)
        return self.keep(layer, name, **more)

    @contextlib.contextmanager
    def group(self, name):
        self.made.append([])
        yield
        layers = self.made.pop()
        if layers:
            self.run("layer.select", layers=layers)
            self.run("layer.groupLayers", name=name)
            group = self.active()
            if self.made:
                self.made[-1].append(group)

    def save(self, path):
        return self.server.tool("doc_save", path=path)

    def export(self, path):
        return self.server.tool("doc_export", path=path)

    def close(self):
        self.server.tool("doc_close")
