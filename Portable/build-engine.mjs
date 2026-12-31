import { execFileSync } from 'node:child_process';
import { copyFileSync, existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const portable = dirname(fileURLToPath(import.meta.url));
const sources = resolve(portable, '../Sources/OpenNotaro');
const output = join(portable, 'engine-bin');
mkdirSync(output, { recursive: true });

const models = [
  'FieldDefinition', 'RecordBindings', 'NotarialData', 'SaleSchema', 'SaleData', 'SaleText',
  'SaleSpecialCases', 'GuidedDeed', 'GuidedDeedChecks', 'GuideCatalog', 'DonationDivisionGuides',
  'MortgageEasementGuides', 'FamilyGuide'
];
const executable = join(output, process.platform === 'win32' ? 'OpenNotaroEngine.exe' : 'OpenNotaroEngine');
const swift = execFileSync('swiftc', ['-print-target-info'], { encoding: 'utf8' });
const target = JSON.parse(swift);
const flags = ['-module-cache-path', resolve(portable, '../.build/module-cache')];
if (process.platform === 'linux') flags.push('-static-stdlib');
if (process.platform === 'darwin') {
  const toolchain = dirname(dirname(execFileSync('xcrun', ['--find', 'swiftc'], { encoding: 'utf8' }).trim()));
  const legacy = join(toolchain, 'include/swift/module.modulemap');
  const modern = join(toolchain, 'include/swift/bridging.modulemap');
  if ([legacy, modern].every(file => existsSync(file) && /^module SwiftBridging\b/m.test(readFileSync(file, 'utf8')))) {
    const empty = resolve(portable, '../.build/empty-swift-modulemap');
    const overlay = resolve(portable, '../.build/portable-overlay.json');
    mkdirSync(dirname(empty), { recursive: true });
    writeFileSync(empty, '');
    writeFileSync(overlay, JSON.stringify({
      version: 0,
      roots: [{ type: 'file', name: legacy, 'external-contents': empty }]
    }));
    flags.push('-vfsoverlay', overlay, '-Xcc', '-ivfsoverlay', '-Xcc', overlay);
  }
}
execFileSync('swiftc', ['-O', '-D', 'OPENNOTARO_PORTABLE', ...flags, ...models.map(name => join(sources, name + '.swift')),
  join(portable, 'Engine/Bridge.swift'), '-o', executable], { stdio: 'inherit' });

if (process.platform === 'win32') {
  const searchPath = Object.entries(process.env)
    .filter(([name]) => name.toLowerCase() === 'path').flatMap(([, value]) => value.split(';'));
  const paths = [...target.paths.runtimeLibraryPaths, ...searchPath];
  const runtime = paths.find(dir => dir && existsSync(join(dir, 'swiftCore.dll')));
  if (!runtime) throw new Error('Runtime Swift per Windows non trovato.');
  for (const file of readdirSync(runtime)) {
    if (/\.dll$/i.test(file)) copyFileSync(join(runtime, file), join(output, file));
  }
}
copyFileSync(join(sources, 'Resources/Comuni.tsv'), join(output, 'Comuni.tsv'));
