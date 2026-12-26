const {chromium}=require('playwright-core');
const assert=require('node:assert/strict');
const {pathToFileURL}=require('node:url');
(async()=>{
 const browser=await chromium.launch({channel:'chrome'});
 try{
 const page=await browser.newPage({viewport:{width:375,height:820}});
 const errors=[];page.on('pageerror',e=>errors.push(e.message));
 await page.goto(pathToFileURL('docs/index.html').href + '?lang=en');
 await page.locator('#result .big').waitFor();
 const code=()=>page.locator('#code').inputValue();
 const first=await code();
 assert.ok(first.includes('visit_time_fit'));
 await page.locator('#at').press('End');await page.getByText('0 of 3 reachable').waitFor();
 assert.notEqual(await code(),first);
 await page.locator('#copy').click();
 await page.locator('#msg').filter({hasText:/Copied|Selected/}).waitFor();
 await page.locator('#reset').click();assert.equal(await code(),first);
 if(await page.locator('details[open]').count())await page.locator('summary').click();
 assert.deepEqual(errors,[]);
 assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
 await page.setViewportSize({width:1120,height:880});
 await page.screenshot({path:'visit-time-fit-flutter-demo.png',fullPage:true});
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
