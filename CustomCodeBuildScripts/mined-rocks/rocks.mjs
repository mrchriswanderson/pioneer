// Makes the rocks that a mining laser shoots loose (B-216): five shapes and one stone surface for each kind.
//
// A shape is a ball that is cut by planes, bitten by round breaks and then roughened. Every point of it is
// "a direction from the middle, and how far". A surface is painted on all directions, on the six sides of a
// cube. So every surface fits every shape, without a visible seam. Same seed, same rock. Node alone is enough.
//
// pictures.mjs draws the pictures, and export.mjs writes the files that the game reads. cs51 has the rest.

// --- vectors ---
export const dot = (a, b) => a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
export const cross = (a, b) => [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]];
export const unit = a => { const n = Math.hypot(a[0], a[1], a[2]) || 1; return [a[0]/n, a[1]/n, a[2]/n]; };
const clamp = (x, a = 0, b = 1) => x < a ? a : x > b ? b : x;
const smooth = (a, b, x) => { const t = clamp((x-a)/(b-a)); return t*t*(3-2*t); };
const mix = (a, b, t) => a+(b-a)*t;
const mix3 = (a, b, t) => [mix(a[0], b[0], t), mix(a[1], b[1], t), mix(a[2], b[2], t)];

// --- chance and noise ---
export function random(seed) {
	let s = seed >>> 0;
	return () => { s = (s+0x6D2B79F5) >>> 0; let t = Math.imul(s^s >>> 15, 1|s); t = t+Math.imul(t^t >>> 7, 61|t)^t; return ((t^t >>> 14) >>> 0)/4294967296; };
}
function hash(x, y, z, k) {
	let h = Math.imul(x, 374761393)+Math.imul(y, 668265263)+Math.imul(z, 2147483647)+Math.imul(k, 1274126177)|0;
	h = Math.imul(h^h >>> 13, 1274126177); h = Math.imul(h^h >>> 16, 0x5bd1e995);
	return ((h^h >>> 15) >>> 0)/4294967296;
}
/** Smooth noise, about -1 to 1. */
function noise(p, f, k = 0) {
	const x = p[0]*f, y = p[1]*f, z = p[2]*f, i = Math.floor(x), j = Math.floor(y), l = Math.floor(z);
	const u = x-i, v = y-j, w = z-l, a = u*u*u*(u*(u*6-15)+10), b = v*v*v*(v*(v*6-15)+10), c = w*w*w*(w*(w*6-15)+10);
	const g = (di, dj, dl) => {
		const h = hash(i+di, j+dj, l+dl, k)*12|0, X = u-di, Y = v-dj, Z = w-dl;
		const s = h < 8 ? X : Y, t = h < 4 ? Y : h === 12 || h === 14 ? X : Z;
		return (h&1 ? -s : s)+(h&2 ? -t : t);
	};
	return mix(mix(mix(g(0, 0, 0), g(1, 0, 0), a), mix(g(0, 1, 0), g(1, 1, 0), a), b),
		mix(mix(g(0, 0, 1), g(1, 0, 1), a), mix(g(0, 1, 1), g(1, 1, 1), a), b), c);
}
function fbm(p, f, octaves, k = 0) {
	let sum = 0, amp = .5;
	for (let o = 0; o < octaves; o++) { sum += amp*noise(p, f, k+o); f *= 2.03; amp *= .5; }
	return sum;
}
/** Cells, as grains in a stone: how far to the nearest grain, to the border, and a number of the grain. */
function cells(p, f, k = 0) {
	const x = p[0]*f, y = p[1]*f, z = p[2]*f, i = Math.floor(x), j = Math.floor(y), l = Math.floor(z);
	let d1 = 9, d2 = 9, id = 0;
	for (let a = -1; a < 2; a++) for (let b = -1; b < 2; b++) for (let c = -1; c < 2; c++) {
		const X = i+a, Y = j+b, Z = l+c;
		const d = Math.hypot(X+hash(X, Y, Z, k)-x, Y+hash(X, Y, Z, k+1)-y, Z+hash(X, Y, Z, k+2)-z);
		if (d < d1) { d2 = d1; d1 = d; id = hash(X, Y, Z, k+3); } else if (d < d2) d2 = d;
	}
	return [d1, d2-d1, id];
}
/** 1 in the middle of a thin wandering vein, 0 outside. */
const vein = (p, f, width, k) => 1-smooth(width*.55, width, Math.abs(noise(p, f, k)+.35*noise(p, f*2.7, k+9)));

