#!/usr/bin/env python3
"""Draws outlines of ships for the slow stone's people (B-209), as SVG pages.

Step 1 of CustomCodeDoc/2026-12-29-species-ships.md sec. 7. It makes pictures only:
no model, nothing that the game reads. Same seed, same picture. Python alone is enough.

    python3 outlines.py OUTPUT_FOLDER          SVG pages
    ./make-pictures.sh OUTPUT_FOLDER           PNG pictures (needs a Mac)
"""
import base64, math, os, random, struct, sys, zlib
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.abspath(__file__))
CORONATRIX = os.path.join(HERE, '../../data/models/ships/coronatrix/coronatrix_coll.dae')
# Largest radius of each class in meters, a little below the bays of sec. 6 (20, 33 and 50)
CLASSES = [('Scout', 17.0), ('Trader', 30.0), ('Old one', 47.0)]
STONE, GLOW = (118, 112, 106), (255, 150, 60)

# --- small vector and hull helpers. x is right, y is up, z is forward ---
def sub(a, b): return (a[0]-b[0], a[1]-b[1], a[2]-b[2])
def dot(a, b): return a[0]*b[0]+a[1]*b[1]+a[2]*b[2]
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def unit(a):
    n = math.sqrt(dot(a, a)) or 1.0
    return (a[0]/n, a[1]/n, a[2]/n)

def hull3(points):
    """Triangles of the convex hull. A tiny shake avoids flat special cases."""
    r = random.Random(7)
    size = max(abs(c) for p in points for c in p)
    p = [tuple(c+r.uniform(-1, 1)*size*1e-5 for c in q) for q in points]
    mid = tuple(sum(q[i] for q in p[:4])/4 for i in range(3))
    def face(a, b, c):
        n = cross(sub(p[b], p[a]), sub(p[c], p[a]))
        if dot(n, sub(mid, p[a])) > 0: b, c, n = c, b, (-n[0], -n[1], -n[2])
        return (a, b, c, n, dot(n, p[a]))
    faces = [face(0, 1, 2), face(0, 1, 3), face(0, 2, 3), face(1, 2, 3)]
    for i in range(4, len(p)):
        seen = [f for f in faces if dot(f[3], p[i]) > f[4]]
        if not seen: continue
        edges = set()
        for a, b, c, _, _ in seen:
            for e in ((a, b), (b, c), (c, a)):
                if (e[1], e[0]) in edges: edges.discard((e[1], e[0]))
                else: edges.add(e)
        gone = set(map(id, seen))
        faces = [f for f in faces if id(f) not in gone] + [face(a, b, i) for a, b in sorted(edges)]
    return [(p[a], p[b], p[c]) for a, b, c, _, _ in faces]

def corners(points): return sorted({q for t in hull3(points) for q in t})

def hull2(pts):
    pts = sorted(set(pts))
    def half(ps):
        out = []
        for q in ps:
            while len(out) > 1 and (out[-1][0]-out[-2][0])*(q[1]-out[-2][1]) <= (out[-1][1]-out[-2][1])*(q[0]-out[-2][0]): out.pop()
            out.append(q)
        return out[:-1]
    return half(pts) + half(pts[::-1])

# --- parts: each one is (corner points, is it an engine glow) ---
def cut(points, normal, at, gap):
    """Split one convex stone by a plane, and leave a gap."""
    n = unit(normal); halves = []
    for sign in (1, -1):
        d = [sign*(dot(n, q)-at)-gap/2 for q in points]
        keep = [q for q, e in zip(points, d) if e >= 0]
        for i in range(len(points)):
            for j in range(i):
                if (d[i] > 0) != (d[j] > 0) and d[i] != d[j]:
                    t = d[i]/(d[i]-d[j]); a, b = points[i], points[j]
                    keep.append(tuple(a[k]+t*(b[k]-a[k]) for k in range(3)))
        if len(keep) > 3: halves.append(corners(keep))
    return halves

def boulder(r, size, n=46, rough=.13):
    pts = []
    for i in range(n):
        y = 1-2*(i+.5)/n; a = i*2.399963; s = math.sqrt(1-y*y); k = 1+r.uniform(-rough, rough)
        pts.append((size[0]*k*s*math.cos(a), size[1]*k*y, size[2]*k*s*math.sin(a)))
    return corners(pts)

