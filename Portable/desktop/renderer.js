'use strict';

const $ = id => document.getElementById(id);
const api = window.openNotaro;
const clone = data => structuredClone(data);
const uuid = () => crypto.randomUUID().toUpperCase();
let catalog, drafts, current, section, result = [], revision = 0, pending, archiveWritable = false;
const expanded = new Set();

function element(tag, value = '', properties = {}) {
  const node = document.createElement(tag);
  node.textContent = value;
  return Object.assign(node, properties);
}

function button(label, action) {
  const node = element('button', label, { type: 'button' });
  node.addEventListener('click', action);
  return node;
}

function status(message) { $('status').textContent = message; }
function fail(error) { status(error.message); }
function model() { return catalog.models.find(item => item.id === current?.kind); }
function active() { return model()?.sections.find(item => item.id === section); }
function allowed(gate, values) { return !gate || gate.values.includes(values[gate.key] ?? ''); }
function labelFor(person) { return [person.surname, person.givenName].filter(Boolean).join(' ') || 'Soggetto senza nome'; }
function assetLabel(asset) { return asset.description || [asset.cadastralTown, asset.sheet, asset.parcel].filter(Boolean).join(' · ') || 'Immobile da identificare'; }

async function save() {
  if (!archiveWritable) return false;
  try {
    clearTimeout(pending);
    await api.save(drafts);
    status('Salvato su questo computer');
    return true;
  } catch (error) { fail(error); return false; }
}

function update(rebuild = false) {
  status('Salvataggio…');
  clearTimeout(pending);
  pending = setTimeout(() => { save(); renderText(); }, 280);
  if (rebuild) renderFields();
}

function input(container, key, label, values, options = {}) {
  const wrapper = element('label', label + (options.required ? ' *' : ''));
  let control;
  if (options.choices) {
    control = element('select');
    const placeholder = new Option('Seleziona', '');
    placeholder.disabled = options.fixed === true;
    control.add(placeholder);
    for (const item of options.choices) {
      const pair = typeof item === 'string' ? [item, item] : [item.label, item.id];
      control.add(new Option(...pair));
    }
    const value = values[key];
    if (value && !Array.from(control.options).some(option => option.value === value)) {
      control.add(new Option('Valore da ricollegare', value));
    }
    control.value = value ?? '';
    control.addEventListener('change', () => {
      if (control.value) values[key] = control.value;
      else delete values[key];
      update(true);
    });
  } else {
    control = element(options.long ? 'textarea' : 'input', '', { value: values[key] ?? '', placeholder: options.hint ?? '' });
    control.addEventListener('input', () => { values[key] = control.value; update(); });
  }
  wrapper.append(control);
  if (options.hint) wrapper.append(element('small', options.hint));
  container.append(wrapper);
  return control;
}

function fields(container, schema, values) {
  for (const field of schema.filter(item => allowed(item.gate, values))) {
    let choices;
    if (field.kind === 'choice') choices = field.options;
    if (field.kind === 'property') choices = current.records.properties.map(asset => ({ id: asset.id, label: assetLabel(asset) }));
    if (['party', 'seller', 'buyer'].includes(field.kind)) {
      choices = current.records.participants.filter(person => {
        const mode = current.subjects[person.id]?.presence || 'appearing';
        return field.kind === 'party' ? mode !== 'fileOnly'
          : person.role === field.kind && ['appearing', 'represented'].includes(mode);
      }).map(person => ({
        id: person.id,
        label: person.representation?.subjectName || labelFor(person)
      }));
    }
    input(container, field.id, field.label, values, {
      choices, required: field.required, long: field.kind === 'prose',
      hint: field.hint ?? ({ date: 'gg/mm/aaaa', amount: 'es. 145.000,00', fraction: 'es. 1/2' })[field.kind]
    });
  }
}

function disclosure(label, id) {
  const card = element('details', '', { open: expanded.has(id) });
  card.append(element('summary', label));
  card.addEventListener('toggle', () => {
    if (card.open) expanded.add(id);
    else expanded.delete(id);
  });
  return card;
}

function textFields(container, values, pairs) {
  for (const [key, label] of pairs) input(container, key, label, values);
}

function address(container, values) {
  textFields(container, values, [['street', 'Via o località'], ['number', 'Numero civico'], ['town', 'Comune'],
    ['province', 'Provincia'], ['postcode', 'CAP']]);
}