// --- shapes ---
// size: length, height and width in meters. planes: how many flat breaks. deep: how far they cut in. bites: round breaks.
export const SHAPES = [
	{ name: 'Lump', seed: 21, size: [2.5, 2.0, 2.2], planes: 15, deep: .22, bites: 2 },
	{ name: 'Slab', seed: 34, size: [2.9, 1.15, 2.2], planes: 12, deep: .26, bites: 2 },
	{ name: 'Splinter', seed: 47, size: [3.1, 1.3, 1.4], planes: 11, deep: .34, bites: 2 },
	{ name: 'Block', seed: 58, size: [2.3, 1.9, 1.9], planes: 7, deep: .40, bites: 1 },
	{ name: 'Bitten', seed: 66, size: [2.6, 2.1, 2.0], planes: 11, deep: .25, bites: 5 },
];

/** Gives a function: a direction in, a point of the rock out. worn: 0 is freshly broken, 1 is round and old. */
export function shape(s, worn = 0) {
	const r = random(s.seed), any = () => { for (;;) { const q = [2*r()-1, 2*r()-1, 2*r()-1], n = Math.hypot(...q); if (n < 1 && n > .1) return unit(q); } };
	const planes = [], bites = [];
	while (planes.length < s.planes) {                          // spread the breaks, so that no side stays a ball
		let best, far = 9;
		for (let i = 0; i < 12; i++) { const n = any(), c = Math.max(-1, ...planes.map(p => dot(p[0], n))); if (c < far) { far = c; best = n; } }
		planes.push([best, 1-s.deep*(.35+.9*r())]);
	}
	for (let i = 0; i < s.bites; i++) { const R = .45+.5*r(), n = any(); bites.push([n, .80+R*.80, R]); }
	const k = mix(34, 9, worn);                                 // how sharp the edges are
	const raw = d => {
		let sum = Math.exp(-k*1.04);
		for (const [n, at] of planes) { const c = dot(n, d); if (c > .12) sum += Math.exp(-k*at/c); }
		let t = -Math.log(sum)/k;
		for (const [n, at, R] of bites) {
			const b = dot(n, d)*at, q = b*b-at*at+R*R;
			if (b > 0 && q > 0) { const e = b-Math.sqrt(q), h = mix(.012, .09, worn), w = clamp(.5+.5*(t-e)/h); t = mix(t, e, w)-h*w*(1-w); }
		}
		const rough = mix(1, .45, worn);
		return t*(1+.05*noise(d, 1.7, s.seed)+rough*(.045*fbm(d, 4.5, 3, s.seed+20)-.030*Math.abs(noise(d, 6.5, s.seed+40))));
	};
	// Fit it into its size, and put its middle in the middle
	let lo = [9, 9, 9], hi = [-9, -9, -9];
	for (let i = 0; i < 4000; i++) {
		const y = 1-2*(i+.5)/4000, a = i*2.399963, q = Math.sqrt(1-y*y), d = [q*Math.cos(a), y, q*Math.sin(a)], t = raw(d);
		for (let j = 0; j < 3; j++) { lo[j] = Math.min(lo[j], d[j]*t); hi[j] = Math.max(hi[j], d[j]*t); }
	}
	const m = s.size.map((v, j) => v/(hi[j]-lo[j])), o = lo.map((v, j) => (v+hi[j])/2);
	return d => { const t = raw(d); return [(d[0]*t-o[0])*m[0], (d[1]*t-o[1])*m[1], (d[2]*t-o[2])*m[2]]; };
}

// --- the six sides: a place on a side in, a direction out. a goes right and b goes down in the picture ---
const Q = Math.PI/4, SIDES = [[[0, 0, -1], [0, -1, 0]], [[0, 0, 1], [0, -1, 0]], [[1, 0, 0], [0, 0, 1]], [[1, 0, 0], [0, 0, -1]], [[1, 0, 0], [0, -1, 0]], [[-1, 0, 0], [0, -1, 0]]]
	.map(([right, down]) => [right, down, cross(down, right)]);
export const TILE = 512, EDGE = 12;                             // pixels of one side, and the spare border around it
export function direction(side, a, b) {
	const [R, D, W] = SIDES[side], u = Math.tan(a*Q), v = Math.tan(b*Q);
	return unit([W[0]+u*R[0]+v*D[0], W[1]+u*R[1]+v*D[1], W[2]+u*R[2]+v*D[2]]);
}
/** The place in the whole picture (3 sides wide, 2 high), 0 to 1, measured from the top left. */
export const place = (side, a, b) => [(side%3+.5+a*(.5-EDGE/TILE))/3, ((side/3|0)+.5+b*(.5-EDGE/TILE))/2];