def prism(axis, sides, width, height, start, end, at=(0, 0), taper=1.0, slant=0.0, turn=0.0):
    """A column along axis 'y' or 'z'. slant tilts its far end."""
    pts = []
    for i in range(sides):
        a = 2*math.pi*i/sides+turn; u, v = width*math.cos(a), height*math.sin(a)
        for w, k in ((start, 1.0), (end+slant*math.cos(a), taper)):
            x, o = at[0]+u*k, at[1]+v*k
            pts.append((x, w, o) if axis == 'y' else (x, o, w))
    return pts

def engine(x, y, z, r):
    """A stone collar and the glow in it, at the back."""
    return [(prism('z', 8, r, r, z-r*.9, z+r*1.6, (x, y), taper=1.15), False),
            (prism('z', 8, r*.72, r*.72, z-r*1.0, z-r*.8, (x, y)), True)]

def split_boulder(k, r):
    size = [(.52, .42, 1), (.60, .46, 1), (.80, .62, 1)][k]
    stones = [boulder(r, size)]
    cuts = [[((.25, .1, 1), .28, .07), ((-.2, .15, 1), -.42, .07)],
            [((.2, .25, 1), .50, .06), ((0, -.35, 1), .05, .06), ((.1, .3, 1), -.48, .06), ((0, 1, .12), .10, .05)],
            [((.15, .3, 1), .55, .05), ((0, -.25, 1), .14, .05), ((-.1, .2, 1), -.26, .05), ((.2, -.3, 1), -.62, .05),
             ((0, 1, .15), .16, .045), ((1, .2, 0), -.12, .045)]][k]
    for n, at, gap in cuts: stones = [h for s in stones for h in cut(s, n, at, gap)]
    back = min(q[2] for s in stones for q in s)
    e = [[(0, 0, .17)], [(-.2, -.05, .13), (.2, -.05, .13)], [(-.3, -.1, .13), (.3, -.1, .13), (0, .2, .11)]][k]
    return [(s, False) for s in stones] + [q for x, y, w in e for q in engine(x, y, back+.10, w)]

def standing_stones(k, r):
    rows, count, w = [((0,), 3, .17), ((0,), 6, .115), ((-.2, .2), 7, .095)][k]
    out, high = [], [.95, .85, .80][k]
    step = 1.7/count
    for x in rows:
        for i in range(count):
            z = .8-step*(i+.5)+.03; f = math.sin(math.pi*(i+.8)/(count+.6))
            top = high*(.42+.58*f)*r.uniform(.86, 1.06)
            if k == 2 and x > 0 and i == 2: top *= .38          # one broke off long ago
            out.append((prism('y', 5, w, step*.43, -.30, top, (x, z), .74, .06, r.uniform(-.2, .2)), False))
    wide = [.24, .20, .36][k]
    keel = [(-wide, -.34, .80), (wide, -.34, .80), (-wide, -.34, -.9), (wide, -.34, -.9), (-wide*.6, -.52, .55), (wide*.6, -.52, .55),
            (-wide*.6, -.56, -.85), (wide*.6, -.56, -.85), (0, -.40, 1.02)]
    out.append((keel, False))
    for x in ([0], [-.1, .1], [-.22, 0, .22])[k]: out += engine(x, -.44, -.92, [.10, .085, .10][k])
    return out

def broken_ring(k, r):
    parts, inner, outer, wide, skip = [(7, .58, .92, .17, (0, 1)), (12, .66, .95, .15, (1,)), (18, .74, .96, .20, (2, 3))][k]
    out = []
    def segment(i, n, a, b, w, x=0):
        g = .045 if n < 12 else .03; pts = []
        for t in (2*math.pi*i/n+g, 2*math.pi*(i+1)/n-g):
            for d in (a, b):
                for s in (-w, w): pts.append((x+s*(.8 if d == b else 1), d*math.sin(t), d*math.cos(t)))
        return pts
    for i in range(parts):
        if i not in skip: out.append((segment(i, parts, inner, outer*r.uniform(.96, 1.05), wide), False))
    if k == 1:                                                  # a stone in the middle, on two arms
        out.append((boulder(r, (.24, .27, .36), 30), False))
        out += [((prism('y', 5, .06, .07, .22, .70, (0, 0))), False), ((prism('y', 5, .06, .07, -.70, -.22, (0, 0))), False)]
    if k == 2:                                                  # a second ring inside, turned
        out += [(segment(i, 9, .36, .55, .13), False) for i in range(9) if i != 6]
        out += [(prism('z', 5, .07, .07, .50, .78, (0, 0)), False), (prism('z', 5, .07, .07, -.78, -.50, (0, 0)), False)]
    for y in ([0], [-.16, .16], [-.25, 0, .25])[k]:
        out += engine(0, y, -math.sqrt(outer**2-y*y)-.02, [.13, .10, .10][k])
    return out

