// Writes the mined rocks (rocks.mjs) as models that the game reads: data/models/misc/mined_rocks/.
//
//    node export.mjs            Run it again after a change of rocks.mjs, and commit the files
//
// For each shape three meshes, finer and coarser. For each kind three textures: color, shine and bumps. And for each
// pair a .model file, mined_<kind>_<number of the shape>, which src/MinedPiece.cpp asks for.
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { KINDS, SHAPES, mesh, shape, surface } from './rocks.mjs';

const folder = path.join(path.dirname(fileURLToPath(import.meta.url)), '../../data/models/misc/mined_rocks');
// steps along each of the six sides of a rock, and how large it may be on the screen, in pixels
const DETAIL = [['far', 5, 40], ['middle', 11, 150], ['near', 24, 1000]];

/** A mesh as an OBJ file. Its v counts from the bottom. */
function obj(m) {
	const f = (v, n) => v.map(x => +x.toFixed(n)).join(' ');
	return '# Made by CustomCodeBuildScripts/mined-rocks/export.mjs\n'+m.at.map(p => 'v '+f(p, 4)).join('\n')+'\n'+m.uv.map(([u, v]) => 'vt '+f([u, 1-v], 5)).join('\n')
		+'\n'+m.normal.map(n => 'vn '+f(n, 3)).join('\n')+'\n'+m.tris.map(t => 'f '+t.map(i => `${i+1}/${i+1}/${i+1}`).join(' ')).join('\n')+'\n';
}

/** How much a shape must be scaled to have a volume of one cubic meter. The game makes it as large as its weight needs. */
function toOneCubicMeter(point) {
	const m = mesh(point, 48); let six = 0;
	for (const t of m.tris) { const [a, b, c] = t.map(i => m.at[i]); six += a[0]*(b[1]*c[2]-b[2]*c[1])+a[1]*(b[2]*c[0]-b[0]*c[2])+a[2]*(b[0]*c[1]-b[1]*c[0]); }
	return Math.cbrt(6/Math.abs(six));
}

/** Half the size: four pixels become one. */
function half({ w, h, rgb }) {
	const W = Math.max(1, w>>1), H = Math.max(1, h>>1), out = Buffer.alloc(W*H*3);
	for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) for (let c = 0; c < 3; c++) {
		let t = 0;
		for (const [i, j] of [[0, 0], [1, 0], [0, 1], [1, 1]]) t += rgb[3*(Math.min(h-1, 2*y+j)*w+Math.min(w-1, 2*x+i))+c];
		out[3*(y*W+x)+c] = Math.round(t/4);
	}
	return { w: W, h: H, rgb: out };
}