function municipalities(container, person) {
  const list = element('select');
  list.hidden = true;
  list.setAttribute('aria-label', 'Comuni trovati');
  let serial = 0, matches = [];
  const search = input(container, 'birthPlace', 'Comune di nascita', person);
  search.addEventListener('input', async () => {
    const query = ++serial;
    if (search.value.trim().length < 2) { list.hidden = true; return; }
    try {
      const response = await api.engine({ action: 'municipalities', query: search.value });
      if (query !== serial || !list.isConnected) return;
      matches = response;
      list.replaceChildren(new Option('Seleziona il comune', ''));
      matches.forEach((place, index) => list.add(new Option(place.name + ' (' + place.province + ')', index)));
      list.hidden = !matches.length;
    } catch (error) { fail(error); }
  });
  list.addEventListener('change', () => {
    if (!list.value) return;
    const place = matches[Number(list.value)];
    Object.assign(person, { birthPlace: place.name, birthProvince: place.province, birthPlaceCode: place.code });
    update(true);
  });
  container.append(list);
}

function records(container) {
  const details = current.records.details;
  const heading = disclosure('Dati dell’atto e dello studio', 'details');
  textFields(heading, details, [['notary', 'Nome del notaio'], ['date', 'Data dell’atto (gg/mm/aaaa)'],
    ['seat', 'Sede notarile'], ['district', 'Distretto'], ['repertoire', 'Repertorio'], ['collection', 'Raccolta']]);
  input(heading, 'notarySex', 'Qualifica', details, { fixed: true, choices: [{ id: 'male', label: 'Notaio' }, { id: 'female', label: 'Notaia' }] });
  address(heading, details.office);
  container.append(heading, button('Aggiungi soggetto', () => {
    const person = { ...clone(catalog.initialPerson), id: uuid() };
    current.records.participants.push(person);
    expanded.add(person.id);
    update(true);
  }));
  for (const person of current.records.participants) {
    const card = disclosure(labelFor(person), person.id);
    textFields(card, person, [['givenName', 'Nome'], ['surname', 'Cognome'], ['birthDate', 'Data di nascita (gg/mm/aaaa)']]);
    municipalities(card, person);
    textFields(card, person, [['birthProvince', 'Provincia di nascita'], ['birthPlaceCode', 'Codice catastale di nascita']]);
    input(card, 'sex', 'Sesso anagrafico', person, { choices: [{ id: 'male', label: 'Maschile' }, { id: 'female', label: 'Femminile' }] });
    address(card, person.address);
    textFields(card, person, [['fiscalCode', 'Codice fiscale'], ['civilStatus', 'Stato civile'], ['maritalRegime', 'Regime patrimoniale'],
      ['profession', 'Professione'], ['nationality', 'Cittadinanza'], ['roleDetail', 'Precisazione del ruolo']]);
    card.append(button('Calcola codice fiscale', async () => {
      try {
        const code = await api.engine({ action: 'fiscal', person });
        if (!code) { status('Completa nome, nascita, sesso e codice catastale.'); return; }
        person.fiscalCode = code;
        update(true);
      } catch (error) { fail(error); }
    }));
    input(card, 'role', 'Ruolo', person, { fixed: true, choices: catalog.roles });
    const subject = current.subjects[person.id] ??= { presence: 'appearing', authority: '', note: '' };
    input(card, 'presence', 'Presenza nell’atto', subject, { fixed: true, choices: catalog.presence });
    if (subject.presence === 'represented') {
      input(card, 'representative', 'Comparente che rappresenta', subject, { choices: current.records.participants
        .filter(item => item.id !== person.id && (current.subjects[item.id]?.presence ?? 'appearing') === 'appearing')
        .map(item => ({ id: item.id, label: labelFor(item) })) });
      input(card, 'authority', 'Titolo ed estremi dei poteri', subject, { long: true });
    } else if (['appearing', 'mentioned'].includes(subject.presence)) {
      input(card, 'note', 'Precisazione in comparizione o ragione della menzione', subject, { long: true });
    }
    if (!person.representation) {
      card.append(button('Indica ente o persona rappresentata', () => {
        person.representation = clone(catalog.initialRepresentation);
        update(true);
      }));
    } else {
      const rep = person.representation;
      input(card, 'kind', 'Titolo della rappresentanza', rep, { fixed: true, choices: catalog.representationKinds });
      input(card, 'subjectKind', 'Tipo di rappresentato', rep, { fixed: true, choices: [{ id: 'individual', label: 'Persona' }, { id: 'organization', label: 'Ente' }] });
      textFields(card, rep, [['subjectName', 'Nome o denominazione'], ['subjectTaxCode', 'Codice fiscale del rappresentato'],
        ['vatNumber', 'Partita IVA'], ['registerReference', 'Iscrizione al registro'], ['authority', 'Fonte dei poteri'],
        ['authorityDate', 'Data del titolo'], ['authorityReference', 'Estremi del titolo']]);
      address(card, rep.subjectAddress);
      card.append(button('Rimuovi rappresentanza', () => { delete person.representation; update(true); }));
    }
    card.append(button('Rimuovi soggetto', () => {
      current.records.participants = current.records.participants.filter(item => item.id !== person.id);
      delete current.subjects[person.id];
      update(true);
    }));
    container.append(card);
  }
}