def column_bundle(k, r):
    rings, w = [(1, .20), (2, .145), (3, .125)][k]
    out = []
    for a in range(-rings, rings+1):
        for b in range(max(-rings, -a-rings), min(rings, -a+rings)+1):
            x, y = w*1.80*(a+b/2), w*1.56*b
            far = max(abs(a), abs(b), abs(a+b))/(rings+.01)
            front = 1.0-.55*far+r.uniform(-.16, .10); back = -.86+.22*far+r.uniform(-.05, .12)
            if k == 2 and r.random() < .16: front -= .55        # broken off
            out.append((prism('z', 6, w, w, back, front, (x, y*.86), .97, .05, math.pi/6), False))
    e = [[(0, 0)], [(-.27, 0), (.27, 0)], [(-.34, -.17), (.34, -.17), (0, .33)]][k]
    for x, y in e: out += engine(x, y, -.88, [.17, .13, .13][k])
    return out

DIRECTIONS = [
    ('A', 'Split boulder', 'One dark stone, cut by straight lines.', split_boulder, 11),
    ('B', 'Standing stones', 'Tall stones in a row on a flat keel.', standing_stones, 5),
    ('C', 'Broken ring', 'Stone blocks in a circle, with a gap.', broken_ring, 3),
    ('D', 'Stone columns', 'Six-sided columns, grown side by side.', column_bundle, 8),
]

def build(make, seed, k):
    """One ship, moved to its middle and scaled to the radius of its class."""
    parts = make(k, random.Random(seed*100+k))
    al = [q for p, _ in parts for q in p]
    m = [(min(q[i] for q in al)+max(q[i] for q in al))/2 for i in range(3)]
    s = CLASSES[k][1]/max(math.dist(q, m) for q in al)
    return [([tuple((q[i]-m[i])*s for i in range(3)) for q in p], g) for p, g in parts]

# --- drawing ---
VIEWS = {'side': lambda q: (q[2], -q[1]), 'top': lambda q: (q[2], q[0]), 'front': lambda q: (q[0], -q[1])}

def flat(parts, view): return [hull2([VIEWS[view](q) for q in p]) for p, _ in parts]

def coronatrix(view):
    """The outline of a ship of today, from its collision shape."""
    root = ET.parse(CORONATRIX).getroot(); ns = {'c': root.tag[1:].split('}')[0]}
    mesh = root.find('.//c:mesh', ns); data = [float(v) for v in mesh.find('c:source/c:float_array', ns).text.split()]
    pts = [(data[i], data[i+2], data[i+1]) for i in range(0, len(data), 3)]   # the file has z up; the nose goes forward
    m = [(min(q[i] for q in pts)+max(q[i] for q in pts))/2 for i in range(3)]
    pts = [tuple(q[i]-m[i] for i in range(3)) for q in pts]
    out = []
    for pl in mesh.findall('c:polylist', ns):
        inputs = pl.findall('c:input', ns); step = 1+max(int(i.get('offset')) for i in inputs)
        idx = [int(v) for v in pl.find('c:p', ns).text.split()][::step]; at = 0
        for n in map(int, pl.find('c:vcount', ns).text.split()):
            p = [VIEWS[view](pts[i]) for i in idx[at:at+n]]; at += n
            turn = sum(p[i-1][0]*p[i][1]-p[i][0]*p[i-1][1] for i in range(n))
            out.append(p if turn > 0 else p[::-1])              # all the same way round, or near and far sides cancel out
    return out

def box(polys):
    xs = [p[0] for q in polys for p in q]; ys = [p[1] for q in polys for p in q]
    return min(xs), min(ys), max(xs), max(ys)

