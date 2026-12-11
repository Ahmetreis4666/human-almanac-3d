// Minimal static server for developing/testing assets/viewer.
// Usage: node tool/serve_viewer.mjs
//   -> http://localhost:8080/assets/viewer/test_viewer.html
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve('.');
const mime = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.glb': 'model/gltf-binary',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
};

http
  .createServer((req, res) => {
    if (req.url === '/favicon.ico') {
      res.writeHead(204);
      res.end();
      return;
    }
    const urlPath =
      req.url === '/'
        ? '/assets/viewer/test_viewer.html'
        : decodeURIComponent(req.url.split('?')[0]);
    const file = path.join(root, path.normalize(urlPath));
    if (
      !file.startsWith(root) ||
      !fs.existsSync(file) ||
      fs.statSync(file).isDirectory()
    ) {
      res.writeHead(404);
      res.end('not found');
      return;
    }
    res.writeHead(200, {
      'content-type':
        mime[path.extname(file)] || 'application/octet-stream',
    });
    fs.createReadStream(file).pipe(res);
  })
  .listen(8080, () => {
    console.log(
      'viewer test: http://localhost:8080/assets/viewer/test_viewer.html',
    );
  });
