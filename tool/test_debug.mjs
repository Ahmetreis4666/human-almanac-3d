import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import puppeteer from 'puppeteer-core';

const root = path.resolve('.');
const mime = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.glb': 'model/gltf-binary',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.json': 'application/json',
};

// 1. Start server
const server = http.createServer((req, res) => {
  const urlPath = decodeURIComponent(req.url.split('?')[0]);
  const filePath = path.join(root, path.normalize(urlPath.startsWith('/') ? urlPath.substring(1) : urlPath));
  if (!fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
    res.writeHead(404);
    res.end('Not found: ' + filePath);
    return;
  }
  res.writeHead(200, {
    'Access-Control-Allow-Origin': '*',
    'Content-Type': mime[path.extname(filePath)] || 'application/octet-stream',
  });
  fs.createReadStream(filePath).pipe(res);
});

server.listen(8089, async () => {
  console.log('Server listening on 8089');

  const chromePath = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
  const browser = await puppeteer.launch({
    executablePath: chromePath,
    headless: 'new',
    args: ['--no-sandbox', '--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader']
  });

  const page = await browser.newPage();
  await page.setViewport({ width: 960, height: 720 });

  page.on('console', (msg) => {
    console.log(`[JS ${msg.type()}] ${msg.text()}`);
  });
  page.on('pageerror', (err) => {
    console.log(`[JS PAGEERROR] ${err.message}`);
  });
  page.on('requestfailed', (req) => {
    console.log(`[NET FAILED] ${req.url()} - ${req.failure()?.errorText}`);
  });

  try {
    await page.goto('http://127.0.0.1:8089/assets/viewer/test_viewer.html', { waitUntil: 'load', timeout: 15000 });
    console.log('Page loaded successfully');

    for (let i = 0; i < 6; i++) {
      await new Promise((r) => setTimeout(r, 2000));
      const info = await page.evaluate(() => {
        if (typeof window.__debugInfo === 'function') {
          return window.__debugInfo();
        }
        return 'No __debugInfo';
      });
      console.log(`Interval ${i + 1}: ${info}`);
    }
  } catch (e) {
    console.error('Test error:', e);
  } finally {
    await browser.close();
    server.close();
    process.exit(0);
  }
});