function properties(container) {
  container.append(button('Aggiungi immobile', () => {
    const asset = { ...clone(catalog.initialProperty), id: uuid() };
    current.records.properties.push(asset);
    expanded.add(asset.id);
    update(true);
  }));
  for (const asset of current.records.properties) {
    const card = disclosure(assetLabel(asset), asset.id);
    input(card, 'kind', 'Tipo di immobile', asset, { fixed: true, choices: [{ id: 'building', label: 'Fabbricato' }, { id: 'land', label: 'Terreno' }] });
    textFields(card, asset, [['description', 'Descrizione'], ['cadastralTown', 'Comune catastale'], ['cadastralCode', 'Codice catastale'],
      ['section', 'Sezione'], ['sheet', 'Foglio'], ['parcel', 'Particella'], ['subaltern', 'Subalterno'], ['category', 'Categoria o qualità'],
      ['grade', 'Classe'], ['consistency', 'Consistenza'], ['surface', 'Superficie'],
      ...(asset.kind === 'building' ? [['floor', 'Piano'], ['unit', 'Interno'], ['cadastralIncome', 'Rendita catastale']]
        : [['dominicalIncome', 'Reddito dominicale'], ['agriculturalIncome', 'Reddito agrario']]),
      ['right', 'Diritto'], ['share', 'Quota'], ['boundaries', 'Confini']]);
    address(card, asset.location);
    card.append(button('Rimuovi immobile', () => {
      current.records.properties = current.records.properties.filter(item => item.id !== asset.id);
      delete current.assets[asset.id];
      delete current.technical[asset.id];
      update(true);
    }));
    container.append(card);
  }
}

function renderTable(container, table, entries, remove) {
  entries.forEach((row, index) => {
    const card = disclosure(table.singular + ' ' + (index + 1), row.id);
    fields(card, table.inputs, row.answers);
    card.append(button('Rimuovi voce', () => {
      remove(row.id);
      update(true);
    }));
    container.append(card);
  });
}

function renderFields() {
  const container = $('fields');
  const definition = active();
  container.replaceChildren();
  if (!definition) { container.append(element('h1', 'Apri una bozza o crea un atto')); return; }
  container.append(element('h1', definition.title), element('div', '', { id: 'checks' }));
  if (section === 'parties') records(container);
  if (section === 'assets') properties(container);
  if (current.kind === 'sale' && ['assets', 'technical'].includes(section)) {
    for (const asset of current.records.properties) {
      const card = disclosure((section === 'assets' ? 'Destinazione · ' : 'Verifiche · ') + assetLabel(asset), section + asset.id);
      const source = section === 'assets' ? current.assets : current.technical;
      const schema = section === 'assets' ? catalog.saleAsset : asset.kind === 'building' ? catalog.saleBuilding : catalog.saleLand;
      fields(card, schema, source[asset.id] ??= {});
      container.append(card);
    }
  }
  const values = current.answers[section] ??= {};
  fields(container, definition.inputs, values);
  for (const table of definition.tables.filter(item => allowed(item.gate, values))) {
    const rows = current.rows[table.id] ??= [];
    container.append(element('h3', table.title), button('Aggiungi voce', () => {
      const row = { id: uuid(), answers: {} };
      rows.push(row);
      expanded.add(row.id);
      update(true);
    }));
    renderTable(container, table, rows, id => { current.rows[table.id] = rows.filter(row => row.id !== id); });
  }
  if (definition.clauses.length) {
    const label = element('label', 'Aggiungi clausola');
    const options = element('select');
    options.add(new Option('Seleziona una clausola', ''));
    definition.clauses.forEach(clause => options.add(new Option(clause.title, clause.id)));
    label.append(options);
    container.append(label);
    options.addEventListener('change', () => {
      if (!options.value) return;
      const row = { id: uuid(), answers: {} };
      if (current.kind === 'sale') current.special.push({ ...row, kind: options.value });
      else (current.rows[options.value] ??= []).push(row);
      expanded.add(row.id);
      update(true);
    });
    for (const clause of definition.clauses) {
      const entries = current.kind === 'sale' ? current.special.filter(row => row.kind === clause.id) : current.rows[clause.id] ?? [];
      renderTable(container, { ...clause, singular: clause.title }, entries, id => {
        if (current.kind === 'sale') current.special = current.special.filter(row => row.id !== id);
        else current.rows[clause.id] = entries.filter(row => row.id !== id);
      });
    }
  }
  const local = current.overrides[section];
  if (local !== undefined) {
    input(container, section, 'Testo personalizzato della sezione', current.overrides, { long: true });
    container.append(button('Ripristina testo guidato', () => {
      delete current.overrides[section];
      update(true);
    }));
  } else {
    container.append(button('Modifica testo della sezione', () => {
      current.overrides[section] = result.find(item => item.id === section)?.text ?? '';
      update(true);
    }));
  }
  showChecks();
}

