import fs from 'node:fs';
import path from 'node:path';
import { defineConfig, type Plugin } from 'vite';
import react from '@vitejs/plugin-react';
import { languageFromPath, PAGE_CODES, renderPage, renderSitemap } from './scripts/site-pages.mjs';

function languagePages(): Plugin {
  let root = '';
  let outDir = '';

  return {
    name: 'language-pages',
    configResolved(config) {
      root = config.root;
      outDir = path.resolve(config.root, config.build.outDir);
    },
    configureServer(server) {
      server.middlewares.use(async (req, res, next) => {
        const pathname = req.url?.split('?')[0] ?? '';
        const code = languageFromPath(pathname);
        if (!code || pathname.split('/').filter(Boolean).length !== 1) {
          next();
          return;
        }
        try {
          const raw = fs.readFileSync(path.join(root, 'index.html'), 'utf8');
          const html = await server.transformIndexHtml(req.url ?? '/', renderPage(raw, code));
          res.statusCode = 200;
          res.setHeader('Content-Type', 'text/html');
          res.end(html);
        } catch (error) {
          next(error);
        }
      });
    },
    closeBundle() {
      const indexPath = path.join(outDir, 'index.html');
      if (!fs.existsSync(indexPath)) return;
      const raw = fs.readFileSync(indexPath, 'utf8');
      fs.writeFileSync(indexPath, renderPage(raw, 'en'));
      for (const code of PAGE_CODES) {
        if (code === 'en') continue;
        const dir = path.join(outDir, code);
        fs.mkdirSync(dir, { recursive: true });
        fs.writeFileSync(path.join(dir, 'index.html'), renderPage(raw, code));
      }
      fs.writeFileSync(path.join(outDir, 'sitemap.xml'), renderSitemap());
    },
  };
}

export default defineConfig({
  plugins: [react(), languagePages()],
  base: '/',
});