/** Triangles of a rock, with n steps along each side. at: the points, normal, right (the way a grows), uv. */
export function mesh(point, n) {
	const at = [], normal = [], right = [], uv = [], tris = [], e = Math.max(.012, .4/n);
	for (let side = 0; side < 6; side++) {
		const first = at.length;
		for (let j = 0; j <= n; j++) for (let i = 0; i <= n; i++) {
			const a = 2*i/n-1, b = 2*j/n-1, d = direction(side, a, b);
			// the same steps on every side, so that the light has no seam where two sides meet
			const x = unit(cross(Math.abs(d[1]) < .9 ? [0, 1, 0] : [1, 0, 0], d)), y = cross(d, x);
			const step = (v, s) => point(unit([d[0]+v[0]*s, d[1]+v[1]*s, d[2]+v[2]*s]));
			const px = step(x, e), mx = step(x, -e), py = step(y, e), my = step(y, -e);
			const N = unit(cross([px[0]-mx[0], px[1]-mx[1], px[2]-mx[2]], [py[0]-my[0], py[1]-my[1], py[2]-my[2]]));
			const p1 = point(direction(side, a+.01, b)), p0 = point(direction(side, a-.01, b));
			at.push(point(d)); normal.push(N); right.push(unit([p1[0]-p0[0], p1[1]-p0[1], p1[2]-p0[2]])); uv.push(place(side, a, b));
			if (i < n && j < n) { const c = first+j*(n+1)+i; tris.push([c, c+n+1, c+1], [c+1, c+n+1, c+n+2]); }
		}
	}
	return { at, normal, right, uv, tris };
}

