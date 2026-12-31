// node tests/desk.mjs — isolated Chromium, no ship or model required.
import {mkdtempSync, readFileSync, writeFileSync, rmSync} from 'node:fs'
import {spawn} from 'node:child_process'
import {tmpdir} from 'node:os'
import {join} from 'node:path'
import {pathToFileURL} from 'node:url'

function exercise(){
  const check=(ok,why)=>{if(!ok)throw Error(why)}
  const $=id=>document.getElementById(id), click=id=>$(id).click()
  const emit=(path,json)=>stream.onmessage({data:JSON.stringify({response:'diff',id:sent.findLast(x=>x.path===path).id,json}),lastEventId:'2'})
  const row={'copy-id':1,'work-id':1,'edition-id':1,accession:1,title:'Example',credit:'Writer',location:'Private room','isbn-raw':'9780306406157'}
  const note={id:'a',copy:1,edition:1,revision:1,kind:'reflection',body:'My reading',quote:'',at:'p. 2'}
  const reg=(register,commonplace=[])=>emit('/register',{register,commonplace,receipts:[],legacy:[],trash:[],filing:0})
  const pile=()=>JSON.parse(localStorage.getItem('libirl-accession-queue-v2')||'[]')
  let file
  URL.createObjectURL=blob=>{file=blob;return 'blob:example'}
  HTMLAnchorElement.prototype.click=()=>{}
  async function load(id,data){
    const dt=new DataTransfer();dt.items.add(new File([JSON.stringify(data)],'fixture.json'))
    $(id).files=dt.files;await $(id).onchange()
  }
  async function test(){
    reg([row],[note]);emit('/shelves',{shelves:[],receipts:[]});emit('/shelf-preview',[]);emit('/shelf-audiences',{audiences:[]})
    $('ship').textContent='~sampel-palnet';reg([row],[note])
    if (innerWidth <= 900) {
      const nav = document.querySelector('.top-actions')
      check(nav.scrollWidth <= nav.clientWidth + 1, 'compact navigation overflows')
      for (const id of ['view-republic','view-curated','visit-open','post-open']) {
        const button = $(id), bounds = button.getBoundingClientRect()
        check(bounds.width >= 44 && bounds.height >= 44, `${innerWidth}px ${id} is cramped (${Math.round(bounds.width)}×${Math.round(bounds.height)})`)
        check(button.textContent.trim().length > 0, `${innerWidth}px ${id} lost its visible destination label`)
      }
      if (innerWidth > 700) {
        const row = $('view-republic').getBoundingClientRect().top
        for (const id of ['view-curated','visit-open','post-open']) {
          check(Math.abs($(id).getBoundingClientRect().top - row) < 1, `${innerWidth}px ${id} is outside the primary navigation row`)
        }
      }
    }
    check($('ship').offsetHeight<28&&$('card-open').offsetWidth>115,'planet name clipped')
    if(innerWidth<=720){
      for(const id of ['accession-open','view-republic','post-open','flip-library','card-open'])check($(id).offsetHeight>=44,id+' touch size')
      check(document.documentElement.scrollWidth<=document.documentElement.clientWidth,'mobile overflow')
    }
    check(window.libirlSeal('~sampel-palnet').querySelectorAll('path,circle').length>8,'planet lost internal sigil linework')
    // A section switch must not move, hide or resize the five top controls.
    const idsNav=['view-republic','view-curated','visit-open','post-open','accession-open']
    const rail=()=>idsNav.map(id=>{const {x,y,width,height}=$(id).getBoundingClientRect();return [x,y,width,height]})
    const baseRail=rail()
    const section=(id,title)=>{
      click(id)
      const name=$(id).textContent.trim()
      check(rail().every((b,i)=>b[2]>=44 && b[3]>=44 && b.every((v,j)=>Math.abs(v-baseRail[i][j])<1)),name+' moved or hid navigation: '+JSON.stringify([baseRail,rail()]))
      check(idsNav.filter(key=>$(key).getAttribute('aria-pressed')==='true').join()===id,name+' active state')
      check($('library-heading').checkVisibility() && $('library-heading').textContent===title,name+' heading')
      check($('theme-open').checkVisibility() && !document.querySelector('dialog[open]'),name+' is not a page')
      check(document.documentElement.scrollWidth<=innerWidth,name+' page overflow')
    }
    section('visit-open','Visit')
    check(!$('library-search').checkVisibility() && $('visit-ship').checkVisibility(),'visit form mixed with library')
    click('accession-open');click('accession-close');check($('visit-ship').checkVisibility(),'add lost visit')
    section('view-curated','Shelves')
    check(!$('visit-ship').checkVisibility(),'leaked visit')
    emit('/journeys',{serial:1,received:[{id:1,peer:'~zod',title:'Test passage',stage:'offered'}],sent:[]})
    section('post-open','Letters')
    document.querySelector('#letters-view .post-line').click()
    check($('postdesk').open && $('post-body').textContent.includes('Test passage'),'open invitation')
    click('post-close');check($('letters-view').checkVisibility(),'lost inbox')
    click('post-compose')
    const draft=$('post-body').querySelector('textarea')
    draft.value='Keep this draft'
    emit('/journeys',{serial:2,received:[],sent:[]})
    check(draft.isConnected && draft.value==='Keep this draft','incoming mail replaced draft')
    click('post-close')
    section('view-republic','Library')
    click('flip-library');section('visit-open','Visit');section('view-republic','Catalogue');click('flip-library')
    check(!sent.some(x=>x.json?.post||x.json?.enclose),'navigation sent a letter')
    $('ship').textContent='~nec';reg([row],[note])
    check($('card-open').querySelector('.ship-seal'),'missing ship seal')
    let shared
    Object.defineProperties(navigator,{canShare:{value:()=>true},share:{value:async data=>{shared=data}}})
    click('card-open')
    for(let i=0;i<100&&!$('card-share');i++)await new Promise(done=>setTimeout(done,15))
    const canvas=$('postdesk').querySelector('canvas')
    check(canvas&&canvas.getAttribute('aria-label').includes('~nec'),'card identity')
    const picks=[...$('post-body').querySelectorAll('.card-pick')]
    check(picks.length===3&&picks.every(p=>!p.value),'three opt-in picks')
    const list=$('post-body').querySelector('select[aria-label="List heading"]')
    check(list?.checkVisibility()&&list.offsetHeight>=44&&list.value===''&&!picks[0].checkVisibility(),'list choice hidden')
    list.value='Currently reading';list.dispatchEvent(new Event('change'))
    const empty=canvas.toDataURL();picks[0].selectedIndex=1;picks[0].dispatchEvent(new Event('change'))
    check(canvas.toDataURL()!==empty&&canvas.getAttribute('aria-label').includes('Example'),'selected title')
    check(canvas.getAttribute('aria-label').includes('Currently reading'),'card list heading')
    list.value='Favorite books';list.dispatchEvent(new Event('change'))
    check(canvas.toDataURL()===empty,'private picks leaked between lists')
    list.value='Currently reading';list.dispatchEvent(new Event('change'))
    check(picks[0].value==='Example','lost reading picks')
    check(picks[1].options[1].disabled,'duplicate choice')
    picks[0].selectedIndex=0;picks[0].dispatchEvent(new Event('change'));check(canvas.toDataURL()===empty,'remove pick')
    const plain=canvas.toDataURL();$('card-line').value='My own line';$('card-line').dispatchEvent(new Event('input'))
    check(plain!==canvas.toDataURL(),'inscription not rendered')
    await $('card-share').onclick()
    check(shared?.files?.length===1&&shared.files[0].type==='image/png'&&!shared.url,'image-only share')
    click('post-close')
    check(document.documentElement.dataset.cover==='type'&&!document.querySelector('.jacket-art img.engraving')&&document.querySelector('.jacket-pattern svg[data-editorial]'),'default editorial cover missing')
    click('theme-open');click('cover-print');check(document.querySelector('.jacket-art img.engraving'),'woodcut option')
    document.querySelector('#theme-options .scheme:last-child').click()
    check(document.querySelector('.jacket-art img.engraving'),'palette changed art')
    click('theme-open');click('cover-type');click('theme-cancel')
    check(!document.querySelector('.jacket-art img'),'type only')
    click('accession-open');$('more-ways').open=true
    if(innerWidth<=720){
      check(document.activeElement!==$('title'),'opening scanner summoned keyboard')
      for(const id of ['title','review','scan-camera','accession-close','scan-photos']){
        const b=$(id).getBoundingClientRect()
        check(b.width>=44&&b.height>=44&&b.right<=innerWidth&&b.top>=0,id+' tap area')
      }
      const vv=window.visualViewport
      $('title').focus()
      Object.defineProperty(vv,'height',{configurable:true,value:345})
      vv.dispatchEvent(new Event('resize'));await new Promise(r=>setTimeout(r,100))
      check($('accession-drawer').getBoundingClientRect().bottom<=346&&$('title').getBoundingClientRect().bottom<=345,'keyboard covers field')
      delete vv.height;vv.dispatchEvent(new Event('resize'));$('title').blur()
    }
    check(['scan-camera','scan-photos','review','archive-open'].every(id=>{
      const style=getComputedStyle($(id))
      return style.borderTopWidth==='0px' && style.backgroundColor==='rgba(0, 0, 0, 0)' && $(id).offsetHeight>=44
    }),'intake tools lost flat tap targets')
    const entry=$('review').closest('.prompt')
    check(entry.scrollWidth<=entry.clientWidth+1 && $('review').scrollWidth<=$('review').clientWidth+1,'intake action clipped')
    check($('scan-camera').offsetWidth,'camera hidden');click('scan-camera')
    for(let i=0;i<100&&!$('scan-video').srcObject;i++)await new Promise(done=>setTimeout(done,20))
    const track=$('scan-video').srcObject?.getVideoTracks()[0];check(track,'camera stream')
    click('scan-camera');check(track.readyState==='ended','camera still running')
    // Scan, add, next: two taps for a book Open Library knows. No ship write before the second.
    const step=()=>$('accession-drawer').dataset.step, settle=async want=>{for(let i=0;i<150&&step()!==want;i++)await new Promise(r=>setTimeout(r,20));check(step()===want,`expected ${want}, on ${step()}`)}
    const enter=text=>{$('title').value=text;click('review')}
    const saves=()=>sent.filter(x=>x.action==='poke')
    window.books={'ISBN:9780140449334':{title:'Meditations',authors:[{name:'Marcus Aurelius'}],publishers:[{name:'Penguin Books'}],publish_date:'2006',identifiers:{isbn_13:['9780140449334']}}}
    enter('9780140449334');await settle('book')
    check($('proposal').innerText.includes('Meditations')&&$('proposal').innerText.includes('Marcus Aurelius'),'scan did not show the book')
    check(!$('proposal').innerText.includes('unknown'),'card lists what it does not know')
    check(document.activeElement===$('confirm')&&$('confirm').textContent==='Add to library','add is not the next step')
    check(!$('scan-camera').checkVisibility()&&!$('pile-section').checkVisibility()&&!$('title').checkVisibility(),'other steps compete with the book')
    check($('confirm').getBoundingClientRect().bottom<=innerHeight,'add button below the fold')
    check(saves().length===0,'saved without asking')
    click('confirm');check(saves().length===1&&$('confirm').disabled,'one save')
    const saved=saves()[0].json, request=JSON.stringify(saved).match(/req-[\w-]+/)[0]
    const meditations={...row,'copy-id':9,'edition-id':9,'work-id':9,title:'Meditations','isbn-raw':'9780140449334'}
    emit('/register',{register:[row,meditations],commonplace:[note],receipts:[{request,copy:9}],legacy:[],trash:[],filing:0})
    await settle('done')
    check($('accession-drawer').open&&$('added').innerText.includes('Meditations')&&pile().length===0,'no confirmation')
    click('added-shelf');check($('shelf-picker').open&&$('shelf-picker-context').textContent.includes('Meditations'),'no way to a shelf')
    click('shelf-picker-close')
    // A book already here says so, and does not ask Open Library again.
    click('added-next');if(innerWidth<=720)click('scan-camera')
    const asked=looked.length;enter('9780140449334');await settle('book')
    check(looked.length===asked&&$('confirm').textContent==='Add another copy'&&$('proposal-context').textContent.includes('Already'),'duplicate not explained')
    click('defer');await settle('start');check($('pile-section').checkVisibility()&&pile().length===1,'saved for later is lost')
    localStorage.setItem('libirl-accession-queue-v2','[]');queue.length=0;renderPile()
    // An unknown ISBN asks for the title and keeps the number.
    enter('9781861972712');await settle('edit')
    check($('lookup-status').textContent.includes('Open Library')&&pile()[0].draft.isbn==='9781861972712','unknown ISBN')
    enter('Typed title');await settle('book');check($('confirm').textContent==='Add to library','typed title')
    localStorage.setItem('libirl-accession-queue-v2','[]');queue.length=0;closeProposal();renderPile()
    reg([row],[note])
    enter('9780306406158');check(step()==='start'&&$('form-error').textContent&&!pile().length,'wrong check digit accepted')
    // A tap leaves :hover behind on a phone. No control may turn into a solid block.
    const css=[...document.querySelectorAll('style')].map(el=>el.textContent).join('\n')
    const solid=[...css.matchAll(/([^{}]+)\{([^{}]*)\}/g)].filter(([,,rule])=>/background(?:-color)?\s*:\s*var\(--(?:ink|accent)\)/.test(rule)&&/(?:^|[;\s])color\s*:\s*var\(--paper\)/.test(rule))
    check(!solid.length,'solid fill: '+solid.map(m=>m[1].trim()).join(' / '))
    const genre=$('accession-form').elements.genre
    check(genre,'genre missing from accession')
    enter(row['isbn-raw']);await settle('book');click('edit');await settle('edit')
    genre.value=' Philosophy ';click('review');await settle('book');click('defer')
    check(pile()[0].draft.genre==='Philosophy','genre dropped from pile')
    const intake=makeAction(makePayload({...pile()[0].draft,title:'Republic'}))
    check(intake.catalogue?.[1]==='Philosophy'&&!('genre' in intake.catalogue[0][1]),'genre wire format')
    check(pile().length===1,'fixture intake')
    sent.splice(0,sent.length,...sent.filter(x=>x.action!=='poke'))
    check($('assist-open'),'missing pile assistant');click('assist-open')
    check($('assist-results').innerText.includes('Writer')&&!pile()[0].draft.credit,'suggest without changing draft')
    click('assist-brief');const task=JSON.parse(await file.text())
    check(!JSON.stringify(task).match(/Private room|My reading|req-/),'brief leaked data')
    const reply={job:task.job,items:[{index:1,publisher:'Print'}]}
    await load('assist-file',{...reply,items:[{index:1,request:'untrusted'}]})
    check($('assist-status').textContent.includes('Invalid'),'unsafe response')
    await load('assist-file',reply)
    check(!pile()[0].draft.publisher,'applied before review')
    for(const b of $('assist-results').querySelectorAll('input'))b.checked=true
    click('assist-apply')
    check(pile()[0].draft.publisher==='Print'&&pile()[0].draft.credit==='Writer','accepted fields')
    click('accession-close')
    const second={...row,'copy-id':2,'edition-id':2,'work-id':2,title:'Zoo',genre:'Art'}
    reg([{...row,genre:'History'},second,{...second,'copy-id':3,'edition-id':3,title:'A',genre:null}],[note])
    const coverMotifs=[...document.querySelectorAll('.jacket-pattern svg[data-editorial]')].map(el=>el.dataset.editorial)
    check(coverMotifs.length===3&&new Set(coverMotifs).size>1,'editorial covers are not varied')
    $('library-sort').value='genre';$('library-sort').dispatchEvent(new Event('change'))
    check(document.querySelector('.book-card').textContent.includes('Zoo'),'covers genre sort')
    click('flip-library')
    check($('filters').hidden,'filters panel is open by default')
    check(!$('filter-toggle').checkVisibility(),'filters control is visible by default')
    check(!document.querySelector('.manual-head .manual-series'),'series column is still visible')
    check(!!document.querySelector('.manual-row .manual-author'),'author is not a separate catalogue field')
    if(innerWidth>900) check(document.querySelector('[data-order=location]').textContent==='Shelf','shelf column label')
    click('census');check($('filter-toggle').checkVisibility(),'filters are not available from catalogue totals')
    click('filter-toggle');check(!$('filters').hidden,'filters do not open from catalogue totals')
    click('filter-toggle');click('census')
    const ids=()=>[...document.querySelectorAll('#manual-list .manual-row')].map(e=>e.dataset.copyId).join()
    check(ids()==='2,1,3'&&document.querySelector('.manual-row').textContent.includes('Art'),'genre column')
    document.querySelector('[data-order=genre]').click();check(ids()==='1,2,3','genre descending with blanks last')
    $('library-genre').value='History';$('library-genre').dispatchEvent(new Event('change'));check(ids()==='1','genre filter')
    click('clear-filters');click('flip-library')
    $('library-search').value='History';$('library-search').dispatchEvent(new Event('input'))
    check(document.querySelectorAll('.book-card').length===1,'genre search')
    document.querySelector('.book-card').click();document.querySelector('[data-edit-copy]').click()
    const editor=$('correct-form');check(editor.elements.genre.value==='History','editing genre')
    const original=makePayload({...row,genre:'History'}).draft
    const correction=makeAction({request:'change',choice:'correct',draft:{...original,genre:null},expected:original,work:1,edition:1,copy:1})
    check(correction.catalogue[1]===null&&correction.catalogue[2]==='History'&&!('genre' in correction.catalogue[3]),'clear genre wire format')
    click('correct-cancel');click('detail-back');click('clear-filters');reg([row],[note])
    document.querySelector('.book-card').click();click('docs-open')
    if(innerWidth<=720){
      const vv=window.visualViewport
      $('leaf-body').focus()
      Object.defineProperty(vv,'height',{configurable:true,value:320})
      Object.defineProperty(vv,'offsetTop',{configurable:true,value:75})
      vv.dispatchEvent(new Event('resize'));await new Promise(r=>setTimeout(r,110))
      const field=$('leaf-body').getBoundingClientRect(),save=$('leaf-save').getBoundingClientRect()
      check(field.top>=75&&field.bottom<=save.top&&save.bottom<=396,'note or save obscured: '+[field.top,field.bottom,save.top,save.bottom])
      delete vv.height;delete vv.offsetTop;vv.dispatchEvent(new Event('resize'))
    }
    check($('doc-outline'),'missing offline companion')
    $('doc-sources').querySelector('input').checked=true;click('doc-outline')
    check($('leaf-body').value.includes('My reading')&&$('leaf-body').value.includes('p. 2'),'selected sources')
    window.confirm=()=>true;click('leaf-close');click('accession-open')
    check($('archive-open'),'missing archive');click('archive-open');click('archive-save')
    const packet=JSON.parse(await file.text())
    check(packet.register.length===1 && packet.commonplace[0].body===note.body&&!packet.receipts,'archive projection')
    await load('archive-file',packet)
    check($('archive-add').disabled,'saved ISBN must not be duplicated')
    const other={...row,title:'New title','copy-id':2,'edition-id':2,'work-id':2,'isbn-raw':null}
    const before=JSON.stringify(pile())
    await load('archive-file',{...packet,version:999,register:[other]})
    check($('archive-add').disabled&&JSON.stringify(pile())===before,'future version blocked')
    await load('archive-file',{...packet,register:[other,{...row,title:3}]})
    check($('archive-add').disabled&&JSON.stringify(pile())===before,'malformed archive blocked atomically')
    const extended={...packet,register:[row,other]}
    await load('archive-file',extended)
    check($('archive-preview').innerText.includes('New title')&&JSON.stringify(pile())===before,'preview before staging')
    localStorage.setItem('libirl-accession-queue-v2','[]')
    click('archive-add');check(pile().length===0,'stale tab overwrote newer local work')
    localStorage.setItem('libirl-accession-queue-v2',before)
    click('archive-add')
    check(pile().length===2&&pile()[1].draft.title==='New title'&&pile()[1].draft.location===row.location,'local recovery')
    click('archive-open');await load('archive-file',extended)
    check($('archive-add').disabled,'repeat avoided')
    check(!$('archive-preview').querySelector('.recover-note'),'existing note offered twice')
    reg([row],[]);await load('archive-file',packet)
    const recover=$('archive-preview').querySelector('.recover-note');check(recover,'missing writing recovery')
    recover.click();check($('leaf-desk').open&&$('leaf-body').value===note.body,'recover as private draft')
    check(!sent.some(s=>s.action==='poke'),'unexpected ship write')
    $('leaf-desk').close()
    section('visit-open','Visit')
    window.libirlSetConnection('connected')
    $('visit-ship').value='~zod';$('visit-form').requestSubmit()
    const watch=sent.findLast(x=>x.path==='/visits')
    check(watch,'missing visit watch')
    window.libirlVisitMessage({id:watch.id,response:'subscribe',ok:'ok'})
    emit('/visits',{index:{owner:'~zod',status:'active',shelves:[]},shelf:null})
    check($('visit-change').checkVisibility() && $('visit-owner').textContent==='~zod' && !$('visit-ship').checkVisibility(),'guest controls missing')
    section('view-curated','Shelves')
    check(sent.filter(x=>x.json?.['visit-close']==='~zod').length===1,'leaving a visit must close exactly once')
    section('view-republic','Library')
    emit('/journeys',{received:[],sent:[],serial:0,failure:''})
    window.libirlRenderVisitReading({owner:'~zod',shelf:1,revision:1,title:'Test',positions:[{selection:1,title:'Example',year:'1982'}]})
    check($('visit-shelf').querySelector('.jacket-year')?.textContent==='1982','visitor jacket lost its edition year')
    $('visit-shelf').querySelector('.write-letter').click()
    const compose=$('post-body');check($('postdesk').open&&compose.querySelector('input').value==='~zod','recipient')
    compose.querySelector('textarea').value='Read this'
    const dt=new DataTransfer();dt.items.add(new File(['Book'],'sample.txt'))
    compose.querySelector('input[type=file]').files=dt.files
    check(!compose.querySelector('input[type=checkbox]'),'redundant attachment checkbox')
    await compose.querySelector('.strong').onclick();compose.querySelector('.strong').click()
    check(sent.at(-1).json?.enclose?.[4]==='Qm9vaw==','letter enclosure')
    $('postdesk').close();$('visit-shelf').querySelector('.read-file').click()
    const fetchFile=sent.at(-1).json['fetch-file'];check(fetchFile,errors.join(',')+' / '+$('file-desk').textContent+' / '+typeof window.libirlRead);check(fetchFile.slice(0,3).join()==='~zod,1,1','file route')
    emit('/downloads',[fetchFile[3],{ext:'txt',data:'Qm9vaw=='}]);check($('file-desk').querySelector('pre')?.textContent==='Book','read text')
    $('file-desk').close();await new Promise(r=>setTimeout(r,60))
    emit('/shelf-audiences',{audiences:[{id:1,audience:{kind:'restricted',ships:['~zod']}}]})
    window.libirlPublish({shelf:1,revision:2,title:'Shelf'},{selection:3,title:'Book'})
    const panel=$('file-desk');panel.querySelector('input[type=file]').files=dt.files
    check(!panel.querySelector('input[type=checkbox]'),'redundant shelf checkbox');window.confirm=()=>true
    const max=10*1024*1024
    async function attach(size){
      const files=new DataTransfer()
      files.items.add(new File(['%PDF-',new Uint8Array(size-6),'X'],'large.pdf'))
      panel.querySelector('input[type=file]').files=files.files
      await panel.querySelector('.accept').onclick()
    }
    await attach(max+1);check(!sent.some(x=>x.json?.['bind-file'])&&panel.textContent.includes('too large'),'over limit')
    await attach(max);const binding=sent.at(-1).json?.['bind-file']
    check(binding?.[3].ships[0]==='~zod'&&binding[2]===2&&binding[5].length===13981016,'10 MiB shelf file')
    panel.close();await new Promise(r=>setTimeout(r,60))
    window.libirlRead('~zod',1,1,'Example');const token=sent.at(-1).json['fetch-file'][3]
    emit('/downloads',[token,{ext:'pdf',data:binding[5]}])
    check(file.size===max&&await file.slice(-1).text()==='X','10 MiB download')
    check(!errors.length,errors.join('; '))
  }
  return test().then(()=> 'PASS')
}
const dir=mkdtempSync(join(tmpdir(),'libirl-'))
try{
  const source=readFileSync(new URL('../desks/libirl/app/libirl/index.html',import.meta.url),'utf8')
  const head=`<head><script>localStorage.clear();window.errors=[];window.onerror=m=>errors.push(m);window.sent=[];window.looked=[];window.books={};window.fetch=async(url,o={})=>{if(String(url).includes('openlibrary.org')){looked.push(url);const key=new URL(url).searchParams.get('bibkeys');return new Response(JSON.stringify(books[key]?{[key]:books[key]}:{}))}if(o.body)sent.push(...JSON.parse(o.body));return new Response('~nec')};window.EventSource=class{constructor(){window.stream=this}close(){}}</script>`
  const page=join(dir,'test.html')
  writeFileSync(page,source.replace('<head>',head))
  const browser=spawn('chromium',['--headless','--use-fake-device-for-media-stream','--use-fake-ui-for-media-stream','--disable-background-networking','--disable-gpu','--remote-debugging-pipe','--user-data-dir='+dir,'about:blank'],{stdio:['ignore','ignore','ignore','pipe','pipe']})
  const timeout=setTimeout(()=>browser.kill(),15000)
  try{
    let sequence=0, buffer='', sessionId
    const waiting=new Map()
    const call=(method,params={})=>new Promise((resolve,reject)=>{
      const id=++sequence
      waiting.set(id,{resolve,reject})
      browser.stdio[3].write(JSON.stringify({id,sessionId,method,params})+'\0')
    })
    browser.stdio[4].setEncoding('utf8').on('data',chunk=>{
      buffer+=chunk
      while(buffer.includes('\0')){
        const end=buffer.indexOf('\0'), msg=JSON.parse(buffer.slice(0,end));buffer=buffer.slice(end+1)
        const request=waiting.get(msg.id);if(!request)continue
        waiting.delete(msg.id)
        if(msg.error)request.reject(Error(msg.error.message));else request.resolve(msg.result)
      }
    })
    browser.on('exit',()=>{for(const req of waiting.values())req.reject(Error('browser stopped'))})
    const targetId=(await call('Target.getTargets')).targetInfos.find(t=>t.type==='page').targetId
    sessionId=(await call('Target.attachToTarget',{targetId,flatten:true})).sessionId
    await call('Emulation.setDeviceMetricsOverride',{width:Number(process.argv[2]||1100),height:820,deviceScaleFactor:1,mobile:Number(process.argv[2]||1100)<=720})
    await call('Page.navigate',{url:pathToFileURL(page).href})
    for(;;){
      const {result}=await call('Runtime.evaluate',{expression:`!!window.stream && sent.some(x=>x.path==='/register')`})
      if(result.value)break
      await new Promise(resolve=>setTimeout(resolve,25))
    }
    const result=await call('Runtime.evaluate',{expression:`(${exercise})()`,awaitPromise:true})
    if(result.result.value!=='PASS')throw Error(result.exceptionDetails?.exception?.description||'test did not finish')
    // Landscape consumes the ship's Docket image, not the desktop launcher's bitmap.
    const docket=readFileSync(new URL('../desks/libirl/desk.docket-0',import.meta.url),'utf8')
    const route='/apps/libirl/isle-of-babel.webp'
    // People browsing before they install have no copy of the app, so the tile is on GitHub, pinned to a commit.
    if(!/image\+'https:\/\/raw\.githubusercontent\.com\/mogreb-nocter\/libirl\/[0-9a-f]{40}\/art\/isle-of-babel\.webp'/.test(docket) || !docket.includes('site+/apps/libirl'))throw Error('Missing Isle of Babel tile or app route')
    // A long cord in the docket takes a busy planet past the runner's 30-second limit.
    if(docket.length>4096)throw Error('Link to the tile image; do not embed it in the docket')
    const agent=readFileSync(new URL('../desks/libirl/app/libirl.hoon',import.meta.url),'utf8')
    if(!agent.includes(`=('${route}' url.request.req)`))throw Error('The agent does not serve the tile image')
    const art=readFileSync(new URL('../art/isle-of-babel.webp',import.meta.url))
    const served=readFileSync(new URL('../desks/libirl/app/libirl/isle-of-babel.webp',import.meta.url))
    if(!served.equals(art))throw Error('Served tile differs from art/isle-of-babel.webp')
    const image='data:image/webp;base64,'+served.toString('base64')
    const tile=await call('Runtime.evaluate',{awaitPromise:true,expression:`(async()=>{
      const icon=new Image();icon.src=${JSON.stringify(image)};await icon.decode()
      return icon.naturalWidth>0 && icon.naturalWidth===icon.naturalHeight
    })()`})
    if(tile.result.value!==true)throw Error('Landscape image must decode as a square')
    console.log('PASS · libirl desk')
  }finally{
    clearTimeout(timeout)
    if(browser.exitCode===null&&!browser.signalCode){
      const exited=new Promise(resolve=>browser.once('exit',resolve))
      browser.kill();await exited
    }
  }
}finally{rmSync(dir,{recursive:true,force:true,maxRetries:3})}
