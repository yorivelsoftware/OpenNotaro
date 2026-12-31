const { contextBridge, ipcRenderer } = require('electron');
contextBridge.exposeInMainWorld('openNotaro', {
  engine: data => ipcRenderer.invoke('engine', data),
  load: () => ipcRenderer.invoke('archive:load'),
  save: drafts => ipcRenderer.invoke('archive:save', drafts),
  export: data => ipcRenderer.invoke('document:export', data),
  close: callback => ipcRenderer.on('flush-before-close', async () => {
    ipcRenderer.send('archive:close', await callback());
  })
});
