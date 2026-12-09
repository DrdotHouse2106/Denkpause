// Wandelt die SVG-Dateien in PNG um (braucht Playwright): node grafik/bilder.js <Ordner mit SVG> <Zielordner>
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
(async () => {
  const [quelle, ziel] = process.argv.slice(2); const b = await chromium.launch(); 
  for (const f of fs.readdirSync(quelle).filter(f => f.endsWith('.svg'))) {
    const icon = f.startsWith('AppIcon'), px = icon ? 1024 : 600;
    const p = await b.newPage({ viewport: { width: px, height: px } });
    await p.setContent(`<body style="margin:0">${fs.readFileSync(path.join(quelle, f), 'utf8')}</body>`);
    await p.screenshot({ path: path.join(ziel, f.replace('.svg', '.png')), omitBackground: !icon });
    await p.close();
  }
  await b.close();
})();