function showChecks() {
  const control = $('checks');
  if (!control) return;
  control.replaceChildren();
  const issues = result.find(item => item.id === section)?.issues ?? [];
  if (!issues.length) return;
  const panel = element('details', '', { className: 'notice' });
  panel.append(element('summary', issues.length + ' dati da completare o verificare'));
  const list = element('ul');
  issues.forEach(issue => list.append(element('li', issue)));
  panel.append(list);
  control.append(panel);
}

function renderNav() {
  $('drafts').replaceChildren(...drafts.map(item => {
    const node = button(item.title, () => { openDraft(item); });
    if (item === current) node.setAttribute('aria-current', 'true');
    return node;
  }));
  $('sections').replaceChildren(...(model()?.sections ?? []).map(item => {
    const count = result.find(entry => entry.id === item.id)?.issues.length;
    const node = button(item.title + (count ? ' · ' + count : ''), () => {
      section = item.id;
      renderNav();
      renderFields();
    });
    if (item.id === section) node.setAttribute('aria-current', 'true');
    return node;
  }));
  for (const id of ['word', 'pdf', 'save']) $(id).disabled = !current;
}

function documentText() {
  if (!current) return [];
  let article = 0;
  const reference = [current.records.details.repertoire && 'Repertorio n. ' + current.records.details.repertoire,
    current.records.details.collection && 'Raccolta n. ' + current.records.details.collection].filter(Boolean).join('  ·  ');
  const document = [{ heading: 'REPUBBLICA ITALIANA', text: model().title.toUpperCase() + (reference ? '\n\n' + reference : '') }];
  for (const item of model().sections) {
    const text = current.overrides[item.id] ?? result.find(entry => entry.id === item.id)?.text ?? '';
    if (!text && !item.heading) continue;
    document.push({ heading: item.heading ? 'Articolo ' + (++article) + ' · ' + item.heading : '', text });
  }
  return document;
}

async function renderText() {
  const serial = ++revision;
  if (!current) return;
  try {
    const next = await api.engine({ ...current, action: 'render' });
    if (serial !== revision) return;
    result = next;
    $('paper').replaceChildren(...documentText().flatMap(({ heading, text }, index) => [
      ...(heading ? [element(index === 0 ? 'h1' : 'h2', heading)] : []),
      element('p', text)
    ]));
    renderNav();
    showChecks();
  } catch (error) { fail(error); }
}

function openDraft(document) {
  current = document;
  section = model().sections[0].id;
  result = [];
  expanded.clear();
  expanded.add('details');
  renderNav();
  renderFields();
  renderText();
}

function createDraft(kind, title) {
  const document = {
    id: uuid(), kind: kind.id, title: title.trim() || kind.title,
    records: { details: clone(catalog.initialDetails), participants: [], properties: [] },
    answers: {}, subjects: {}, rows: {}, assets: {}, technical: {}, special: [], overrides: {}
  };
  drafts.unshift(document);
  $('gallery').close();
  openDraft(document);
  save();
}

async function exportDocument(format) {
  if (!current) return;
  await renderText();
  try {
    if (await api.export({ format, title: current.title, sections: documentText() })) status('Documento esportato');
  } catch (error) { fail(error); }
}

async function start() {
  try {
    [catalog, drafts] = await Promise.all([api.engine({ action: 'catalog' }), api.load()]);
    archiveWritable = true;
    $('models').replaceChildren(...catalog.models.map(kind => button(kind.title, () => createDraft(kind, $('name').value))));
    $('new').onclick = () => { $('name').value = ''; $('gallery').showModal(); };
    $('cancel').onclick = () => $('gallery').close();
    $('save').onclick = () => save();
    $('word').onclick = () => exportDocument('docx');
    $('pdf').onclick = () => exportDocument('pdf');
    if (drafts.length) openDraft(drafts[0]);
    else { renderNav(); renderFields(); $('gallery').showModal(); }
  } catch (error) { fail(error); }
}

api.close(() => archiveWritable ? save() : true);
start();
