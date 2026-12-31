// Writes the ships made by script as models that the game reads: data/models/ships/<name>/.
//
//    node export.mjs            Run it again after a change of a ship, and commit the files
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { dae, triangles } from './kit.mjs';
import * as heterodon from './heterodon.mjs';

for (const s of [heterodon]) {
	const folder = path.join(path.dirname(fileURLToPath(import.meta.url)), '../../data/models/ships', s.NAME), write = (name, text) => fs.writeFileSync(path.join(folder, name), text);
	fs.mkdirSync(folder, { recursive: true });
	['hi', 'mid', 'low'].forEach((name, i) => {
		// Own names in each level: every copy of a model finds its moving parts by name, and would move only the first of the same name
		const parts = s.ship(i).map(p => ({ ...p, name: i ? `${p.name}_${name}` : p.name }));
		write(`${s.NAME}_${name}.dae`, dae(parts, i ? [] : s.points()));
		console.log(`${s.NAME}_${name}: ${parts.reduce((t, p) => t+triangles(p.faces).length, 0)} triangles`);
	});
	write(`${s.NAME}_coll.dae`, dae(s.collision()));
	write(`${s.NAME}_shield.dae`, dae(s.shield()));
	write(`${s.NAME}_shield.model`, `version 2\n\nlod 100 {\n\tmesh "${s.NAME}_shield.dae"\n}\n`);
	const rgb = c => c.map(v => v.toFixed(3)).join(' ');
	write(`${s.NAME}.model`, `version 2
# Made by CustomCodeBuildScripts/ships/export.mjs

${Object.entries(s.MATERIALS).map(([name, m]) => `material "${name}" {
	shader "multi"
	diffuse ${rgb(m.color)}
	specular ${rgb([m.shine, m.shine, m.shine])}
	shininess ${m.shininess}${m.glow ? `\n\temissive ${rgb(m.glow)}` : ''}
}
`).join('\n')}
${[['hi', 300], ['mid', 150], ['low', 50]].map(([name, pixels]) => `lod ${pixels} {\n\tmesh "${s.NAME}_${name}.dae"\n}\n`).join('\n')}
${Object.entries(s.MOVES).map(([name, [a, b]]) => `anim "${name}" ${a} ${b}`).join('\n')}

collision "${s.NAME}_coll.dae"
`);
}