def ink(polys, cx, cy, scale):
    """Black shapes with their middle at cx, cy."""
    a, b, c, d = box(polys); ox, oy = (a+c)/2, (b+d)/2
    path = ''.join('M'+'L'.join('%.1f %.1f' % (cx+(x-ox)*scale, cy+(y-oy)*scale) for x, y in p)+'Z' for p in polys if len(p) > 2)
    return '<path d="%s" fill="#111"/>' % path

def fit(polys, w, h):
    a, b, c, d = box(polys); return min(w/(c-a), h/(d-b))

def shaded(parts, w, h, back=False):
    """A picture with light and shadow, as a PNG inside the page. A depth buffer decides what is in front."""
    ya, pa = math.radians(145 if back else 38), math.radians(20)
    cy, sy, cp, sp = math.cos(ya), math.sin(ya), math.cos(pa), math.sin(pa)
    def cam(q):
        x, z = q[0]*cy-q[2]*sy, q[0]*sy+q[2]*cy
        return (x, q[1]*cp-z*sp, q[1]*sp+z*cp)                  # the last one: bigger is nearer
    tris = [(tuple(map(cam, t)), g) for p, g in parts for t in hull3(p)]
    xs = [q[0] for t, _ in tris for q in t]; ys = [q[1] for t, _ in tris for q in t]
    s = .94*min(w/(max(xs)-min(xs)), h/(max(ys)-min(ys))); mx, my = (max(xs)+min(xs))/2, (max(ys)+min(ys))/2
    depth = [-1e9]*(w*h); px = bytearray(b'\xff\xff\xff\x00'*(w*h)); sun = unit((-.45, .8, .55))
    for t, g in tris:
        n = unit(cross(sub(t[1], t[0]), sub(t[2], t[0])))
        if n[2] <= 0: continue
        k = 1.0 if g else .34+.80*max(0, dot(n, sun))
        col = bytes(min(255, int(c*k)) for c in (GLOW if g else STONE))+b'\xff'
        (x0, y0), (x1, y1), (x2, y2) = [(w/2+(q[0]-mx)*s, h/2-(q[1]-my)*s) for q in t]
        area = (x1-x0)*(y2-y0)-(x2-x0)*(y1-y0)
        if abs(area) < 1e-9: continue
        db, dc = (y2-y0)/area, -(y1-y0)/area; za, zb = t[1][2]-t[0][2], t[2][2]-t[0][2]; dz = db*za+dc*zb
        for y in range(max(0, int(min(y0, y1, y2))), min(h, int(max(y0, y1, y2))+2)):
            b = (-x0*(y2-y0)-(x2-x0)*(y-y0))/area; c = ((x1-x0)*(y-y0)+x0*(y1-y0))/area
            lo, hi = 0.0, w-1.0                                 # where this line of pixels enters and leaves the triangle
            for v, d in ((b, db), (c, dc), (1-b-c, -db-dc)):
                if d > 0: lo = max(lo, (-1e-6-v)/d)
                elif d < 0: hi = min(hi, (-1e-6-v)/d)
                elif v < -1e-6: hi = -1.0
            z = t[0][2]+b*za+c*zb
            for x in range(math.ceil(lo), math.floor(hi)+1):
                if z+x*dz > depth[y*w+x]: i = y*w+x; depth[i] = z+x*dz; px[4*i:4*i+4] = col
    def chunk(k, d): return struct.pack('>I', len(d))+k+d+struct.pack('>I', zlib.crc32(k+d))
    raw = b''.join(b'\0'+px[4*w*y:4*w*(y+1)] for y in range(h))
    png = b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0))+chunk(b'IDAT', zlib.compress(raw))+chunk(b'IEND', b'')
    return base64.b64encode(png).decode()

def image(parts, x, y, w, h, back=False):
    return '<image x="%d" y="%d" width="%d" height="%d" href="data:image/png;base64,%s"/>' % (x, y, w, h, shaded(parts, 2*w, 2*h, back))

def text(x, y, s, size=30, bold=False, mid=False, color='#111'):
    return '<text x="%d" y="%d" font-size="%d" fill="%s"%s%s>%s</text>' % (x, y, size, color, ' font-weight="700"' if bold else '', ' text-anchor="middle"' if mid else '', s)

