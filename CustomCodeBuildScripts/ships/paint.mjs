// Spreads the surface of a ship out flat, and paints it: the textures of the game.
//
// All three detail levels share one set of textures, each with a part of its own. So one paint job of the buyer fits all of them.
import { cross, dot, sub, unit } from './kit.mjs';
import { scene, skylight } from './light.mjs';

/**
 * The buyer's three colors in a pattern. The game's table (src/scenegraph/ColorMap.cpp) has four parts: white, then the three colors.
 * These are the middles of their parts. Between two neighbors the game blends, so an edge may run softly from one to the other.
 */
export const BUYER = [.375, .625, .875];

const GAP = 2;                                                  // pixels between two patches

/** Puts neighboring faces that look the same way into one patch, and lays the patch flat. */
function patches(parts, share) {
	const out = [];
	for (const part of parts) {
		const { faces } = part, normals = faces.map(f => { let n = [0, 0, 0]; f.at.forEach((p, i) => { const q = f.at[(i+1)%f.at.length], c = cross(p, q); for (let k = 0; k < 3; k++) n[k] += c[k]; }); return unit(n); });
		const key = p => p.map(v => Math.round(v*1000)).join(), edges = new Map(), done = new Uint8Array(faces.length);
		faces.forEach((f, i) => f.at.forEach((p, k) => { const e = [key(p), key(f.at[(k+1)%f.at.length])].sort().join('|'); if (!edges.has(e)) edges.set(e, []); edges.get(e).push(i); }));
		faces.forEach((f, first) => {
			if (done[first] || f.material === 'glass') return;
			const N = normals[first], own = [first]; done[first] = 1;
			for (let at = 0; at < own.length; at++) { const g = faces[own[at]]; g.at.forEach((p, k) => { for (const j of edges.get([key(p), key(g.at[(k+1)%g.at.length])].sort().join('|'))) if (!done[j] && faces[j].material === f.material && dot(normals[j], N) > .8) { done[j] = 1; own.push(j); } }); }
			// Across is along the ship where that is possible, so that lines run straight
			const along = Math.abs(N[2]) > .9 ? [1, 0, 0] : [0, 0, 1], d = dot(along, N); let U = unit([along[0]-d*N[0], along[1]-d*N[1], along[2]-d*N[2]]), V = cross(N, U);
			const size = () => { let a = [1e9, 1e9, -1e9, -1e9]; for (const j of own) for (const p of faces[j].at) { const u = dot(p, U), v = dot(p, V); a = [Math.min(a[0], u), Math.min(a[1], v), Math.max(a[2], u), Math.max(a[3], v)]; } return a; };
			let b = size(); if (b[2]-b[0] < b[3]-b[1]) { [U, V] = [V, U.map(v => -v)]; b = size(); }
			out.push({ part, own, U, V, from: [b[0], b[1]], wide: b[2]-b[0], high: b[3]-b[1], share });
		});
	}
	return out;
}

/** Finds a place for each patch in a square of `size` pixels, as large as possible. Returns pixels for each meter. */
function pack(all, size) {
	const fits = k => {
		const list = all.map(c => ({ c, w: Math.ceil(c.wide*k*c.share)+2*GAP, h: Math.ceil(c.high*k*c.share)+2*GAP })).sort((a, b) => b.h-a.h || b.w-a.w), shelves = []; let top = 0;
		for (const q of list) {
			if (q.w > size) return false;
			let s = shelves.find(r => r.x+q.w <= size); if (!s) { s = { y: top, x: 0 }; top += q.h; if (top > size) return false; shelves.push(s); }
			q.c.x = s.x+GAP; q.c.y = s.y+GAP; q.c.k = k*q.c.share; s.x += q.w;
		}
		return true;
	};
	let low = 1, high = 400; for (let i = 0; i < 24; i++) { const mid = (low+high)/2; if (fits(mid)) low = mid; else high = mid; }
	fits(low); return low;
}

/**
 * Gives every face its place in the texture, and paints. levels: the parts of each detail level, the finest first.
 * look(place, normal, material, part, light) returns { color, shine, glow, tint, tint2 }, the last two for the two paint jobs, as
 * [which of the buyer's colors, how much]. BUYER holds the values for the first, and
 * height(place, normal, material, part) how far something stands out, in meters.
 */