/** One size as DXT1: for each 4 x 4 pixels two colors, and for each pixel which mix of them. */
function dxt1({ w, h, rgb }) {
	const out = Buffer.alloc(Math.ceil(w/4)*Math.ceil(h/4)*8); let at = 0;
	const pack = c => { const q = (v, n) => Math.max(0, Math.min(n, Math.round(v*n/255))); return q(c[0], 31)<<11|q(c[1], 63)<<5|q(c[2], 31); };
	const open = v => [(v>>11)*255/31, (v>>5&63)*255/63, (v&31)*255/31];
	for (let by = 0; by < h; by += 4) for (let bx = 0; bx < w; bx += 4) {
		const px = [], mid = [0, 0, 0];
		for (let y = 0; y < 4; y++) for (let x = 0; x < 4; x++) { const i = 3*(Math.min(h-1, by+y)*w+Math.min(w-1, bx+x)), p = [rgb[i], rgb[i+1], rgb[i+2]]; px.push(p); for (let c = 0; c < 3; c++) mid[c] += p[c]/16; }
		let axis = [1, 1.1, .9];                                // the direction in which the colors differ most
		for (let n = 0; n < 6; n++) {
			const next = [0, 0, 0];
			for (const p of px) { const d = [p[0]-mid[0], p[1]-mid[1], p[2]-mid[2]], k = d[0]*axis[0]+d[1]*axis[1]+d[2]*axis[2]; for (let c = 0; c < 3; c++) next[c] += k*d[c]; }
			const l = Math.hypot(...next); if (l < 1e-6) break; axis = next.map(v => v/l);
		}
		const l = Math.hypot(...axis), along = px.map(p => ((p[0]-mid[0])*axis[0]+(p[1]-mid[1])*axis[1]+(p[2]-mid[2])*axis[2])/l);
		const lo = Math.min(...along)*.94, hi = Math.max(...along)*.94;
		let a = pack(mid.map((m, c) => m+axis[c]/l*hi)), b = pack(mid.map((m, c) => m+axis[c]/l*lo));
		if (a < b) [a, b] = [b, a];
		const A = open(a), B = open(b), mixes = [A, B, A.map((v, c) => (2*v+B[c])/3), A.map((v, c) => (v+2*B[c])/3)];
		let bits = 0;
		if (a !== b) px.forEach((p, i) => { let best = 0, far = 1e9; mixes.forEach((m, k) => { const d = (p[0]-m[0])**2+(p[1]-m[1])**2+(p[2]-m[2])**2; if (d < far) { far = d; best = k; } }); bits |= best<<2*i; });
		out.writeUInt16LE(a, at); out.writeUInt16LE(b, at+2); out.writeUInt32LE(bits>>>0, at+4); at += 8;
	}
	return out;
}

/** A picture with all its smaller sizes, as a DDS file. */
function dds(picture) {
	const sizes = [dxt1(picture)]; let p = picture;
	while (p.w > 1 || p.h > 1) { p = half(p); sizes.push(dxt1(p)); }
	const head = Buffer.alloc(128); head.write('DDS ');
	[[4, 124], [8, 0xA1007], [12, picture.h], [16, picture.w], [20, sizes[0].length], [28, sizes.length], [76, 32], [80, 4], [108, 0x401008]].forEach(([i, v]) => head.writeUInt32LE(v, i));
	head.write('DXT1', 84);
	return Buffer.concat([head, ...sizes]);
}

fs.mkdirSync(folder, { recursive: true });
const write = (name, data) => fs.writeFileSync(path.join(folder, name), data);
const only = process.argv[2];                                   // this program starts itself once for each kind, all at the same time
if (!only) for (const k of KINDS) spawn(process.execPath, [fileURLToPath(import.meta.url), k.key], { stdio: 'inherit' }).on('exit', code => { if (code) process.exitCode = 1; });
if (!only) SHAPES.forEach((s, i) => { const as = shape(s), k = toOneCubicMeter(as), point = d => as(d).map(v => v*k); for (const [name, n] of DETAIL) write(`rock_${i+1}_${name}.obj`, obj(mesh(point, n))); });
for (const k of KINDS.filter(q => q.key === only)) {
	const s = surface(k), picture = rgb => ({ w: s.w, h: s.h, rgb });
	write(k.key+'_diff.dds', dds(picture(s.color)));
	write(k.key+'_spec.dds', dds(half(picture(s.shine))));
	write(k.key+'_norm.dds', dds(picture(s.bumps)));
	SHAPES.forEach((_, i) => write(`mined_${k.key}_${i+1}.model`, `version 2
# Made by CustomCodeBuildScripts/mined-rocks/export.mjs

material "rock" {
	shader "multi"
	texture diffuse  "${k.key}_diff.dds"
	texture specular "${k.key}_spec.dds"
	texture normal   "${k.key}_norm.dds"
	specular 1.0 1.0 1.0
	shininess ${k.shininess}
}
${DETAIL.map(([name, , pixels]) => `
lod ${pixels} {
	mesh "rock_${i+1}_${name}.obj"
}
`).join('')}`));
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-30 - cs51: First version: writes the rocks as models for the game.
// 2026-12-30 - cs51: Makes the kinds of rock at the same time.
// 2026-12-30 - cs52: Every shape has a volume of one cubic meter.
//------------------------------------------------------------------------------------/
