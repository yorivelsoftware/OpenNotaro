const { app, BrowserWindow, ipcMain, dialog, Menu } = require('electron');
const { execFile } = require('node:child_process');
const fs = require('node:fs/promises');
const path = require('node:path');
const { Document, Packer, Paragraph, HeadingLevel, TextRun } = require('docx');

let window;
let saving = Promise.resolve();
const archive = () => path.join(app.getPath('userData'), 'Archivio-desktop.json');

function runEngine(request) {
  const name = process.platform === 'win32' ? 'OpenNotaroEngine.exe' : 'OpenNotaroEngine';
  const directory = app.isPackaged ? path.join(process.resourcesPath, 'engine') : path.join(__dirname, '../engine-bin');
  return new Promise((resolve, reject) => {
    const child = execFile(path.join(directory, name), [], {
      cwd: directory, timeout: 15000, windowsHide: true, maxBuffer: 8 * 1024 * 1024
    }, (error, output) => {
      if (error) return reject(new Error('Il motore di redazione non ha risposto.', { cause: error }));
      try {
        const response = JSON.parse(output);
        if (response?.error) reject(new Error(response.error));
        else resolve(response);
      } catch (problem) { reject(problem); }
    });
    child.stdin.on('error', () => {});
    child.stdin.end(JSON.stringify(request) + '\n');
  });
}

ipcMain.handle('engine', (_, request) => runEngine(request));
ipcMain.handle('archive:load', async () => {
  try {
    const data = JSON.parse(await fs.readFile(archive(), 'utf8'));
    if (!Array.isArray(data)) throw new Error('Formato archivio non valido.');
    return data;
  } catch (error) {
    if (error.code === 'ENOENT') return [];
    throw error;
  }
});
ipcMain.handle('archive:save', (_, drafts) => {
  const result = saving.catch(() => {}).then(async () => {
    await fs.mkdir(app.getPath('userData'), { recursive: true });
    const temporary = archive() + '.tmp';
    await fs.writeFile(temporary, JSON.stringify(drafts), { mode: 0o600 });
    await fs.rename(temporary, archive());
  });
  saving = result;
  return result;
});

ipcMain.handle('document:export', async (_, document) => {
  const { format, title, sections } = document;
  const destination = await dialog.showSaveDialog(window, {
    defaultPath: title.replace(/[<>:"/\\|?*\x00-\x1f]/g, '_') + '.' + format,
    filters: [{ name: format === 'pdf' ? 'PDF' : 'Documento Word', extensions: [format] }]
  });
  if (destination.canceled) return false;
  if (format === 'docx') {
    const children = sections.flatMap(({ heading, text }) => [
      ...(heading ? [new Paragraph({ text: heading, heading: HeadingLevel.HEADING_2 })] : []),
      ...text.split('\n').map(line => new Paragraph({ children: [new TextRun({ text: line, font: 'Courier New', size: 22 })] }))
    ]);
    const result = await Packer.toBuffer(new Document({ sections: [{ children }] }));
    await fs.writeFile(destination.filePath, result);
  } else {
    await fs.writeFile(destination.filePath, await window.webContents.printToPDF({ printBackground: true, pageSize: 'A4' }));
  }
  return true;
});

function createWindow() {
  window = new BrowserWindow({
    width: 1360, height: 900, minWidth: 850, minHeight: 590,
    title: 'OpenNotaro', backgroundColor: '#f0f3f5',
    icon: path.join(__dirname, 'icon.png'),
    webPreferences: { preload: path.join(__dirname, 'preload.cjs'), sandbox: true, contextIsolation: true, nodeIntegration: false }
  });
  window.webContents.setWindowOpenHandler(() => ({ action: 'deny' }));
  window.webContents.on('will-navigate', event => event.preventDefault());
  window.loadFile(path.join(__dirname, 'index.html'));
  let flushed = false;
  window.on('close', event => {
    if (flushed) return;
    event.preventDefault();
    window.webContents.send('flush-before-close');
  });
  const finishClose = (event, saved) => {
    if (!saved || event.sender !== window.webContents) return;
    flushed = true;
    window.close();
  };
  ipcMain.on('archive:close', finishClose);
  window.on('closed', () => ipcMain.removeListener('archive:close', finishClose));
}

app.whenReady().then(() => {
  Menu.setApplicationMenu(Menu.buildFromTemplate([
    { label: 'OpenNotaro', submenu: [{ role: 'quit', label: 'Esci' }] },
    { label: 'Modifica', submenu: ['undo', 'redo', 'cut', 'copy', 'paste', 'selectAll'].map(role => ({ role })) }
  ]));
  createWindow();
  app.on('activate', () => { if (!BrowserWindow.getAllWindows().length) createWindow(); });
});
app.on('window-all-closed', () => app.quit());
