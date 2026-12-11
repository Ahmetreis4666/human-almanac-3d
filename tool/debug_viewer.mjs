import fs from 'node:fs';
import puppeteer from 'puppeteer-core';
const chromePath = ['C:/Program Files/Google/Chrome/Application/chrome.exe'].find((p)=>fs.existsSync(p));
const browser = await puppeteer.launch({ executablePath: chromePath, headless: 'new', args: ['--no-sandbox','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
const page = await browser.newPage();
await page.setViewport({width:960,height:720});
page.on('console', (m)=>console.log('CONSOLE', m.type(), m.text().slice(0,300)));
page.on('pageerror', (e)=>console.log('PAGEERROR', e.message.slice(0,500)));
await page.goto('http://localhost:8080/assets/viewer/test_viewer.html', {waitUntil:'domcontentloaded', timeout:120000});
console.log('DOM loaded');
for (let i=0;i<24;i++){
  await new Promise(r=>setTimeout(r,5000));
  const log = await page.evaluate(()=>({log:window.__log||[], ready:window.__isReady||false}));
  console.log('t=',(i+1)*5,'s log entries', log.log.length, log.log.slice(-2));
  if (log.log.filter(m=>m.includes('layerLoaded')).length>=2) break;
}
const dbg = await page.evaluate(()=>window.__debugInfo && window.__debugInfo());
console.log('DEBUG', dbg);
await browser.close();