export function paint(levels, { look, height, shares = [1, .36, .2], size = 2048 }) {
	const all = [];
	levels.forEach((parts, i) => {
		const light = skylight(scene(parts, 1, 1), i ? 48 : 96, 1024), own = patches(parts, shares[i]);
		const shift = parts.map(p => p.keys ? p.keys.at(-1)[1] : null);
		for (const c of own) {
			c.light = light; c.move = shift[parts.indexOf(c.part)];
			const N = cross(c.U, c.V); let most = 0;                // patches that nobody can see get little space
			for (const j of c.own) { const at = c.part.faces[j].at, mid = [0, 1, 2].map(k => at.reduce((t, p) => t+p[k], 0)/at.length); for (const p of [mid, ...at.map(q => q.map((v, k) => v*.8+mid[k]*.2))]) most = Math.max(most, light(place(c.move, p), turn(c.move, N))); }
			if (most < .03) c.share *= .12;
		}
		all.push(...own);
	});
	const k = pack(all, size), n = size*size;
	const map = { color: new Uint8Array(3*n), shine: new Uint8Array(3*n), glow: new Uint8Array(3*n), light: new Uint8Array(3*n), bumps: new Uint8Array(3*n), tint: new Uint8Array(4*n), tint2: new Uint8Array(4*n) }, full = new Uint8Array(n);
	const byte = v => Math.max(0, Math.min(255, Math.round(255*v)));
	for (const c of all) {
		const { U, V } = c, spot = p => [c.x+(dot(p, U)-c.from[0])*c.k, c.y+(c.high-(dot(p, V)-c.from[1]))*c.k];
		for (const j of c.own) {
			const f = c.part.faces[j]; f.uv = f.at.map(p => { const [x, y] = spot(p); return [x/size, 1-y/size]; });
			let fn = [0, 0, 0]; f.at.forEach((p, i) => { const q = cross(p, f.at[(i+1)%f.at.length]); for (let m = 0; m < 3; m++) fn[m] += q[m]; }); fn = unit(fn);
			for (let t = 1; t+1 < f.at.length; t++) {
				const P = [f.at[0], f.at[t], f.at[t+1]], [a, b, d] = P.map(spot), area = (b[0]-a[0])*(d[1]-a[1])-(d[0]-a[0])*(b[1]-a[1]); if (Math.abs(area) < 1e-6) continue;
				const reach = P.map((_, i) => { const [p, q] = [[b, d], [d, a], [a, b]][i]; return 1.6*Math.hypot(p[0]-q[0], p[1]-q[1])/Math.abs(area); });   // a little over the edge
				for (let y = Math.max(0, Math.floor(Math.min(a[1], b[1], d[1])-2)); y <= Math.min(size-1, Math.max(a[1], b[1], d[1])+2); y++) for (let x = Math.max(0, Math.floor(Math.min(a[0], b[0], d[0])-2)); x <= Math.min(size-1, Math.max(a[0], b[0], d[0])+2); x++) {
					const px = x+.5, py = y+.5, q = ((px-a[0])*(d[1]-a[1])-(d[0]-a[0])*(py-a[1]))/area, r = ((b[0]-a[0])*(py-a[1])-(px-a[0])*(b[1]-a[1]))/area, s = 1-q-r, i = y*size+x;
					const inside = s >= 0 && q >= 0 && r >= 0; if (!inside && (s < -reach[0] || q < -reach[1] || r < -reach[2])) continue;
					if (full[i] >= (inside ? 2 : 1)) continue; full[i] = inside ? 2 : 1;
					const p = [0, 1, 2].map(m => s*P[0][m]+q*P[1][m]+r*P[2][m]), shade = c.light(place(c.move, p), turn(c.move, fn)), e = .5/c.k;
					const o = look(p, fn, f.material, c.part.name, shade), to = (w, m) => height([p[0]+w[0]*m, p[1]+w[1]*m, p[2]+w[2]*m], fn, f.material, c.part.name);
					const bump = unit([-(to(U, e)-to(U, -e))/(2*e), -(to(V, e)-to(V, -e))/(2*e), 1]);
					for (let m = 0; m < 3; m++) { map.color[3*i+m] = byte(o.color[m]); map.shine[3*i+m] = byte(o.shine); map.glow[3*i+m] = byte(o.glow[m]); map.light[3*i+m] = byte(.12+.88*Math.min(1, shade*1.25)); map.bumps[3*i+m] = byte(.5+.5*bump[m]); }
					for (const name of ['tint', 'tint2']) { map[name][4*i] = map[name][4*i+1] = map[name][4*i+2] = byte(o[name][0]); map[name][4*i+3] = byte(o[name][1]); }
				}
			}
		}
	}
	// The gaps take the color beside them, for the smaller sizes of the picture
	for (let round = 0; round < 8; round++) {
		const add = []; for (let y = 1; y < size-1; y++) for (let x = 1; x < size-1; x++) { const i = y*size+x; if (!full[i]) for (const j of [i-1, i+1, i-size, i+size]) if (full[j]) { add.push([i, j]); break; } }
		for (const [i, j] of add) { full[i] = 1; for (const name in map) { const w = name.startsWith('tint') ? 4 : 3; for (let m = 0; m < w; m++) map[name][w*i+m] = map[name][w*j+m]; } }
	}
	for (let i = 0; i < n; i++) if (!full[i]) { map.bumps[3*i] = map.bumps[3*i+1] = 128; map.bumps[3*i+2] = 255; }
	return { size, perMeter: k, patches: all.length, ...map };
}

