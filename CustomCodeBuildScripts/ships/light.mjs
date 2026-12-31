// Cameras and light: what can be seen from where. For the pictures (pictures.mjs) and the soft shadows in the textures (paint.mjs).
import { apply, cross, dot, sub, triangles, unit } from './kit.mjs';

/** The pose of a part at a frame of its animation. Moves in a straight line between two keys, which is close enough here. */
function pose(keys, frame) {
	if (frame <= keys[0][0]) return keys[0][1];
	for (let i = 1; i < keys.length; i++) if (frame <= keys[i][0]) { const t = (frame-keys[i-1][0])/(keys[i][0]-keys[i-1][0]); return keys[i][1].map((v, k) => keys[i-1][1][k]*(1-t)+v*t); }
	return keys.at(-1)[1];
}

/** All triangles of a ship, with the landing gear and the door of the mouth moved: 0 is up or closed, 1 is down or open. */
export function scene(parts, gear, scoop) {
	const out = [];
	for (const p of parts) {
		const m = p.keys ? pose(p.keys, p.name.startsWith('gear') ? gear*96 : 120+scoop*72) : null;
		for (const t of triangles(p.faces)) out.push(m ? { ...t, at: t.at.map(v => apply(m, v)), normal: t.normal.map(v => unit(sub(apply(m, v), apply(m, [0, 0, 0])))), part: p.name, own: t.at } : { ...t, part: p.name, own: t.at });
	}
	return out;
}

/** A view along `dir` (from the eye to the ship). far > 0: the eye is that many meters away, 0: no perspective. */
export function camera(dir, center, w, h, meters, far = 0, up = [0, 1, 0]) {
	const f = unit(dir), r = unit(cross(f, Math.abs(dot(f, up)) > .99 ? [0, 0, -1] : up)), u = cross(r, f), k = w/meters;
	return p => { const d = sub(p, center), z = dot(d, f), q = far ? far/(far+z) : 1; return [w/2+dot(d, r)*k*q, h/2-dot(d, u)*k*q, far ? -q : z]; };
}

export function raster(list, view, w, h, put) {
	const depth = new Float32Array(w*h).fill(1e9);
	list.forEach((t, n) => {
		const [a, b, c] = t.at.map(view), area = (b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1]); if (Math.abs(area) < 1e-9) return;
		const y1 = Math.min(h-1, Math.ceil(Math.max(a[1], b[1], c[1]))), x1 = Math.min(w-1, Math.ceil(Math.max(a[0], b[0], c[0]))), x0 = Math.max(0, Math.floor(Math.min(a[0], b[0], c[0])));
		for (let y = Math.max(0, Math.floor(Math.min(a[1], b[1], c[1]))); y <= y1; y++) for (let x = x0; x <= x1; x++) {
			const q = ((x-a[0])*(c[1]-a[1])-(c[0]-a[0])*(y-a[1]))/area, r = ((b[0]-a[0])*(y-a[1])-(x-a[0])*(b[1]-a[1]))/area, p = 1-q-r;
			if (p < -1e-6 || q < -1e-6 || r < -1e-6) continue;
			const z = p*a[2]+q*b[2]+r*c[2], i = y*w+x; if (z >= depth[i]) continue;
			depth[i] = z; if (put) put(i, n, p, q, r);
		}
	});
	return depth;
}

/** Whether a direction can be seen from a place, by a picture of depths from there: seen(x, y, z) is 0 or 1. */
export function shadow(list, from, size) {
	const f = unit(from.map(v => -v)), r = unit(cross(f, Math.abs(f[1]) > .99 ? [0, 0, -1] : [0, 1, 0])), u = cross(r, f), k = size/34, depth = raster(list, camera(f, [0, 0, 0], size, size, 34), size, size);
	return (x, y, z) => { const i = Math.round(size/2-(x*u[0]+y*u[1]+z*u[2])*k)*size+Math.round(size/2+(x*r[0]+y*r[1]+z*r[2])*k); return depth[i] < x*f[0]+y*f[1]+z*f[2]-.05 ? 0 : 1; };
}

/** Light from all sides: how much of the sky can be seen from a place on a surface, 0 to 1. The sky is a little brighter above. */
export function skylight(list, count, size) {
	const skies = Array.from({ length: count }, (_, i) => { const y = 1-2*(i+.5)/count, a = i*2.399963, r = Math.sqrt(1-y*y), d = [r*Math.cos(a), y, r*Math.sin(a)]; return { x: d[0], y, z: d[2], seen: shadow(list, d, size), bright: .775+.225*y }; });
	return (p, n) => {
		const x = p[0]+n[0]*.06, y = p[1]+n[1]*.06, z = p[2]+n[2]*.06; let sky = 0, all = 0;
		for (const q of skies) { const c = q.x*n[0]+q.y*n[1]+q.z*n[2]; if (c > 0) { all += c; if (q.seen(x, y, z)) sky += c*q.bright; } }
		return sky/all;
	};
}
