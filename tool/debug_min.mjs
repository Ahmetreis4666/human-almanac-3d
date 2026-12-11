import fs from 'node:fs';
import puppeteer from 'puppeteer-core';
const browser = await puppeteer.launch({ executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe', headless: 'new', args: ['--no-sandbox','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader'], protocolTimeout: 300000});
const page = await browser.newPage();
await page.setViewport({width:640,height:480});
page.on('console', (m)=>console.log('CONSOLE', m.type(), m.text().slice(0,400)));
page.on('pageerror', (e)=>console.log('PAGEERROR', e.message.slice(0,600)));
const t0=Date.now();
await page.goto('http://localhost:8080/assets/viewer/test_min.html', {waitUntil:'domcontentloaded', timeout:60000});
console.log('DOM loaded in', Date.now()-t0,'ms');
for (let i=0;i<10;i++){
  await new Promise(r=>setTimeout(r,2000));
  const log = await page.evaluate(()=>(window.__log||[]).slice(-3));
  console.log('t=',Date.now()-t0,'ms', JSON.stringify(log).slice(0,400));
  if (log.some(m=>m.includes('layerLoaded'))) break;
}
console.log('DEBUG', await page.evaluate(()=>window.__debugInfo&&window.__debugInfo()));
await browser.close();