def page(name, height, body, folder):
    with open(os.path.join(folder, name+'.svg'), 'w') as f:
        f.write('<svg xmlns="http://www.w3.org/2000/svg" width="1080" height="%d" viewBox="0 0 1080 %d" font-family="Helvetica, Arial, sans-serif">'
                '<rect width="1080" height="%d" fill="#fff"/>%s</svg>' % (height, height, height, ''.join(body)))

def main(folder):
    os.makedirs(folder, exist_ok=True)
    fleet = [(d, [build(d[3], d[4], k) for k in range(3)]) for d in DIRECTIONS]
    over = [text(40, 66, 'Ships of the slow stone: which direction?', 44, True), text(40, 108, 'One trader of each. Left: seen from the front. Right: outline from the side.', 27, color='#555')]
    for i, ((key, name, idea, _, _), ships) in enumerate(fleet):
        y = 140+i*350
        over += ['<path d="M40 %dH1040" stroke="#ccc" stroke-width="2"/>' % y, text(40, y+46, key+'. '+name, 36, True), text(40, y+80, idea, 26, color='#555'),
                 image(ships[1], 40, y+92, 520, 250)]
        s = flat(ships[1], 'side'); over.append(ink(s, 810, y+190, fit(s, 440, 280)))
    y = 140+4*350
    over += ['<path d="M40 %dH1040" stroke="#ccc" stroke-width="2"/>' % y, text(40, y+44, 'Small and far away: can you still tell them apart?', 30, True)]
    tiny = [(d[0], flat(s[1], 'side')) for d, s in fleet]+[('Today: Coronatrix', coronatrix('side'))]
    for i, (n, s) in enumerate(tiny): over += [ink(s, 130+i*205, y+100, fit(s, 50, 50)), text(130+i*205, y+165, n, 24, mid=True, color='#555')]
    page('0-all-directions', y+190, over, folder)

    for (key, name, idea, _, _), ships in fleet:
        b = [text(40, 66, key+'. '+name, 44, True), text(40, 106, idea, 28, color='#555')]
        for k, p in enumerate(ships):
            cx = 190+k*350; a = box(flat(p, 'side')); c = box(flat(p, 'front'))
            b += [image(p, cx-165, 130, 330, 260), image(p, cx-165, 400, 330, 260, True), text(cx, 700, CLASSES[k][0], 32, True, True),
                  text(cx, 734, '%d m long, %d wide, %d high' % (round(a[2]-a[0]), round(c[2]-c[0]), round(a[3]-a[1])), 21, mid=True, color='#555')]
            for v, cy in (('side', 890), ('top', 1140), ('front', 1390)):
                s = flat(p, v); b.append(ink(s, cx, cy, min(fit(flat(p, w), 310, 196) for w in VIEWS)))
        for v, cy in (('From the side', 768), ('From above', 1018), ('From the front', 1268)): b.append(text(40, cy, v, 22, color='#555'))
        b += ['<path d="M40 1510H1040" stroke="#ccc" stroke-width="2"/>', text(40, 1552, 'All at the same scale, with a ship of today', 28, True)]
        row = [(CLASSES[k][0], flat(p, 'side')) for k, p in enumerate(ships)]+[('Coronatrix', coronatrix('side'))]
        widths = [box(s)[2]-box(s)[0] for _, s in row]; scale = min(860/sum(widths), 230/max(box(s)[3]-box(s)[1] for _, s in row)); gap = (1000-scale*sum(widths))/4; x = 40+gap/2
        for (n, s), w in zip(row, widths):
            b += [ink(s, x+w*scale/2, 1690, scale), text(x+w*scale/2, 1840, n, 22, mid=True, color='#555')]; x += w*scale+gap
        page('%s-%s' % (key.lower(), name.lower().replace(' ', '-')), 1870, b, folder)
        for k, p in enumerate(ships): print(key, CLASSES[k][0], 'radius %.1f m' % max(math.dist(q, (0, 0, 0)) for s, _ in p for q in s), 'stones', sum(not g for _, g in p))

if __name__ == '__main__':
    if len(sys.argv) != 2: sys.exit(__doc__)
    main(sys.argv[1])
