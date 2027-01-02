// Building blocks for ships made by script: shapes, and the .dae file that the game reads.
//
// Directions are those of the game, in meters: x to the right, y up, and the bow at -z. A shape is a list of flat faces, each with
// a material. paint.mjs gives every corner its place in the texture.

export const sub = (a, b) => [a[0]-b[0], a[1]-b[1], a[2]-b[2]];
export const dot = (a, b) => a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
export const cross = (a, b) => [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]];
export const unit = a => { const l = Math.hypot(...a) || 1; return [a[0]/l, a[1]/l, a[2]/l]; };
const middle = list => { const m = [0, 0, 0]; for (const p of list) for (let i = 0; i < 3; i++) m[i] += p[i]/list.length; return m; };

// Matrices: 16 numbers, row by row
export const move = (x, y, z) => [1, 0, 0, x, 0, 1, 0, y, 0, 0, 1, z, 0, 0, 0, 1];
export const turnX = deg => { const c = Math.cos(deg*Math.PI/180), s = Math.sin(deg*Math.PI/180); return [1, 0, 0, 0, 0, c, -s, 0, 0, s, c, 0, 0, 0, 0, 1]; };
export const turnZ = deg => { const c = Math.cos(deg*Math.PI/180), s = Math.sin(deg*Math.PI/180); return [c, -s, 0, 0, s, c, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]; };
export const times = (a, b) => Array.from({ length: 16 }, (_, i) => { let t = 0; for (let k = 0; k < 4; k++) t += a[(i>>2)*4+k]*b[k*4+i%4]; return t; });
export const apply = (m, [x, y, z]) => [m[0]*x+m[1]*y+m[2]*z+m[3], m[4]*x+m[5]*y+m[6]*z+m[7], m[8]*x+m[9]*y+m[10]*z+m[11]];

/** A face that looks away from the point `from`, whatever way round its corners are. */
function face(corners, material, from) {
	let n = [0, 0, 0];                                          // Newell: right for faces with more than three corners too
	corners.forEach((p, i) => { const q = corners[(i+1)%corners.length]; n[0] += (p[1]-q[1])*(p[2]+q[2]); n[1] += (p[2]-q[2])*(p[0]+q[0]); n[2] += (p[0]-q[0])*(p[1]+q[1]); });
	if (Math.hypot(...n) < 1e-9) return [];
	if (dot(n, sub(middle(corners), from)) < 0) corners = [...corners].reverse();
	return [{ at: corners, material }];
}

/** A skin over rings of points, one behind the other, closed at both ends. */
export function loft(rings, material, { open = false, inside = false } = {}) {
	const out = [];
	for (let i = 0; i+1 < rings.length; i++) {
		const a = rings[i], b = rings[i+1], c = middle([...a, ...b]);
		for (let k = 0; k < a.length; k++) { const j = (k+1)%a.length; out.push(...face([a[k], a[j], b[j], b[k]], material, c)); }
	}
	if (!open) for (const [end, next] of [[rings[0], rings[1]], [rings.at(-1), rings.at(-2)]]) out.push(...face(end, material, middle(next)));
	return inside ? out.map(f => ({ ...f, at: [...f.at].reverse() })) : out;
}

/** A ring with eight corners across the ship at z: half as wide as w, from y = low to high, with corners cut by c. */
export const oct = (z, w, high, low, c, x = 0) => [[w-c, high], [w, high-c], [w, low+c], [w-c, low], [c-w, low], [-w, low+c], [-w, high-c], [c-w, high]].map(([a, b]) => [x+a, b, z]);
/** A round ring around the line through (x, y) along z. */
export const round = (z, r, x, y, n) => Array.from({ length: n }, (_, i) => { const a = 2*Math.PI*(i+.5)/n; return [x+r*Math.cos(a), y+r*Math.sin(a), z]; });

