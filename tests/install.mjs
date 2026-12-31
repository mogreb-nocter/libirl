// node tests/install.mjs — can Chrome install Libirl from behind a ship's login? No ship required.
import {createServer} from 'node:http'
import {mkdtempSync, readFileSync, rmSync} from 'node:fs'
import {spawn} from 'node:child_process'
import {tmpdir} from 'node:os'
import {join} from 'node:path'

const desk=path=>readFileSync(new URL('../desks/libirl/'+path,import.meta.url))
const agent=desk('app/libirl.hoon').toString()
// Serve only what the agent serves. Like the agent, every other address gets the page.
const files={
  '/apps/libirl/manifest.json':['app/libirl/manifest.json','application/json'],
  '/apps/libirl/isle-of-babel.webp':['app/libirl/isle-of-babel.webp','image/webp'],
}
const refused=[]
const server=createServer((req,res)=>{
  if(!/urbauth=yes/.test(req.headers.cookie||'')){refused.push(req.url);res.writeHead(307,{location:'/~/login'});return res.end()}
  const hit=agent.includes(`=('${req.url}' url.request.req)`)&&files[req.url]
  res.writeHead(200,{'content-type':hit?hit[1]:'text/html'})
  res.end(desk(hit?hit[0]:'app/libirl/index.html'))
})
await new Promise(done=>server.listen(0,'127.0.0.1',done))
const origin='http://127.0.0.1:'+server.address().port
const dir=mkdtempSync(join(tmpdir(),'libirl-install-'))
const browser=spawn('chromium',['--headless=new','--no-first-run','--disable-gpu','--remote-debugging-pipe','--user-data-dir='+dir,'about:blank'],{stdio:['ignore','ignore','ignore','pipe','pipe']})
const timeout=setTimeout(()=>browser.kill(),30000)
try{
  let id=0, buffer='', sessionId
  const waiting=new Map()
  const call=(method,params={})=>new Promise((resolve,reject)=>{
    waiting.set(++id,{resolve,reject});browser.stdio[3].write(JSON.stringify({id,sessionId,method,params})+'\0')
  })
  browser.on('exit',()=>{for(const w of waiting.values())w.reject(Error('browser stopped'))})
  browser.stdio[4].setEncoding('utf8').on('data',chunk=>{
    buffer+=chunk
    while(buffer.includes('\0')){
      const end=buffer.indexOf('\0'), msg=JSON.parse(buffer.slice(0,end));buffer=buffer.slice(end+1)
      const w=waiting.get(msg.id);if(!w)continue
      waiting.delete(msg.id);msg.error?w.reject(Error(msg.error.message)):w.resolve(msg.result)
    }
  })
  const targetId=(await call('Target.getTargets')).targetInfos.find(t=>t.type==='page').targetId
  sessionId=(await call('Target.attachToTarget',{targetId,flatten:true})).sessionId
  await call('Page.enable')
  await call('Network.setCookie',{name:'urbauth',value:'yes',url:origin})
  await call('Page.navigate',{url:origin+'/apps/libirl'})
  for(;;){
    const {result}=await call('Runtime.evaluate',{expression:`location.pathname==='/apps/libirl'&&document.readyState==='complete'`})
    if(result.value)break
    await new Promise(done=>setTimeout(done,50))
  }
  const {errors}=await call('Page.getAppManifest')
  const {installabilityErrors}=await call('Page.getInstallabilityErrors')
  if(errors.length||installabilityErrors.length)throw Error('Chrome will not install it: '+JSON.stringify([...errors,...installabilityErrors]))
  const blocked=refused.filter(url=>url.startsWith('/apps/libirl'))
  if(blocked.length)throw Error('Asked for without the login: '+blocked)
  console.log('PASS · installable')
}finally{
  clearTimeout(timeout);server.close();server.closeAllConnections()
  if(browser.exitCode===null&&!browser.signalCode){const gone=new Promise(done=>browser.once('exit',done));browser.kill();await gone}
  rmSync(dir,{recursive:true,force:true,maxRetries:3})
}
