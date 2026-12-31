// Writes the ships made by script as models that the game reads: data/models/ships/<name>/.
//
//    node export.mjs            Run it again after a change of a ship, and commit the files. About a minute
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { dds, half } from '../dds.mjs';
import { dae, triangles } from './kit.mjs';
import { paint } from './paint.mjs';
import { png } from './png.mjs';
import * as heterodon from './heterodon.mjs';

for (const s of [heterodon]) {
	const folder = path.join(path.dirname(fileURLToPath(import.meta.url)), '../../data/models/ships', s.NAME), write = (name, data) => fs.writeFileSync(path.join(folder, name), data);
	fs.mkdirSync(folder, { recursive: true });
	const levels = [0, 1, 2].map(i => s.ship(i)), skin = paint(levels, s), w = skin.size, picture = rgb => ({ w, h: w, rgb });
	console.log(`${s.NAME}: ${skin.patches} patches, ${skin.perMeter.toFixed(0)} pixels for each meter`);
	write(`${s.NAME}_diff.dds`, dds(picture(skin.color)));
	write(`${s.NAME}_spec.dds`, dds(half(picture(skin.shine))));
	write(`${s.NAME}_glow.dds`, dds(half(picture(skin.glow))));
	write(`${s.NAME}_ambient.dds`, dds(half(picture(skin.light))));
	write(`${s.NAME}_norm.png`, png(w, w, skin.bumps, 3));
	const small = rgba => { const h = w/2, out = Buffer.alloc(4*h*h); for (let y = 0; y < h; y++) for (let x = 0; x < h; x++) for (let c = 0; c < 4; c++) out[4*(y*h+x)+c] = c === 3 ? (rgba[4*(2*y*w+2*x)+3]+rgba[4*(2*y*w+2*x+1)+3]+rgba[4*((2*y+1)*w+2*x)+3]+rgba[4*((2*y+1)*w+2*x+1)+3])/4 : rgba[4*(2*y*w+2*x)+c]; return png(h, h, out, 4); };
	write('pattern01.png', small(skin.tint)); write('pattern02.png', small(skin.tint2));

	['hi', 'mid', 'low'].forEach((name, i) => {
		// Own names in each level: every copy of a model finds its moving parts by name, and would move only the first of the same name.
		// All painted faces are one material, "hull"
		const parts = levels[i].map(p => ({ ...p, name: i ? `${p.name}_${name}` : p.name, faces: p.faces.map(f => ({ ...f, material: f.material === 'glass' ? 'glass' : 'hull' })) }));
		write(`${s.NAME}_${name}.dae`, dae(parts, i ? [] : s.points()));
		console.log(`${s.NAME}_${name}: ${parts.reduce((t, p) => t+triangles(p.faces).length, 0)} triangles`);
	});
	write(`${s.NAME}_coll.dae`, dae(s.collision()));
	write(`${s.NAME}_shield.dae`, dae(s.shield()));
	write(`${s.NAME}_shield.model`, `version 2\n\nlod 100 {\n\tmesh "${s.NAME}_shield.dae"\n}\n`);
	const { color, shine, shininess } = s.MATERIALS.glass, rgb = c => c.map(v => v.toFixed(3)).join(' ');
	write(`${s.NAME}.model`, `version 2
# Made by CustomCodeBuildScripts/ships/export.mjs

material "hull" {
	shader "multi"
	diffuse 1.0 1.0 1.0
	specular 1.0 1.0 1.0
	shininess 35

	texture diffuse  "${s.NAME}_diff.dds"
	texture specular "${s.NAME}_spec.dds"
	texture normal   "${s.NAME}_norm.png"
	texture glow     "${s.NAME}_glow.dds"
	texture ambient  "${s.NAME}_ambient.dds"

	use_patterns
}

material "glass" {
	shader "multi"
	diffuse ${rgb(color)}
	specular ${rgb([shine, shine, shine])}
	shininess ${shininess}
}

${[['hi', 300], ['mid', 150], ['low', 50]].map(([name, pixels]) => `lod ${pixels} {\n\tmesh "${s.NAME}_${name}.dae"\n}\n`).join('\n')}
${Object.entries(s.MOVES).map(([name, [a, b]]) => `anim "${name}" ${a} ${b}`).join('\n')}

collision "${s.NAME}_coll.dae"
`);
}
