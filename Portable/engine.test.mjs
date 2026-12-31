import { execFileSync } from 'node:child_process';
import assert from 'node:assert/strict';
import test from 'node:test';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const path = join(dirname(fileURLToPath(import.meta.url)), 'engine-bin',
  process.platform === 'win32' ? 'OpenNotaroEngine.exe' : 'OpenNotaroEngine');
function request(data) {
  const env = { ...process.env };
  if (process.platform === 'win32') {
    for (const key of Object.keys(env)) {
      if (key.toLowerCase() === 'path') delete env[key];
    }
    env.Path = join(env.SystemRoot || 'C:\\Windows', 'System32');
  }
  return JSON.parse(execFileSync(path, [], {
    input: JSON.stringify(data) + '\n', encoding: 'utf8', cwd: dirname(path), timeout: 15000, env
  }));
}

test('Espone tutti e sei i modelli', () => {
  const catalog = request({ action: 'catalog' });
  assert.deepEqual(catalog.models.map(model => model.id), ['sale', 'donation', 'division', 'mortgage', 'easement', 'family']);
  assert.ok(catalog.initialPerson.address);
  assert.ok(catalog.models.every(model => model.sections.find(section => section.id === 'parties')));
});

test('Il motore genera testo e controlli per ogni modello', () => {
  const catalog = request({ action: 'catalog' });
  const records = { participants: [], properties: [], details: catalog.initialDetails };
  for (const kind of catalog.models.map(model => model.id)) {
    const data = { action: 'render', kind, records };
    if (kind === 'sale') {
      data.special = [{ id: '1487D73D-A86F-4623-90DE-C629B525CC2A', kind: 'extra',
        answers: { detail1: 'Condizione particolare', detail2: 'Clausola verificata' } }];
    } else {
      data.rows = { freeClause: [{ id: '1487D73D-A86F-4623-90DE-C629B525CC2A', answers: { text: 'Clausola verificata' } }] };
    }
    const result = request(data);
    assert.ok(result.find(section => section.id === 'parties').issues.length > 0, kind);
    assert.match(result.find(section => section.id === (kind === 'sale' ? 'special' : 'clauses')).text, /Clausola verificata/, kind);
  }
  assert.ok(request({ action: 'municipalities', query: 'Caprauna' }).some(place => place.code === 'B692'));
});
