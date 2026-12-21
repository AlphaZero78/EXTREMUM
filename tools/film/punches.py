"""Cast two solid, bevelled metal sorts from Noto Serif SC's actual contours."""
import sys
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.pens.basePen import BasePen
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / ".work/pv11/vector"
sys.path.insert(0, str(OUT))
from shapely import (LineString, Point, unary_union, buffer, polygonize, get_parts,
                     constrained_delaunay_triangles, get_coordinates, distance, points)


class Blocks(BasePen):
    def __init__(self, g):
        super().__init__(g)
        self.paths = []

    def _moveTo(self, p):
        self.point = np.array(p)
        self.paths.append([p])

    def _lineTo(self, p):
        self.point = np.array(p)
        self.paths[-1].append(p)

    def _closePath(self):
        self.paths[-1].append(self.paths[-1][0])

    def _qCurveToOne(self, p, q):
        a, b, c = self.point, np.array(p), np.array(q)
        for f in np.linspace(0., 1., 10)[1:]:
            self._lineTo(tuple(a * (1. - f)**2 + 2 * b * (1. - f) * f + c * f * f))

    def _curveToOne(self, p, q, r):
        a, b, c, d = map(np.array, (self.point, p, q, r))
        for u in np.linspace(0., 1., 12)[1:]:
            t = 1. - u
            self._lineTo(tuple(a*t**3 + b*3*t*t*u + c*3*t*u*u + d*u**3))


def inside(p, paths):
    x, y = p
    winding = 0
    for nodes in paths:
        for a, b in zip(nodes, nodes[1:]):
            d = (b[0]-a[0])*(y-a[1]) - (x-a[0])*(b[1]-a[1])
            if a[1] <= y < b[1] and d > 0:
                winding += 1
            if b[1] <= y < a[1] and d < 0:
                winding -= 1
    return winding != 0


def punch(font, char, dest):
    glyphs = font.getGlyphSet(location={"wght": 716})
    pen = Blocks(glyphs)
    glyphs[font.getBestCmap()[ord(char)]].draw(pen)
    outlines = [LineString(i) for i in pen.paths if len(i) > 2]
    rings = polygonize(get_parts(unary_union(outlines)))
    body = unary_union([p for p in rings.geoms if inside(p.representative_point().coords[0], pen.paths)])
    body = body.simplify(.31)
    flat = buffer(body, -5.4, quad_segs=5, join_style="mitre", mitre_limit=2.6)
    edge = body.difference(flat)
    tris = []
    for poly in [flat, edge]:
        for t in constrained_delaunay_triangles(poly).geoms:
            xy = np.array(t.exterior.coords[:3])
            z = np.clip(distance(points(xy), body.boundary) / 5.38, 0, 1) * 6.5
            tris.append(np.column_stack((xy,z)))
    for poly in get_parts(body):
        for c in (poly.exterior, *poly.interiors):
            for (x, y), (u, v) in zip(c.coords, list(c.coords)[1:]):
                tris.extend(([(x, y, 0), (u,v,0), (u,v,-72)], [(u,v,-72), (x,y,-72),(x,y,0)]))
    base = np.asarray(tris)
    centre = (base.min(axis=(0,1)) + base.max(axis=(0,1))) / 2
    result = (base - centre) * (1.478 / font['head'].unitsPerEm)
    result.astype("<f4").tofile(dest)
    print(char, body.bounds, len(result), dest.name)


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True, parents=True)
    with TTFont(ROOT / "assets/fonts/NotoSerifSC-VF.ttf") as face:
        for i, char in enumerate("极点"):
            punch(face, char, OUT / f"type{i}.bin")
