/-  sur=libirl
/+  *test-agent
/=  agent  /app/libirl
/=  action-mark  /mar/libirl-action
|%
++  test-commonplace
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  draft=accession-draft-2:sur  ['Book' ~ ~ ~ ~ ~ ~ ~ ~ ~ ~]
  =/  add=action:sur  [%accession-desk 'first' draft 'new-work' ~ ~ ~]
  =/  jon=json  (need (de:json:html '{"commonplace":["leaf-1",1,1,0,"margin","p. 19","A passage","My thought"]}'))
  =/  note=action:sur  (json:grab:action-mark jon)
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(note)))
  ;<  *  bind:m  (do-poke %libirl-action !>(add))
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(note)))
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(note))
  ;<  *  bind:m  (do-load agent ~)
  ;<  *  bind:m  (do-poke %libirl-action !>(note))
  =/  expected=json  (need (de:json:html '[{"id":"leaf-1","copy":1,"edition":1,"revision":1,"kind":"margin","at":"p. 19","quote":"A passage","body":"My thought"}]'))
  ;<  ~  bind:m  (ex-scry-result /x/commonplace !>(expected))
  =/  revised=action:sur  (json:grab:action-mark (need (de:json:html '{"commonplace":["leaf-1",1,1,1,"margin","p. 19","A passage","Revised"]}')))
  =/  started=action:sur  (json:grab:action-mark (need (de:json:html '{"commonplace":["log-1",1,1,0,"started","2026-12-01","",""]}')))
  ;<  *  bind:m  (do-poke %libirl-action !>(revised))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(note)))
  ;<  *  bind:m  (do-poke %libirl-action !>(started))
  ;<  *  bind:m  (do-load agent ~)
  ;<  *  bind:m  (do-poke %libirl-action !>(started))
  =/  public=json  [%a ~]
  (ex-scry-result /x/shelf-preview !>(public))
++  test-state-five-to-commonplace
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  old  [%5 ~ ~ %4 ~ ~ ~ ~['Kept'] 0 0 0 0 ~ ~ 0 ~ ~ 0 ~ ~]
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  *  bind:m  (do-load agent `!>(old))
  ;<  *  bind:m  (do-load agent ~)
  =/  expected=json  (need (de:json:html '{"register":[],"legacy":["Kept"],"receipts":[]}'))
  (ex-scry-result /x/register !>(expected))
++  test-state-four-to-trash
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  ::  Construct the previous saved layout, then save/load the new one.
  =/  old  [%4 ~ ~ ~ ~['Kept'] 0 0 0 0 ~ ~ 0 ~ ~ 0 ~ ~]
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  *  bind:m  (do-load agent `!>(old))
  ;<  *  bind:m  (do-load agent ~)
  =/  expected=json  (need (de:json:html '{"register":[],"legacy":["Kept"],"receipts":[]}'))
  (ex-scry-result /x/register !>(expected))