const place = (m, p) => m ? [m[0]*p[0]+m[1]*p[1]+m[2]*p[2]+m[3], m[4]*p[0]+m[5]*p[1]+m[6]*p[2]+m[7], m[8]*p[0]+m[9]*p[1]+m[10]*p[2]+m[11]] : p;
const turn = (m, n) => m ? [m[0]*n[0]+m[1]*n[1]+m[2]*n[2], m[4]*n[0]+m[5]*n[1]+m[6]*n[2], m[8]*n[0]+m[9]*n[1]+m[10]*n[2]] : n;

// ---- helpers for look() and height() ----

export const hash = (a, b, c = 0) => { let h = Math.imul(a|0, 374761393)+Math.imul(b|0, 668265263)+Math.imul(c|0, 2147483647-91); h = Math.imul(h^h>>>13, 1274126177); return ((h^h>>>16)>>>0)/4294967296; };
export const step = (a, b, v) => { const t = Math.max(0, Math.min(1, (v-a)/(b-a))); return t*t*(3-2*t); };
export const mix = (a, b, t) => a.map((v, i) => v*(1-t)+b[i]*t);
/** Soft chance: 0 to 1, changes within about 1/scale meters. */
export function noise(x, y, z) {
	const X = Math.floor(x), Y = Math.floor(y), Z = Math.floor(z), f = v => v*v*(3-2*v), a = f(x-X), b = f(y-Y), c = f(z-Z), l = (p, q, t) => p+(q-p)*t, g = (i, j, k) => hash(X+i, Y+j, (Z+k)*31+7);
	return l(l(l(g(0, 0, 0), g(1, 0, 0), a), l(g(0, 1, 0), g(1, 1, 0), a), b), l(l(g(0, 0, 1), g(1, 0, 1), a), l(g(0, 1, 1), g(1, 1, 1), a), b), c);
}
export const cloud = (x, y, z) => .5*noise(x, y, z)+.3*noise(2.1*x+9, 2.1*y, 2.1*z)+.2*noise(4.3*x, 4.3*y+5, 4.3*z);
/** Plates in rows, like bricks: how far it is to the next joint, and a number by chance for each plate. */
export function plates(a, b, long, wide) {
	const j = Math.floor(b/wide), A = a+hash(j, 5)*long, i = Math.floor(A/long); let x = A-i*long, l = long, id = hash(i, j, 3); const y = b-j*wide;
	if (id > .55) { l = long/2; if (x > l) { x -= l; id = hash(i, j, 4); } }
	return { gap: Math.min(x, l-x, y, wide-y), id };
}
const FONT = { H: '10001100011000111111100011000110001', E: '11111100001000011110100001000011111', T: '11111001000010000100001000010000100', R: '11110100011000111110101001001010001', O: '01110100011000110001100011000101110', D: '11110100011000110001100011000111110', N: '10001110011010110011100011000110001', 1: '00100011000010000100001000010001110', 2: '01110100010000100010001000100011111', 3: '11110000010000101110000010000111110', 4: '00010001100101010010111110001000010' };
/** Whether (x, y) is on a letter. The text starts at 0, 0 at the lower left, with letters of the height `high`. */
export function lettering(text, x, y, high) {
	const s = high/7, c = Math.floor(x/s/6), i = Math.floor(x/s-c*6), j = 6-Math.floor(y/s); if (c < 0 || c >= text.length || i > 4 || j < 0 || j > 6) return false;
	return (FONT[text[c]] ?? '')[j*5+i] === '1';
}