export const box = (x, y, z, wide, high, long, material, cut = .08) => {
	const w = wide/2, h = high/2, l = long/2, c = Math.min(cut, w*.9, h*.9, l*.9);
	return loft([oct(z-l, w-c, y+h-c, y-h+c, c*.5, x), oct(z-l+c, w, y+h, y-h, c, x), oct(z+l-c, w, y+h, y-h, c, x), oct(z+l, w-c, y+h-c, y-h+c, c*.5, x)], material);
};
export const tube = (x, y, z0, z1, r, n, material, cut = 0) => loft(cut ? [round(z0, r-cut, x, y, n), round(z0+cut, r, x, y, n), round(z1-cut, r, x, y, n), round(z1, r-cut, x, y, n)] : [round(z0, r, x, y, n), round(z1, r, x, y, n)], material);
/** A side view, corners as [z, y], as thick as from x0 to x1. */
export const plate = (side, x0, x1, material) => loft([side.map(([z, y]) => [x0, y, z]), side.map(([z, y]) => [x1, y, z])], material);
/** An open pipe that gets wider: a nozzle along +z, from r0 at 0 to r1 at `long`. */
export const nozzle = (r0, r1, long, n, metal, hot) => [
	...loft([round(-long*.15, r0*1.05, 0, 0, n), round(long, r1, 0, 0, n)], metal, { open: true }),
	...loft([round(long*.12, r0*.85, 0, 0, n), round(long, r1*.9, 0, 0, n)], metal, { open: true, inside: true }),
	...round(long, r1, 0, 0, n).flatMap((p, k, all) => { const q = all[(k+1)%n], s = ([x, y, z]) => [x*.9, y*.9, z]; return face([p, q, s(q), s(p)], metal, [0, 0, 0]); }),
	...face(round(long*.12, r0*.86, 0, 0, n), hot, [0, 0, -9]),
];

export const placed = (faces, m) => faces.map(f => ({ ...f, at: f.at.map(p => apply(m, p)) }));
export const mirrored = faces => faces.map(f => ({ ...f, at: f.at.map(([x, y, z]) => [-x, y, z]).reverse() }));
export const both = faces => [...faces, ...mirrored(faces)];

/** The matrix of an empty object at a place, whose +z points to `to`. */
export function looking(place, to, scale = 1) {
	const z = unit(to), x = unit(cross(Math.abs(z[1]) > .9 ? [0, 0, 1] : [0, 1, 0], z)), y = cross(z, x);
	return [0, 1, 2].flatMap(i => [x[i]*scale, y[i]*scale, z[i]*scale, place[i]]).concat(0, 0, 0, 1);
}

/** Triangles with a normal at each corner. Neighbors that differ by less than 40 degrees are shaded as one round face. */
export function triangles(faces) {
	const flat = faces.map(f => { const [a, b, c] = f.at; let n = cross(sub(b, a), sub(c, a)); if (Math.hypot(...n) < 1e-9 && f.at[3]) n = cross(sub(c, a), sub(f.at[3], a)); return unit(n); });
	const around = new Map(), key = p => p.map(v => Math.round(v*1000)).join();
	faces.forEach((f, i) => f.at.forEach(p => { const k = key(p); if (!around.has(k)) around.set(k, []); around.get(k).push(i); }));
	const out = [];
	faces.forEach((f, i) => {
		const n = f.at.map(p => { const t = [0, 0, 0]; for (const j of around.get(key(p))) if (dot(flat[i], flat[j]) > .766) for (let k = 0; k < 3; k++) t[k] += flat[j][k]; return unit(t); });
		for (let k = 1; k+1 < f.at.length; k++) out.push({ material: f.material, at: [f.at[0], f.at[k], f.at[k+1]], normal: [n[0], n[k], n[k+1]], uv: f.uv && [f.uv[0], f.uv[k], f.uv[k+1]] });
	});
	return out;
}

/**
 * The .dae file. parts: { name, faces, keys? } with keys as [frame, matrix], 24 frames a second. points: { name, matrix }.
 * Blender's way up (z) is used, because all other ships of the game have it.
 */