// --- surfaces: a direction in; color (0 to 1), height and shine out ---
const grit = (d, k) => fbm(d, 14, 5, k), pits = (d, f, k) => { const [a] = cells(d, f, k); return 1-smooth(.12, .42, a); };
export const KINDS = [
	{ key: 'metal_ore', name: 'Metal ore', look: 'Rusty red and orange, with dark iron showing through.', shininess: 18, paint(d) {
		const g = grit(d, 100), patch = fbm(d, 2.2, 5, 110), fine = fbm(d, 9, 4, 120), hole = pits(d, 9, 130)*smooth(-.1, .25, noise(d, 2.5, 135));
		let c = mix3([.27, .125, .08], [.47, .225, .125], smooth(-.25, .25, patch+.4*g));
		c = mix3(c, [.64, .40, .21], smooth(.06, .28, fine+.35*patch)*.7);
		const iron = smooth(.10, .20, noise(d, 2.1, 140)+.6*fbm(d, 7, 3, 145));
		c = mix3(c, [.19, .17, .17], iron*.9);
		const k = (1+.9*g)*(1-.6*hole);
		return [c.map(v => v*k), .5*g+.25*fine-.55*hole-.25*iron, [.05+.35*iron, .04+.33*iron, .03+.33*iron]];
	} },
	{ key: 'carbon_ore', name: 'Carbon ore', look: 'Black as coal, in thin layers, with glossy broken faces.', shininess: 22, paint(d) {
		const g = grit(d, 200), bend = .25*noise(d, 1.6, 205), h = (d[1]*.94+d[0]*.3+bend)*13+fbm(d, 4, 3, 207), i = Math.floor(h), w = h-i, layer = hash(i, 3, 7, 210);
		const [, border, id] = cells(d, 7, 220), crack = 1-smooth(.02, .07, border), gloss = smooth(.45, .8, id)*(1-crack);
		const line = smooth(.0, .10, w)*smooth(.0, .10, 1-w), k = (.55+.7*layer)*(1+.9*g)*(1-.6*crack)*mix(.45, 1, line);
		return [[.105*k, .104*k, .112*k], .30*g+.35*layer+.25*line-.5*crack+.12*id, Array(3).fill((.12+.60*gloss)*(1+g)*line)];
	} },
	{ key: 'precious_metals', name: 'Precious metals', look: 'Dark stone with white quartz, and shiny gold in it.', shininess: 40, paint(d) {
		const g = grit(d, 300), c0 = mix3([.21, .205, .22], [.32, .31, .32], smooth(-.3, .3, fbm(d, 3, 4, 310)));
		const v = Math.max(vein(d, 1.15, .105, 320), .9*vein(d, 2.1, .055, 330));
		const nugget = smooth(.02, .14, fbm(d, 6.5, 3, 340)+.05)*smooth(.35, .8, v), thread = vein(d, 2.6, .028, 350)*smooth(-.1, .15, noise(d, 1.8, 355));
		const gold = Math.max(nugget, thread);
		let c = mix3(c0.map(q => q*(1+1.0*g)), [.74, .71, .66].map(q => q*(1+.35*g)), v);
		c = mix3(c, [.86, .56, .13].map(q => q*(1+.5*g)), gold);
		return [c, .5*g+.35*v+.3*gold, mix3(Array(3).fill(.05+.22*v), [1, .74, .30], gold)];
	} },
	{ key: 'metal_alloys', name: 'Metal alloys', look: 'Bare silver-gray metal, as in iron meteorites, with dark crust.', shininess: 30, paint(d) {
		// Iron and nickel that cool for a very long time grow flat crystals in four directions. Cut metal shows them as crossing lines
		const g = grit(d, 400), [, border, id] = cells(d, 1.5, 405), way = [[1, 1, 1], [1, 1, -1], [1, -1, 1], [-1, 1, 1]];
		const n = way[Math.floor(id*4)], m = way[(Math.floor(id*4)+1+(id*97%1 > .5))%4], line = (q, f, k) => { const h = dot(unit(q), d)*f+.06*noise(d, 5, k), i = Math.floor(h); return [hash(i, 1, 2, k), smooth(0, .16, h-i)*smooth(0, .16, 1-h+i)]; };
		const [a, ea] = line(n, 15, 410), [b, eb] = line(m, 13, 420), top = a > .5 ? a : b, edge = a > .5 ? ea : eb;
		const dent = pits(d, 3.2, 440), crust = smooth(.02, .16, fbm(d, 2.0, 5, 430)+.02+.10*dent);
		const metal = (.40+.24*top)*mix(.72, 1, edge)*mix(.75, 1, smooth(0, .05, border))*(1+.35*g);
		const c = mix3([metal*.98, metal, metal*1.04], [.10, .088, .08].map(q => q*(1+1.2*g)), crust);
		return [c, .16*g+.07*top+.07*edge+crust*(.30+.4*g)-.5*dent, mix3(Array(3).fill(.55+.35*top), [.06, .06, .06], crust)];
	} },
	{ key: 'rubbish', name: 'Rubbish', look: 'Plain gray stone and dust. Nothing in it.', shininess: 10, paint(d) {
		const g = grit(d, 500), [, border, id] = cells([d[0]+.12*noise(d, 5, 505), d[1]+.12*noise(d, 5, 506), d[2]], 4.2, 510), chip = smooth(.62, .66, id)*smooth(.04, .14, border);
		const dust = smooth(-.2, .3, fbm(d, 2.4, 4, 520)), hole = pits(d, 11, 530)*smooth(0, .3, noise(d, 3, 535));
		const k = (mix(.36, .48, dust)+chip*(id > .82 ? .11 : -.09))*(1+.85*g)*(1-.45*hole);
		return [[k*1.02, k, k*.965], .55*g+.18*chip-.45*hole, [.03, .03, .03]];
	} },
];

/** Paints one surface: color, shine and bumps, each as RGB bytes. */
export function surface(kind) {
	const w = 3*TILE, h = 2*TILE, color = Buffer.alloc(w*h*3), shine = Buffer.alloc(w*h*3), bumps = Buffer.alloc(w*h*3), high = new Float32Array(w*h);
	const half = TILE/2-EDGE, byte = v => Math.round(255*clamp(v));
	for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
		const side = (y/TILE|0)*3+(x/TILE|0), i = y*w+x;
		const [c, height, s] = kind.paint(direction(side, (x%TILE+.5-TILE/2)/half, (y%TILE+.5-TILE/2)/half));
		high[i] = height; for (let j = 0; j < 3; j++) { color[3*i+j] = byte(c[j]); shine[3*i+j] = byte(s[j]); }
	}
	for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
		const i = y*w+x, l = x%TILE ? i-1 : i, r = (x+1)%TILE ? i+1 : i, u = y%TILE ? i-w : i, d = (y+1)%TILE ? i+w : i;
		const n = unit([-(high[r]-high[l])*5, (high[d]-high[u])*5, 1]);   // red: to the right, green: up
		for (let j = 0; j < 3; j++) bumps[3*i+j] = byte(n[j]*.5+.5);
	}
	return { w, h, color, shine, bumps, shininess: kind.shininess };
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-30 - cs51: First version: the shapes and the stone surfaces of the mined rocks.
// 2026-12-30 - cs51: Finer steps for the normals of a coarse shape.
//------------------------------------------------------------------------------------/
