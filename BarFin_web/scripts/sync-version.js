/* eslint-disable @typescript-eslint/no-require-imports */
const fs = require('node:fs');
const path = require('node:path');

const pubspecPath = path.resolve(
  __dirname,
  '..',
  '..',
  'BarFin_mobile',
  'pubspec.yaml',
);
const outputPath = path.resolve(__dirname, '..', 'src', 'config', 'version.json');

if (!fs.existsSync(pubspecPath)) {
  if (fs.existsSync(outputPath)) {
    console.log('pubspec.yaml not found; using existing version.json');
    process.exit(0);
  }
  throw new Error(`Could not find ${pubspecPath} and no existing ${outputPath} found`);
}

const pubspec = fs.readFileSync(pubspecPath, 'utf8');
const versionLine = pubspec.match(/^version:\s*['"]?([^'"\s+#]+)(?:\+\d+)?['"]?\s*(?:#.*)?$/m);

if (!versionLine || !/^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?$/.test(versionLine[1])) {
  throw new Error(`Could not read a valid version from ${pubspecPath}`);
}

const version = `v${versionLine[1]}`;
fs.mkdirSync(path.dirname(outputPath), { recursive: true });
fs.writeFileSync(outputPath, `${JSON.stringify({ version }, null, 2)}\n`);
console.log(`Synced BarFin version ${version}`);
