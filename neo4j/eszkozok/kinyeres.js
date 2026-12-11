// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// A dolgozat vázának táblázatait (relációk, attribútumok, fogalmak) JSON-ba írja a séma generálásához.
// Használat (a projekt gyökeréből): node neo4j/eszkozok/kinyeres.js <kimeneti-mappa>
const fs = require('fs');
const path = require('path');
const ki = process.argv[2] || '.';
const src = fs.readFileSync(path.join(__dirname, '..', '..', 'dolgozat', 'eszkozok', 'dolgozat.js'), 'utf8');
const get = (n) => eval(src.match(new RegExp('const ' + n + ' = (\\[[\\s\\S]*?\\n\\])'))[1]);
const o = { relaciok: get('relaciok'), attributumok: get('attributumok'), relTulajdonsagok: get('relTulajdonsagok'), fogalmak: get('fogalmak').map((r) => [r[0], r[1]]) };
fs.writeFileSync(path.join(ki, 'onto.json'), JSON.stringify(o, null, 1));
console.log('kész:', path.join(ki, 'onto.json'));
