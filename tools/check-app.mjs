// Finds hand-written colours, times, curves and font sizes in an app. Run: node tools/check-app.mjs <app folder>
import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';
const folder = process.argv[2];
if (!folder) { console.error('Usage: node tools/check-app.mjs <app folder>'); process.exit(2); }
const rules = [
    [/["']#[0-9a-fA-F]{3,8}["']/, 'colour: use a Tokens role'],
    [/\bduration:\s*[1-9]\d*/, 'time: use Tokens.duration*'],
    [/Easing\.(?!BezierSpline)[A-Z]\w*/, 'curve: use Tokens.moveCurve'],
    [/font\.pixelSize:\s*\d/, 'text size: use TextLabel.styleName'],
];
let found = 0;
for (const name of readdirSync(folder, { recursive: true })) {
    if (!name.endsWith('.qml') || /(^|[\\/])(build|components)[\\/]/.test(name)) continue;
    readFileSync(join(folder, name), 'utf8').split('\n').forEach((line, i) => {
        for (const [pattern, why] of rules) if (pattern.test(line)) { ++found; console.log(`${name}:${i + 1}: ${why}`); }
    });
}
console.log(found ? `${found} to check` : 'Nothing written by hand');
process.exit(found ? 1 : 0);
