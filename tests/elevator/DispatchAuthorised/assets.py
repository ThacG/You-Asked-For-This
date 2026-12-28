"""Bake the original DoubleG pulse mask and narrow confirmation ring locally."""
from math import cos, exp, hypot, pi, sin

from PIL import Image
from flare.bake import Mesh, output_dir, write_png


def alpha(x, y):
    offset = (hypot(x - 63.5, y - 63.5) - 46) / 4
    return round(255 * exp(-(offset ** 2)))


def point(index, radius):
    angle = index * pi / 16
    return (radius * cos(angle), radius * sin(angle), 0.009 * (radius - 0.46))


out = output_dir()
image = Image.new("RGBA", (128, 128))
image.putdata([(255, 255, 255, alpha(x, y)) for y in range(128) for x in range(128)])
write_png(out / "pulse.png", image)

wave = Mesh(double_sided=True)
for i in range(32):
    a, b = point(i, 0.44), point(i, 0.5)
    c, d = point(i + 1, 0.5), point(i + 1, 0.44)
    wave.triangle(a, b, c)
    wave.triangle(a, c, d)
wave.save(out / "wave")