export function dae(parts, points = []) {
	const up = [1, 0, 0, 0, 0, 0, -1, 0, 0, 1, 0, 0, 0, 0, 0, 1], num = v => +v.toFixed(5)+0, m = a => times(up, a).map(num).join(' ');
	const used = [...new Set(parts.flatMap(p => p.faces.map(f => f.material)))];
	const source = (id, list, names) => `<source id="${id}"><float_array id="${id}-array" count="${list.length*names.length}">${list.map(v => v.map(num).join(' ')).join(' ')}</float_array><technique_common><accessor source="#${id}-array" count="${list.length}" stride="${names.length}">${names.map(n => `<param name="${n}" type="float"/>`).join('')}</accessor></technique_common></source>`;
	const geometry = parts.map(({ name, faces }) => {
		const at = [], normal = [], uv = [], ids = [new Map(), new Map(), new Map()], skin = faces.some(f => f.uv), put = (list, map, v) => { const k = v.map(num).join(); if (!map.has(k)) { map.set(k, list.length); list.push(v); } return map.get(k); };
		const groups = new Map(); for (const t of triangles(faces)) { if (!groups.has(t.material)) groups.set(t.material, []); groups.get(t.material).push(...t.at.flatMap((p, i) => [put(at, ids[0], p), put(normal, ids[1], t.normal[i]), ...(skin ? [put(uv, ids[2], t.uv ? t.uv[i] : [0, 0])] : [])])); }
		const id = name+'-mesh';
		return `<geometry id="${id}" name="${name}"><mesh>${source(id+'-at', at, ['X', 'Y', 'Z'])}${source(id+'-normal', normal, ['X', 'Y', 'Z'])}${skin ? source(id+'-uv', uv, ['S', 'T']) : ''}<vertices id="${id}-vertices"><input semantic="POSITION" source="#${id}-at"/></vertices>`
			+[...groups].map(([mat, p]) => `<triangles material="${mat}-material" count="${p.length/(skin ? 9 : 6)}"><input semantic="VERTEX" source="#${id}-vertices" offset="0"/><input semantic="NORMAL" source="#${id}-normal" offset="1"/>${skin ? `<input semantic="TEXCOORD" source="#${id}-uv" offset="2" set="0"/>` : ''}<p>${p.join(' ')}</p></triangles>`).join('\n')+'</mesh></geometry>';
	});
	const moving = parts.filter(p => p.keys).map(({ name, keys }) => {
		const id = name+'-moves', list = (key, type, values, stride, param) => `<source id="${id}-${key}"><${type}_array id="${id}-${key}-array" count="${values.length}">${values.join(' ')}</${type}_array><technique_common><accessor source="#${id}-${key}-array" count="${keys.length}" stride="${stride}">${param}</accessor></technique_common></source>`;
		return `<animation id="${id}">${list('time', 'float', keys.map(k => num(k[0]/24)), 1, '<param name="TIME" type="float"/>')}${list('pose', 'float', keys.flatMap(k => times(up, k[1]).map(num)), 16, '<param name="TRANSFORM" type="float4x4"/>')}${list('way', 'Name', keys.map(() => 'LINEAR'), 1, '<param name="INTERPOLATION" type="name"/>')}`
			+`<sampler id="${id}-sampler"><input semantic="INPUT" source="#${id}-time"/><input semantic="OUTPUT" source="#${id}-pose"/><input semantic="INTERPOLATION" source="#${id}-way"/></sampler><channel source="#${id}-sampler" target="${name}/transform"/></animation>`;
	});
	const node = (name, matrix, inside = '') => `<node id="${name}" name="${name}" type="NODE"><matrix sid="transform">${m(matrix)}</matrix>${inside}</node>`;
	const shown = parts.map(p => node(p.name, p.keys ? p.keys[0][1] : move(0, 0, 0), `<instance_geometry url="#${p.name}-mesh"><bind_material><technique_common>${[...new Set(p.faces.map(f => f.material))].map(u => `<instance_material symbol="${u}-material" target="#${u}-material"/>`).join('')}</technique_common></bind_material></instance_geometry>`));
	return `<?xml version="1.0" encoding="utf-8"?>
<COLLADA xmlns="http://www.collada.org/2005/11/COLLADASchema" version="1.4.1">
<asset><contributor><authoring_tool>CustomCodeBuildScripts/ships</authoring_tool></contributor><unit name="meter" meter="1"/><up_axis>Z_UP</up_axis></asset>
<library_effects>${used.map(u => `<effect id="${u}-effect"><profile_COMMON><technique sid="common"><lambert><diffuse><color>0.8 0.8 0.8 1</color></diffuse></lambert></technique></profile_COMMON></effect>`).join('')}</library_effects>
<library_materials>${used.map(u => `<material id="${u}-material" name="${u}"><instance_effect url="#${u}-effect"/></material>`).join('')}</library_materials>
<library_geometries>${geometry.join('\n')}</library_geometries>
${moving.length ? `<library_animations>${moving.join('\n')}</library_animations>` : ''}
<library_visual_scenes><visual_scene id="Scene" name="Scene">
${[...shown, ...points.map(p => node(p.name, p.matrix))].join('\n')}
</visual_scene></library_visual_scenes>
<scene><instance_visual_scene url="#Scene"/></scene>
</COLLADA>
`;
}
