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
import { dds, half } from '../dds.mjs';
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