++  test-trash-restore
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  draft=accession-draft-2:sur  ['Book' ~ ~ ~ ~ ~ ~ ~ ~ ~ ~]
  =/  add=action:sur  [%accession-desk 'first' draft 'new-work' ~ ~ ~]
  =/  extra=action:sur  [%accession-desk 'second' draft 'copy' ~ `1 ~]
  =/  pick=shelf-selection-input:sur  [~ 0 1 `1 ~ ~ ~ ~ ~ ~ ~ ~]
  =/  shelve=action:sur  [%shelf-save 'shelf' ~ 0 'Books' ~ ~[pick]]
  =/  jon=json  (need (de:json:html '{"file-copy":["test-remove",1,0,"trash",[1]]}'))
  =/  remove=action:sur  (json:grab:action-mark jon)
  =/  back-json=json  (need (de:json:html '{"file-copy":["test-restore",1,1,"restore",[1]]}'))
  =/  restore=action:sur  (json:grab:action-mark back-json)
  =/  wrong=action:sur  [%file-copy 'wrong' 1 0 'trash' ~[2]]
  =/  stale=action:sur  [%file-copy 'late' 1 0 'trash' ~[1]]
  =/  fix=action:sur  [%correct 'move' draft(location `'Desk') draft 1 1 1]
  =/  other=action:sur  [%correct 'other' draft(location `'Desk') draft 1 1 2]
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(add))
  ;<  *  bind:m  (do-poke %libirl-action !>(extra))
  ;<  *  bind:m  (do-poke %libirl-action !>(shelve))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(wrong)))
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(remove)))
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(remove))
  ;<  *  bind:m  (do-load agent ~)
  ;<  *  bind:m  (do-poke %libirl-action !>(remove))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(fix)))
  ;<  *  bind:m  (do-poke %libirl-action !>(other))
  ;<  *  bind:m  (do-poke %libirl-action !>(restore))
  ;<  *  bind:m  (do-poke %libirl-action !>(remove))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(stale)))
  ;<  *  bind:m  (do-poke %libirl-action !>(fix))
  =/  rename=action:sur  [%correct 'rename' draft(title 'New') draft(location `'Desk') 1 1 1]
  (ex-fail (do-poke %libirl-action !>(rename)))
++  test-correct-copy
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  before=accession-draft-2:sur  ['Book' ~ ~ ~ ~ ~ ~ ~ ~ ~ ~]
  =/  after=accession-draft-2:sur  before(title 'Revised', location `'Desk')
  =/  add=action:sur  [%accession-desk 'new' before 'new-work' ~ ~ ~]
  =/  jon=json
    (need (de:json:html '{"correct":["fix",{"title":"Revised","credit":null,"translator":null,"publisher":null,"year":null,"edition":null,"isbn":null,"series":null,"volume":null,"location":"Desk","source":null},{"title":"Book","credit":null,"translator":null,"publisher":null,"year":null,"edition":null,"isbn":null,"series":null,"volume":null,"location":null,"source":null},1,1,1]}'))
  =/  fix=action:sur  (json:grab:action-mark jon)
  =/  stale=action:sur  [%correct 'old' after before 1 1 1]
  =/  bad=action:sur  [%correct 'bad' after before 1 1 2]
  =/  back=action:sur  [%correct 'restore' before after 1 1 1]
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(add))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(bad)))
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(fix)))
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(fix))
  ;<  *  bind:m  (do-load agent ~)
  ;<  *  bind:m  (do-poke %libirl-action !>(fix))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(stale)))
  ;<  *  bind:m  (do-poke %libirl-action !>(back))
  =/  pick=shelf-selection-input:sur  [~ 0 1 `1 ~ ~ ~ ~ ~ ~ ~ ~]
  =/  shelve=action:sur  [%shelf-save 'shelf' ~ 0 'Books' ~ ~[pick]]
  ;<  *  bind:m  (do-poke %libirl-action !>(shelve))
  ::  This is no longer stale; the shelf alone prevents a silent rename.
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(stale)))
  =/  move=action:sur  [%correct 'move' before(location `'Shelf') before 1 1 1]
  ;<  *  bind:m  (do-poke %libirl-action !>(move))
  (ex-fail (do-poke %libirl-action !>(bad)))
++  test-foreign-accession-refused
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-src ~nec)
  (ex-fail (do-poke %libirl-action !>(`action:sur`[%accession ['foreign' ~ ~ ~ ~ ~]])))
++  test-owner-shelf-json-through-gall
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  jon=json
    (need (de:json:html '{"shelf-save":["req-agent",null,0,"Agent shelf",null,[]]}'))
  =/  act=action:sur  (json:grab:action-mark jon)
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(act))
  ;<  *  bind:m  (do-load agent ~)
  =/  expected-index=json
    (need (de:json:html '{"shelves":[{"id":1,"title":"Agent shelf","introduction":null,"revision":1,"selections":[]}],"receipts":[{"request":"req-agent","shelf":1,"revision":1}]}'))
  =/  expected-preview=json
    (need (de:json:html '[{"version":1,"owner":"~zod","shelf":1,"revision":1,"title":"Agent shelf","introduction":null,"positions":[]}]'))
  ;<  ~  bind:m  (ex-scry-result /x/shelves !>(expected-index))
  (ex-scry-result /x/shelf-preview !>(expected-preview))
++  test-foreign-shelf-operations-refused
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  jon=json
    (need (de:json:html '{"shelf-save":["req-foreign",null,0,"Foreign shelf",null,[]]}'))
  =/  act=action:sur  (json:grab:action-mark jon)
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(act)))
  ;<  ~  bind:m  (ex-fail (do-watch /shelves))
  (ex-fail (do-watch /shelf-preview))
++  test-state-2-migrates-to-shelves
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  old-state=[%2 works=(map @ud work-record:sur) editions=(map @ud edition-record-2:sur) copies=(map @ud copy-record-2:sur) legacy=(list entry:sur) work-seq=@ud edition-seq=@ud copy-seq=@ud accession-seq=@ud receipts=(map @t receipt-record:sur)]
    [%2 works=~ editions=~ copies=~ legacy=~ work-seq=0 edition-seq=0 copy-seq=0 accession-seq=0 receipts=~]
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  *  bind:m  (do-load agent `!>(old-state))
  =/  expected-index=json
    (need (de:json:html '{"shelves":[],"receipts":[]}'))
  =/  expected-preview=json
    (need (de:json:html '[]'))
  ;<  ~  bind:m  (ex-scry-result /x/shelves !>(expected-index))
  (ex-scry-result /x/shelf-preview !>(expected-preview))
--
