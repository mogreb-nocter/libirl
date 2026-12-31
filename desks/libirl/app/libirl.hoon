::  %libirl: a private physical-book register at /apps/libirl.
::
/-  *libirl
/+  default-agent, dbug, server, post
/*  page  %html  /app/libirl/index/html
/*  isle  %webp  /app/libirl/isle-of-babel/webp
/*  icon  %webp  /app/libirl/icon/webp
/*  manifest  %json  /app/libirl/manifest/json
|%
::  Saved state. Never edit a version that has run on a ship you care about:
::  add a version beside it and convert in +on-load.
::
+$  versioned-state  $%(state-0 state-1 state-2 state-3 state-4 state-5 state-6 state-7 state-8 state-9 state-10)
:: Private per-copy genre survives Trash and does not change shelf snapshots.
+$  state-10  [%10 labels=classifications state-9]
+$  classifications  [genres=(map @ud @t) tagged=(map @t [(unit @t) (unit @t) (unit accession-draft-2)])]
::  A zero shelf key denotes an outgoing letter number. Never expose the map.
+$  folio  [ext=@t data=@t]
+$  bindings  (map [@ud @ud] folio)
+$  state-9  [%9 files=bindings state-8]
+$  state-8  [%8 pins=(map @ud @t) state-7]
+$  state-7  [%7 mailbox=desk:post state-6]
+$  state-6  [%6 leaves=(map @t leaf) state-5]
+$  filing  [cid=@ud revision=@ud direction=@t members=(list @ud)]
+$  state-5  [%5 bin=(map @ud copy-record-2) filed=(map @t filing) state-4]
+$  state-0  [%0 entries=(list entry)]
+$  state-1  [%1 works=(map @ud work-record) editions=(map @ud edition-record) copies=(map @ud copy-record) legacy=(list entry) work-seq=@ud edition-seq=@ud copy-seq=@ud]
+$  state-2  [%2 works=(map @ud work-record) editions=(map @ud edition-record-2) copies=(map @ud copy-record-2) legacy=(list entry) work-seq=@ud edition-seq=@ud copy-seq=@ud accession-seq=@ud receipts=(map @t receipt-record)]
+$  state-3  [%3 works=(map @ud work-record) editions=(map @ud edition-record-2) copies=(map @ud copy-record-2) legacy=(list entry) work-seq=@ud edition-seq=@ud copy-seq=@ud accession-seq=@ud receipts=(map @t receipt-record) shelves=(map @ud shelf-record) shelf-seq=@ud shelf-receipts=(map @t shelf-receipt)]
+$  state-4  [%4 works=(map @ud work-record) editions=(map @ud edition-record-2) copies=(map @ud copy-record-2) legacy=(list entry) work-seq=@ud edition-seq=@ud copy-seq=@ud accession-seq=@ud receipts=(map @t receipt-record) shelves=(map @ud shelf-record) shelf-seq=@ud shelf-receipts=(map @t shelf-receipt) audiences=(map @ud shelf-audience) visit-seq=@ud visit-index=(unit visit-index-state) visit-shelf=(unit visit-shelf-state)]
+$  card  card:agent:gall
++  upgrade-state-3
  |=  old=state-3
  ^-  state-4
  [%4 works=works.old editions=editions.old copies=copies.old legacy=legacy.old work-seq=work-seq.old edition-seq=edition-seq.old copy-seq=copy-seq.old accession-seq=accession-seq.old receipts=receipts.old shelves=shelves.old shelf-seq=shelf-seq.old shelf-receipts=shelf-receipts.old audiences=~ visit-seq=0 visit-index=~ visit-shelf=~]
++  maybe-json
  |=  value=(unit @t)
  ^-  json
  ?~  value  ~
  [%s p=u.value]
++  maybe-number
  |=  value=(unit @ud)
  ^-  json
  ?~  value  ~
  (numb:enjs:format u.value)
++  migrate-editions
  |=  old=(map @ud edition-record)
  ^-  (map @ud edition-record-2)
  %-  ~(gas by *(map @ud edition-record-2))
  %+  turn  ~(tap by old)
  |=  [id=@ud old=edition-record]
  =/  normalized=(unit @t)
    ?:  =(%valid (isbn-status isbn.old))  (checked-isbn isbn.old)
    ~
  [id [work.old credit.old ~ ~ ~ edition.old isbn.old normalized series.old volume.old ~]]
++  migrate-copies
  |=  old=(map @ud copy-record)
  ^-  (map @ud copy-record-2)
  %-  ~(gas by *(map @ud copy-record-2))
  %+  turn  ~(tap by old)
  |=  [id=@ud edition-id=copy-record]
  [id [~[edition-id] ~ id ~]]
++  legacy-payload
  |=  [draft=accession-draft entropy=@uv]
  ^-  accession-payload-2
  =/  request-id=@t  (cat 3 'legacy-' (scot %uv entropy))
  [request-id [title.draft credit.draft ~ ~ ~ edition.draft isbn.draft series.draft volume.draft ~ ~] 'new-work' ~ ~ ~]
++  finish-accession
  |=  [state=state-5 payload=accession-payload-2 copy=(unit @ud)]
  ^-  [state=state-5 copy=(unit @ud)]
  =/  receipt=receipt-record  [request.payload payload copy]
  =/  receipts=(map @t receipt-record)  (~(put by receipts.state) request.payload receipt)
  =/  new-state=state-5  state(receipts receipts)
  [new-state copy]
++  new-work-accession
  |=  [state=state-5 payload=accession-payload-2]
  ^-  [state=state-5 copy=(unit @ud)]
  =/  draft=accession-draft-2  draft.payload
  ?>  !=('' title.draft)
  ?>  ?=(~ work.payload)
  ?>  ?=(~ edition.payload)
  =/  normalized=(unit @t)  (checked-isbn isbn.draft)
  ?:  ?=(~ copy.payload)
    (new-work-new-copy state payload normalized)
  (new-work-existing-copy state payload normalized u.copy.payload)
++  new-work-new-copy
  |=  [state=state-5 payload=accession-payload-2 normalized=(unit @t)]
  ^-  [state=state-5 copy=(unit @ud)]
  =/  draft=accession-draft-2  draft.payload
  =/  work-id=@ud  +(work-seq.state)
  =/  edition-id=@ud  +(edition-seq.state)
  =/  copy-id=@ud  +(copy-seq.state)
  =/  accession-id=@ud  +(accession-seq.state)
  =/  new-works=(map @ud work-record)
    (~(put by works.state) work-id title.draft)
  =/  new-editions=(map @ud edition-record-2)
    (~(put by editions.state) edition-id [work-id credit.draft translator.draft publisher.draft year.draft edition.draft isbn.draft normalized series.draft volume.draft source.draft])
  =/  new-copies=(map @ud copy-record-2)
    (~(put by copies.state) copy-id [~[edition-id] location.draft accession-id `draft])
  (finish-accession state(works new-works, editions new-editions, copies new-copies, work-seq work-id, edition-seq edition-id, copy-seq copy-id, accession-seq accession-id) payload `copy-id)
++  new-work-existing-copy
  |=  [state=state-5 payload=accession-payload-2 normalized=(unit @t) copy-id=@ud]
  ^-  [state=state-5 copy=(unit @ud)]
  =/  draft=accession-draft-2  draft.payload
  =/  existing-copy=copy-record-2  (need (~(get by copies.state) copy-id))
  =/  work-id=@ud  +(work-seq.state)
  =/  edition-id=@ud  +(edition-seq.state)
  =/  accession-id=@ud  +(accession-seq.state)
  =/  new-works=(map @ud work-record)
    (~(put by works.state) work-id title.draft)
  =/  new-editions=(map @ud edition-record-2)
    (~(put by editions.state) edition-id [work-id credit.draft translator.draft publisher.draft year.draft edition.draft isbn.draft normalized series.draft volume.draft source.draft])
  =/  new-copies=(map @ud copy-record-2)
    (~(put by copies.state) copy-id existing-copy(editions [edition-id editions.existing-copy]))
  (finish-accession state(works new-works, editions new-editions, copies new-copies, work-seq work-id, edition-seq edition-id, accession-seq accession-id) payload `copy-id)
++  new-edition-accession
  |=  [state=state-5 payload=accession-payload-2]
  ^-  [state=state-5 copy=(unit @ud)]
  =/  draft=accession-draft-2  draft.payload
  ?>  ?=(^ work.payload)
  ?>  ?=(~ edition.payload)
  =/  work-id=@ud  u.work.payload
  =/  existing-title=work-record  (need (~(get by works.state) work-id))
  ?>  ?|(=('' title.draft) =(title.draft existing-title))
  =/  normalized=(unit @t)  (checked-isbn isbn.draft)
  ?:  ?=(~ copy.payload)
    (new-edition-new-copy state payload work-id normalized)
  (new-edition-existing-copy state payload work-id normalized u.copy.payload)
++  new-edition-new-copy
  |=  [state=state-5 payload=accession-payload-2 work-id=@ud normalized=(unit @t)]
  ^-  [state=state-5 copy=(unit @ud)]
  =/  draft=accession-draft-2  draft.payload
  =/  edition-id=@ud  +(edition-seq.state)
  =/  copy-id=@ud  +(copy-seq.state)
  =/  accession-id=@ud  +(accession-seq.state)
  =/  new-editions=(map @ud edition-record-2)
    (~(put by editions.state) edition-id [work-id credit.draft translator.draft publisher.draft year.draft edition.draft isbn.draft normalized series.draft volume.draft source.draft])
  =/  new-copies=(map @ud copy-record-2)
    (~(put by copies.state) copy-id [~[edition-id] location.draft accession-id `draft])
  (finish-accession state(editions new-editions, copies new-copies, edition-seq edition-id, copy-seq copy-id, accession-seq accession-id) payload `copy-id)
++  new-edition-existing-copy
  |=  [state=state-5 payload=accession-payload-2 work-id=@ud normalized=(unit @t) copy-id=@ud]
  ^-  [state=state-5 copy=(unit @ud)]
  =/  draft=accession-draft-2  draft.payload
  =/  existing-copy=copy-record-2  (need (~(get by copies.state) copy-id))
  =/  edition-id=@ud  +(edition-seq.state)
  =/  accession-id=@ud  +(accession-seq.state)
  =/  new-editions=(map @ud edition-record-2)
    (~(put by editions.state) edition-id [work-id credit.draft translator.draft publisher.draft year.draft edition.draft isbn.draft normalized series.draft volume.draft source.draft])
  =/  new-copies=(map @ud copy-record-2)
    (~(put by copies.state) copy-id existing-copy(editions [edition-id editions.existing-copy]))
  (finish-accession state(editions new-editions, copies new-copies, edition-seq edition-id, accession-seq accession-id) payload `copy-id)
++  copy-accession
  |=  [state=state-5 payload=accession-payload-2]
  ^-  [state=state-5 copy=(unit @ud)]
  =/  draft=accession-draft-2  draft.payload
  ?>  ?=(~ work.payload)
  ?>  ?=(^ edition.payload)
  ?>  ?=(~ copy.payload)
  =/  edition-id=@ud  u.edition.payload
  =/  existing-edition=edition-record-2  (need (~(get by editions.state) edition-id))
  =/  existing-work=work-record  (need (~(get by works.state) work.existing-edition))
  ?>  =(title.draft existing-work)
  ?>  =(isbn.draft isbn-raw.existing-edition)
  =/  copy-id=@ud  +(copy-seq.state)
  =/  accession-id=@ud  +(accession-seq.state)
  =/  new-copies=(map @ud copy-record-2)
    (~(put by copies.state) copy-id [~[edition-id] location.draft accession-id `draft])
  (finish-accession state(copies new-copies, copy-seq copy-id, accession-seq accession-id) payload `copy-id)
++  skip-accession
  |=  [state=state-5 payload=accession-payload-2]
  ^-  [state=state-5 copy=(unit @ud)]
  ?>  ?=(~ work.payload)
  ?>  ?=(~ edition.payload)
  ?>  ?=(~ copy.payload)
  (finish-accession state payload ~)
++  apply-new-accession
  |=  [state=state-5 payload=accession-payload-2]
  ^-  [state=state-5 copy=(unit @ud)]
  =/  choice=@t  choice.payload
  ?>  ?|(=('new-work' choice) =('edition' choice) =('copy' choice) =('skip' choice))
  ?:  =('new-work' choice)  (new-work-accession state payload)
  ?:  =('edition' choice)  (new-edition-accession state payload)
  ?:  =('copy' choice)  (copy-accession state payload)
  (skip-accession state payload)
++  apply-accession
  |=  [state=state-5 payload=accession-payload-2]
  ^-  [state=state-5 copy=(unit @ud)]
  ?>  !=('' request.payload)
  =/  old=(unit receipt-record)  (~(get by receipts.state) request.payload)
  ?~  old
    (apply-new-accession state payload)
  =/  current=accession-payload-2  payload
  =/  previous=accession-payload-2  payload.u.old
  ?>  =(current previous)
  [state copy.u.old]
::  Optimistic correction. Keep original intake, accession, shelf snapshots
::  and all three identities. Only an exact receipt replay bypasses the check.
++  correct-record
  |=  [state=state-5 request=@t draft=accession-draft-2 expected=accession-draft-2 wid=@ud eid=@ud cid=@ud]
  ^-  [state=state-5 copy=(unit @ud)]
  ?>  !=('' request)
  ?>  !=('' title.draft)
  =/  payload=accession-payload-2  [request draft 'correct' `wid `eid `cid]
  ?:  (~(has by receipts.state) request)
    (apply-accession state payload)
  =/  book=copy-record-2  (need (~(get by copies.state) cid))
  ?>  (lien editions.book |=(id=@ud =(eid id)))
  =/  ed=edition-record-2  (need (~(get by editions.state) eid))
  ?>  =(wid work.ed)
  =/  name=work-record  (need (~(get by works.state) wid))
  =/  current=accession-draft-2
    [name credit.ed translator.ed publisher.ed year.ed edition.ed isbn-raw.ed series.ed volume.ed location.book source.ed]
  ?>  =(expected current)
  ::  A shelf resolves titles dynamically. Never republish a private edit.
  =/  listed=?
    %+  lien  ~(val by shelves.state)
    |=  shelf=shelf-record
    (lien selections.shelf |=(item=shelf-selection =(wid work.item)))
  ?>  ?|(!listed =(name title.draft))
  =/  normalized=(unit @t)  (checked-isbn isbn.draft)
  =/  updated=edition-record-2
    [wid credit.draft translator.draft publisher.draft year.draft edition.draft isbn.draft normalized series.draft volume.draft source.draft]
  =.  works.state  (~(put by works.state) wid title.draft)
  =.  editions.state  (~(put by editions.state) eid updated)
  =.  copies.state  (~(put by copies.state) cid book(location location.draft))
  (finish-accession state payload `cid)
++  register-rows-2
  |=  [works=(map @ud work-record) editions=(map @ud edition-record-2) copies=(map @ud copy-record-2)]
  ^-  (list register-row-2)
  %-  zing
  %+  turn  ~(tap by copies)
  |=  [copy-id=@ud copy=copy-record-2]
  %+  turn  editions.copy
  |=  edition-id=@ud
  =/  ed=edition-record-2  (need (~(get by editions) edition-id))
  =/  title=work-record  (need (~(get by works) work.ed))
  [copy-id work.ed edition-id accession.copy title credit.ed translator.ed publisher.ed year.ed edition.ed isbn-raw.ed isbn-normalized.ed (isbn-status isbn-raw.ed) series.ed volume.ed location.copy source.ed]
++  row-json-2
  |=  [genres=(map @ud @t) row=register-row-2]
  ^-  json
  %-  pairs:enjs:format
  :~  ['copy-id' (numb:enjs:format copy.row)]
      ['work-id' (numb:enjs:format work.row)]
      ['edition-id' (numb:enjs:format edition.row)]
      ['accession' (numb:enjs:format accession.row)]
      ['title' [%s p=title.row]]
      ['credit' (maybe-json credit.row)]
      ['translator' (maybe-json translator.row)]
      ['publisher' (maybe-json publisher.row)]
      ['year' (maybe-json year.row)]
      ['edition' (maybe-json edition-statement.row)]
      ['isbn-raw' (maybe-json isbn-raw.row)]
      ['isbn-normalized' (maybe-json isbn-normalized.row)]
      ['isbn-status' [%s p=isbn-status.row]]
      ['series' (maybe-json series.row)]
      ['volume' (maybe-json volume.row)]
      ['genre' (maybe-json (~(get by genres) copy.row))]
      ['location' (maybe-json location.row)]
      ['source' (maybe-json source.row)]
  ==
++  receipt-json
  |=  receipt=receipt-record
  ^-  json
  %-  pairs:enjs:format
  :~  ['request' [%s p=request.receipt]]
      ['copy' (maybe-number copy.receipt)]
  ==
++  leaf-json
  |=  record=leaf
  ^-  json
  %-  pairs:enjs:format
  :~  ['id' [%s lid.record]]
      ['copy' (numb:enjs:format cid.record)]
      ['edition' (numb:enjs:format eid.record)]
      ['revision' (numb:enjs:format rev.record)]
      ['kind' [%s kind.record]]
      ['at' [%s locator.record]]
      ['quote' [%s quote.record]]
      ['body' [%s body.record]]
  ==
++  leaves-json
  |=  pages=(map @t leaf)
  ^-  json
  [%a (turn ~(val by pages) leaf-json)]
++  to-json-2
  |=  [genres=(map @ud @t) pins=(map @ud @t) leaves=(map @t leaf) bin=(map @ud copy-record-2) filed=(map @t filing) works=(map @ud work-record) editions=(map @ud edition-record-2) copies=(map @ud copy-record-2) legacy=(list entry) receipts=(map @t receipt-record)]
  ^-  json
  =/  rows=(list register-row-2)  (register-rows-2 works editions copies)
  =/  removed=(list register-row-2)  (register-rows-2 works editions bin)
  =/  extra=(list [@t json])
    ?:  =(~ filed)  ~
    :~  ['trash' [%a (turn removed |=(row=register-row-2 (row-json-2 genres row)))]]
        ['filing' (numb:enjs:format ~(wyt by filed))]
    ==
  %-  pairs:enjs:format
  %+  weld  extra
  =/  notes=(list [@t json])  ?:(=(~ leaves) ~ ~[['commonplace' (leaves-json leaves)]])
  %+  weld  notes
  =/  saved=(list [@t json])  ?:(=(~ pins) ~ ~[['pins' [%a (turn ~(val by pins) |=(id=@t [%s p=id]))]]])
  %+  weld  saved
  ^-  (list [@t json])
  :~  ['register' [%a (turn rows |=(row=register-row-2 (row-json-2 genres row)))]]
      ['legacy' [%a (turn legacy |=(text=@t [%s p=text]))]]
      ['receipts' [%a (turn ~(val by receipts) receipt-json)]]
  ==
++  shelf-selection-private-json
  |=  selection=shelf-selection
  ^-  json
  %-  pairs:enjs:format
  :~  ['id' (numb:enjs:format id.selection)]
      ['position' (numb:enjs:format position.selection)]
      ['work' (numb:enjs:format work.selection)]
      ['edition' (maybe-number edition.selection)]
      ['credit' (maybe-json credit.selection)]
      ['translator' (maybe-json translator.selection)]
      ['publisher' (maybe-json publisher.selection)]
      ['year' (maybe-json year.selection)]
      ['edition-statement' (maybe-json edition-statement.selection)]
      ['series' (maybe-json series.selection)]
      ['volume' (maybe-json volume.selection)]
      ['inscription' (maybe-json inscription.selection)]
  ==
++  shelf-private-json
  |=  shelf=shelf-record
  ^-  json
  %-  pairs:enjs:format
  :~  ['id' (numb:enjs:format id.shelf)]
      ['title' [%s p=title.shelf]]
      ['introduction' (maybe-json introduction.shelf)]
      ['revision' (numb:enjs:format revision.shelf)]
      ['selections' [%a (turn selections.shelf shelf-selection-private-json)]]
  ==
++  shelf-receipt-entry-json
  |=  entry=[request=@t receipt=shelf-receipt]
  ^-  json
  %-  pairs:enjs:format
  :~  ['request' [%s p=request.entry]]
      ['shelf' (numb:enjs:format shelf.receipt.entry)]
      ['revision' (numb:enjs:format revision.receipt.entry)]
  ==
++  shelf-index-json
  |=  [shelves=(map @ud shelf-record) shelf-receipts=(map @t shelf-receipt)]
  ^-  json
  %-  pairs:enjs:format
  :~  ['shelves' [%a (turn ~(val by shelves) shelf-private-json)]]
      ['receipts' [%a (turn ~(tap by shelf-receipts) shelf-receipt-entry-json)]]
  ==
++  audience-json
  |=  audience=shelf-audience
  ^-  json
  %-  pairs:enjs:format
  :~  ['kind' [%s p=kind.audience]]
      ['ships' [%a (turn ships.audience |=(ship=@p [%s p=(scot %p ship)]))]]
  ==
++  audience-entry-json
  |=  entry=[id=@ud audience=shelf-audience]
  ^-  json
  %-  pairs:enjs:format
  :~  ['id' (numb:enjs:format id.entry)]
      ['audience' (audience-json audience.entry)]
  ==
++  shelf-audiences-json
  |=  [shelves=(map @ud shelf-record) audiences=(map @ud shelf-audience)]
  ^-  json
  =/  entries=(list [id=@ud audience=shelf-audience])
    %+  turn  ~(tap by shelves)
    |=  [id=@ud shelf=shelf-record]
    ^-  [id=@ud audience=shelf-audience]
    [id (need (audience-for-shelf shelves audiences id))]
  =/  sorted=(list [id=@ud audience=shelf-audience])
    %+  sort  entries
    |=  [a=[id=@ud audience=shelf-audience] b=[id=@ud audience=shelf-audience]]
    (lth id.a id.b)
  %-  pairs:enjs:format
  :~  ['audiences' [%a (turn sorted audience-entry-json)]]
  ==
++  visit-shelf-summary-json
  |=  summary=visit-shelf-summary
  ^-  json
  %-  pairs:enjs:format
  :~  ['owner' [%s p=(scot %p owner.summary)]]
      ['shelf' (numb:enjs:format shelf.summary)]
      ['revision' (numb:enjs:format revision.summary)]
      ['title' [%s p=title.summary]]
  ==
++  visit-index-json
  |=  index=visit-index-state
  ^-  json
  %-  pairs:enjs:format
  :~  ['owner' [%s p=(scot %p owner.index)]]
      ['status' [%s p=status.index]]
      ['generation' (numb:enjs:format generation.index)]
      ['shelves' [%a (turn shelves.index visit-shelf-summary-json)]]
  ==
++  visit-shelf-json
  |=  shelf=visit-shelf-state
  ^-  json
  %-  pairs:enjs:format
  :~  ['owner' [%s p=(scot %p owner.shelf)]]
      ['shelf' (numb:enjs:format shelf.shelf)]
      ['status' [%s p=status.shelf]]
      ['generation' (numb:enjs:format generation.shelf)]
      ['revision' (numb:enjs:format revision.shelf)]
      ['snapshot' ?~(snapshot.shelf ~ (public-shelf-json u.snapshot.shelf))]
  ==
++  visits-json
  |=  [index=(unit visit-index-state) shelf=(unit visit-shelf-state)]
  ^-  json
  %-  pairs:enjs:format
  :~  ['index' ?~(index ~ (visit-index-json u.index))]
      ['shelf' ?~(shelf ~ (visit-shelf-json u.shelf))]
  ==
++  visit-index-wire
  |=  [owner=@p generation=@ud]
  ^-  wire
  /visit/index/(scot %p owner)/(scot %ud generation)/libirl
++  visit-shelf-wire
  |=  [owner=@p shelf=@ud generation=@ud]
  ^-  wire
  /visit/shelf/(scot %p owner)/(scot %ud shelf)/(scot %ud generation)/libirl
++  visit-index-path
  |=  visitor=@p
  ^-  path
  /visit/index/(scot %p visitor)
++  visit-shelf-path
  |=  [visitor=@p shelf=@ud]
  ^-  path
  /visit/shelf/(scot %p visitor)/(scot %ud shelf)
++  visit-watch-card
  |=  [owner=@p generation=@ud shelf=(unit @ud) visitor=@p]
  ^-  card
  ?~  shelf
    [%pass (visit-index-wire owner generation) %agent [owner %libirl] %watch (visit-index-path visitor)]
  [%pass (visit-shelf-wire owner u.shelf generation) %agent [owner %libirl] %watch (visit-shelf-path visitor u.shelf)]
++  visit-leave-card
  |=  [owner=@p generation=@ud shelf=(unit @ud) visitor=@p]
  ^-  card
  ?~  shelf
    [%pass (visit-index-wire owner generation) %agent [owner %libirl] %leave ~]
  [%pass (visit-shelf-wire owner u.shelf generation) %agent [owner %libirl] %leave ~]
++  current-visit-leave-cards
  |=  [me=@p index=(unit visit-index-state) shelf=(unit visit-shelf-state)]
  ^-  (list card)
  =/  index-cards=(list card)
    ?~  index  ~
    [(visit-leave-card owner.u.index generation.u.index ~ me) ~]
  =/  shelf-cards=(list card)
    ?~  shelf  ~
    [(visit-leave-card owner.u.shelf generation.u.shelf `shelf.u.shelf me) ~]
  (weld index-cards shelf-cards)
++  restore-visit-cards
  |=  [me=@p wex=boat:gall index=(unit visit-index-state) shelf=(unit visit-shelf-state)]
  ^-  (list card)
  =/  index-cards=(list card)
    ?~  index  ~
    ?.  |(=(status.u.index %pending) =(status.u.index %active))  ~
    =/  wire=wire  (visit-index-wire owner.u.index generation.u.index)
    ?:  (~(has by wex) [wire [owner.u.index %libirl]])  ~
    [(visit-watch-card owner.u.index generation.u.index ~ me) ~]
  =/  shelf-cards=(list card)
    ?~  shelf  ~
    ?.  |(=(status.u.shelf %pending) =(status.u.shelf %active))  ~
    =/  wire=wire  (visit-shelf-wire owner.u.shelf shelf.u.shelf generation.u.shelf)
    ?:  (~(has by wex) [wire [owner.u.shelf %libirl]])  ~
    [(visit-watch-card owner.u.shelf generation.u.shelf `shelf.u.shelf me) ~]
  (weld index-cards shelf-cards)
++  visit-delivery-cards
  |=  [subs=bitt:gall owner=@p works=(map @ud work-record) shelves=(map @ud shelf-record) audiences=(map @ud shelf-audience)]
  ^-  (list card)
  %+  murn  ~(tap by subs)
  |=  [=duct [=ship =path]]
  ^-  (unit card)
  ?+  path  ~
    [%visit %index @ ~]
      =/  path-ship=@p  (slav %p i.t.t.path)
      ?:  !=(ship path-ship)  ~
      ?:  =(ship owner)  ~
      `[%give %fact ~[path] %libirl-visit-index !>([owner=owner shelves=(visit-summaries owner ship shelves audiences)])]
    [%visit %shelf @ @ ~]
      =/  path-ship=@p  (slav %p i.t.t.path)
      =/  shelf-id=@ud  (slav %ud i.t.t.t.path)
      ?:  !=(ship path-ship)  ~
      ?:  =(ship owner)  ~
      =/  old=(unit shelf-record)  (~(get by shelves) shelf-id)
      ?~  old  ~
      =/  audience=shelf-audience  (need (audience-for-shelf shelves audiences shelf-id))
      ?:  !(audience-allows audience ship)
        `[%give %kick ~[path] `ship]
      `[%give %fact ~[path] %libirl-visit-shelf !>([%snapshot (public-shelf owner works u.old)])]
  ==
++  withdraw-visit-cards
  |=  [subs=bitt:gall owner=@p shelf=shelf-record]
  ^-  (list card)
  =/  cards=(list (list card))
    %+  turn  ~(tap by subs)
    |=  [=duct [=ship =path]]
    ^-  (list card)
    ?+  path  ~
      [%visit %shelf @ @ ~]
        =/  path-ship=@p  (slav %p i.t.t.path)
        =/  shelf-id=@ud  (slav %ud i.t.t.t.path)
        ?:  !=(ship path-ship)  ~
        ?:  !=(shelf-id id.shelf)  ~
        ?:  =(ship owner)  ~
        :~  [%give %fact ~[path] %libirl-visit-shelf !>([%removed owner=owner shelf=id.shelf revision=+(revision.shelf)])]
            [%give %kick ~[path] `ship]
        ==
    ==
  (zing cards)
++  visits-fact
  |=  [index=(unit visit-index-state) shelf=(unit visit-shelf-state)]
  ^-  card
  [%give %fact ~[/visits] %json !>((visits-json index shelf))]
++  mail-fact
  |=  box=desk:post
  ^-  card
  [%give %fact ~[/journeys] %json !>((view:post box))]
++  deliver
  |=  [box=desk:post home=@p src=@p peer=@p msg=mail]
  ^-  (quip card desk:post)
  =/  [updated=desk:post letter=(unit mail)]  (route:post box home src peer msg)
  ?~  letter  [[(mail-fact updated) ~] updated]
  =/  w  /post/(scot %p peer)/(scot %ud num.u.letter)/(scot %tas op.u.letter)
  :_  updated
  :~  [%pass w %agent [peer %libirl] %poke %libirl-mail !>(u.letter)]
      (mail-fact updated)
  ==
++  bind-folio
  |=  [current=bindings sid=@ud slot=@ud ext=@t data=@t]
  ^-  bindings
  ?:  =(0 data)
    ?>  =(0 ext)
    (~(del by current) [sid slot])
  ?>  (lien `(list @t)`~['pdf' 'epub' 'md' 'txt'] |=(k=@t =(k ext)))
  ::  10 MiB in base64. The final quartet must have two padding bytes
  ::  at the ceiling; one or zero would allow extra decoded bytes.
  =/  len  (met 3 data)
  ?>  (lte len 13.981.016)
  ?>  |((lth len 13.981.016) =('==' (rsh [3 (sub len 2)] data)))
  =/  result  (~(put by current) [sid slot] [ext data])
  =/  size  (roll ~(val by result) |=([f=folio n=@ud] (add n (met 3 data.f))))
  ?>  (lte size 44.739.264)
  result
++  clear-shelf-files
  |=  [current=bindings sid=@ud before=(list shelf-selection) after=(list shelf-selection)]
  ^-  bindings
  %-  ~(rep by current)
  |=  [[[s=@ud i=@ud] f=folio] acc=bindings]
  ?:  =(sid s)
    =/  keep=?
      %+  lien  before
      |=  prev=shelf-selection
      ?.  =(id.prev i)  %.n
      (lien after |=(p=shelf-selection &(=(id.p i) =(work.p work.prev) =(edition.p edition.prev))))
    ?.  keep  acc
    (~(put by acc) [s i] f)
  (~(put by acc) [s i] f)
++  file-json
  |=  f=folio
  ^-  json
  (pairs:enjs:format ~[['ext' [%s ext.f]] ['data' [%s data.f]]])
++  download-fact
  |=  [token=@ud value=json]
  ^-  card
  =/  out=json  [%a ~[(numb:enjs:format token) value]]
  [%give %fact ~[/downloads] %json !>(out)]
--
%-  agent:dbug
=|  state-10
=*  full  -
=*  store  +>.full
=*  library  +>.store
=*  vault  +>.library
=*  archive  +>.vault
=*  state  +>.archive
^-  agent:gall
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %|) bowl)
++  on-init
  ^-  (quip card _this)
  :_  this
  [%pass /eyre/connect %arvo %e %connect [~ /apps/libirl] dap.bowl]~
++  on-save  !>(full)
++  on-load
  |=  =vase
  ^-  (quip card _this)
  =/  old  !<(versioned-state vase)
  ?:  ?=(%10 -.old)
    :_  this(full old)
    (restore-visit-cards our.bowl wex.bowl visit-index.old visit-shelf.old)
  =.  labels  [~ ~]
  ?:  ?=(%9 -.old)
    :_  this(store old)
    (restore-visit-cards our.bowl wex.bowl visit-index.old visit-shelf.old)
  =.  files  ~
  ?:  ?=(%8 -.old)
    :_  this(library old)
    (restore-visit-cards our.bowl wex.bowl visit-index.old visit-shelf.old)
  ?:  ?=(%7 -.old)
    :_  this(vault old)
    (restore-visit-cards our.bowl wex.bowl visit-index.old visit-shelf.old)
  ?:  ?=(%6 -.old)
    :_  this(archive old)
    (restore-visit-cards our.bowl wex.bowl visit-index.old visit-shelf.old)
  =/  next=state-5
    ?-  -.old
      %0  [%5 ~ ~ (upgrade-state-3 [%3 works=~ editions=~ copies=~ legacy=entries.old work-seq=0 edition-seq=0 copy-seq=0 accession-seq=0 receipts=~ shelves=~ shelf-seq=0 shelf-receipts=~])]
      %1  [%5 ~ ~ (upgrade-state-3 [%3 works=works.old editions=(migrate-editions editions.old) copies=(migrate-copies copies.old) legacy=legacy.old work-seq=work-seq.old edition-seq=edition-seq.old copy-seq=copy-seq.old accession-seq=copy-seq.old receipts=~ shelves=~ shelf-seq=0 shelf-receipts=~])]
      %2  [%5 ~ ~ (upgrade-state-3 [%3 works=works.old editions=editions.old copies=copies.old legacy=legacy.old work-seq=work-seq.old edition-seq=edition-seq.old copy-seq=copy-seq.old accession-seq=accession-seq.old receipts=receipts.old shelves=~ shelf-seq=0 shelf-receipts=~])]
      %3  [%5 ~ ~ (upgrade-state-3 old)]
      %4  [%5 ~ ~ old]
      %5  old
    ==
  =.  archive  [%6 ~ next]
  :_  this
  (restore-visit-cards our.bowl wex.bowl visit-index.state visit-shelf.state)
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ?+    mark  (on-poke:def mark vase)
      %libirl-mail
    ?>  !=(src our):bowl
    =/  [cards=(list card) box=desk:post]  (deliver mailbox our.bowl src.bowl src.bowl !<(mail vase))
    =/  msg  !<(mail vase)
    =.  files  ?:(=('decline' op.msg) (~(del by files) [0 num.msg]) files)
    [cards this(mailbox box)]
      %libirl-action
    ::  Only the owner may accession a physical copy.
    ?>  =(src our):bowl
    =/  act  !<(action vase)
    ?-  -.act
      %bind-file
        ?:  =(0 sid.act)
          ?>  =(0 data.act)
          `this(files (bind-folio files 0 slot.act ext.act data.act))
        ?>  (gth sid.act 0)
        =/  shelf  (~(got by shelves) sid.act)
        ?>  =(rev.act revision.shelf)
        ?>  (lien selections.shelf |=(p=shelf-selection =(slot.act id.p)))
        =/  scope  (need (audience-for-shelf shelves audiences sid.act))
        ?>  =(scope (normalize-shelf-audience viewers.act))
        ?>  |(=(0 data.act) !=(%private kind.scope))
        `this(files (bind-folio files sid.act slot.act ext.act data.act))
      %enclose
        ?>  !=(0 data.act)
        =/  [cards=(list card) box=desk:post]  (deliver mailbox our.bowl src.bowl peer.act ['send' num.act text.act ''])
        [cards this(mailbox box, files (bind-folio files 0 num.act ext.act data.act))]
      %fetch-file
        ?:  =(peer.act our.bowl)
          =/  f  (~(got by files) [sid.act slot.act])
          [[(download-fact token.act (file-json f)) ~] this]
        =/  w  /folio/(scot %p peer.act)/(scot %ud token.act)
        =/  route  /folio/(scot %p our.bowl)/(scot %ud sid.act)/(scot %ud slot.act)/(scot %ud token.act)
        :_  this
        [%pass w %agent [peer.act %libirl] %watch route]~
      %post
        =/  [cards=(list card) box=desk:post]  (deliver mailbox our.bowl src.bowl peer.act message.act)
        =.  files  ?:(=('recall' op.message.act) (~(del by files) [0 num.message.act]) files)
        [cards this(mailbox box)]
      %pin
        ::  One private lead note per physical copy. Never edit the note to pin it.
        =/  rec  (~(got by leaves) lid.act)
        ?>  (lien `(list @t)`~['margin' 'reflection' 'quotation' 'takeaway'] |=(k=@t =(k kind.rec)))
        ?>  (lte enabled.act 1)
        =.  pins
          ?:  =(1 enabled.act)  (~(put by pins) cid.rec lid.act)
          ?.  =(`lid.act (~(get by pins) cid.rec))  pins
          (~(del by pins) cid.rec)
        :_  this
        [%give %fact ~[/register] %json !>((to-json-2 genres.labels pins leaves bin filed works editions copies legacy receipts))]~
      %commonplace
        =/  rec  page.act
        ?>  &(!=(0 lid.rec) (lte (met 3 lid.rec) 128))
        ?>  (lien `(list @t)`~['reflection' 'margin' 'quotation' 'takeaway' 'document' 'started' 'finished' 'reread'] |=(k=@t =(k kind.rec)))
        ?>  &((lte (met 3 locator.rec) 512) (lte (met 3 quote.rec) 16.384) (lte (met 3 body.rec) 65.536))
        =/  event=?  |(=('started' kind.rec) =('finished' kind.rec) =('reread' kind.rec))
        ?>  ?:(event !=(0 locator.rec) |(!=(0 quote.rec) !=(0 body.rec)))
        ?>  |(!=('quotation' kind.rec) !=(0 quote.rec))
        =/  owned  (~(got by copies) cid.rec)
        ?>  (lien editions.owned |=(e=@ud =(e eid.rec)))
        =/  prior  (~(get by leaves) lid.rec)
        =/  updated  rec(rev +(rev.rec))
        ?>  ?~  prior  =(0 rev.rec)
            ?:  =(u.prior updated)  %.y
            &(=(cid.u.prior cid.rec) =(eid.u.prior eid.rec) =(rev.u.prior rev.rec))
        =.  leaves  (~(put by leaves) lid.rec updated)
        :_  this
        [%give %fact ~[/register] %json !>((to-json-2 genres.labels pins leaves bin filed works editions copies legacy receipts))]~
      %accession
        =/  result=[state=state-5 copy=(unit @ud)]
          (apply-accession state (legacy-payload draft.act eny.bowl))
        =.  state  state.result
        =/  remote=(list card)  (visit-delivery-cards sup.bowl our.bowl works shelves audiences)
        =/  local=(list card)  [%give %fact ~[/register] %json !>((to-json-2 genres.labels pins leaves bin filed works editions copies legacy receipts))]~
        :_  this
        (weld remote local)
      %file-copy
        ::  Move the physical object, not its bibliographic identities. Shelves
        ::  reference works/editions and never implicitly publish or withdraw.
        ?>  !=('' request.act)
        =/  entry=filing  +>.act
        =/  seen=(unit filing)  (~(get by filed) request.act)
        ?^  seen
          ?>  =(entry u.seen)
          :_  this
          [%give %fact ~[/register] %json !>((to-json-2 genres.labels pins leaves bin filed works editions copies legacy receipts))]~
        ?>  =(revision.act ~(wyt by filed))
        =/  id=@ud  cid.act
        =/  removing=?  =('trash' direction.act)
        ?>  ?|(removing =('restore' direction.act))
        =/  from  ?:(removing copies bin)
        =/  dest  ?:(removing bin copies)
        =/  book=copy-record-2  (need (~(get by from) id))
        ?<  (~(has by dest) id)
        ?>  =(members.act editions.book)
        =.  from  (~(del by from) id)
        =.  dest  (~(put by dest) id book)
        =.  copies  ?:(removing from dest)
        =.  bin  ?:(removing dest from)
        =.  filed  (~(put by filed) request.act entry)
        :_  this
        [%give %fact ~[/register] %json !>((to-json-2 genres.labels pins leaves bin filed works editions copies legacy receipts))]~
      %catalogue
        =/  p  payload.act
        =/  key  request.p
        =/  replay  (~(has by receipts) key)
        =/  extra  [genre.act before.act prior.act]
        ?:  replay
          ?>  =(extra (~(got by tagged.labels) key))
          ?>  =(p payload:(~(got by receipts) key))
          :_  this
          [%give %fact ~[/register] %json !>((to-json-2 genres.labels pins leaves bin filed works editions copies legacy receipts))]~
        ?>  ?~(genre.act & &(!=('' u.genre.act) (lte (met 3 u.genre.act) 256)))
        =/  result=[state=state-5 copy=(unit @ud)]
          ?:  =('correct' choice.p)
            =/  cid  (need copy.p)
            ?>  =(before.act (~(get by genres.labels) cid))
            (correct-record state key draft.p (need prior.act) (need work.p) (need edition.p) cid)
          ?>  ?&(?=(~ prior.act) ?=(~ before.act) ?=(~ copy.p))
          (apply-accession state p)
        =/  id  (need copy.result)
        =.  state  state.result
        =.  tagged.labels  (~(put by tagged.labels) key extra)
        =.  genres.labels  ?~(genre.act (~(del by genres.labels) id) (~(put by genres.labels) id u.genre.act))
        :_  this
        [%give %fact ~[/register] %json !>((to-json-2 genres.labels pins leaves bin filed works editions copies legacy receipts))]~
      %correct
        ?>  !(~(has by tagged.labels) request.act)
        =/  result=[state=state-5 copy=(unit @ud)]
          (correct-record state request.act draft.act expected.act work.act edition.act copy.act)
        =.  state  state.result
        :_  this
        [%give %fact ~[/register] %json !>((to-json-2 genres.labels pins leaves bin filed works editions copies legacy receipts))]~
      %accession-desk
        ?>  !(~(has by tagged.labels) request.payload.act)
        =/  result=[state=state-5 copy=(unit @ud)]
          (apply-accession state payload.act)
        =.  state  state.result
        =/  remote=(list card)  (visit-delivery-cards sup.bowl our.bowl works shelves audiences)
        =/  local=(list card)  [%give %fact ~[/register] %json !>((to-json-2 genres.labels pins leaves bin filed works editions copies legacy receipts))]~
        :_  this
        (weld remote local)
      %shelf-save
        =/  result=shelf-result
          (apply-shelf-save works.state editions.state shelves.state shelf-seq.state shelf-receipts.state payload.act)
        =/  prior  (~(get by shelves) shelf.result)
        =/  next-shelf  (~(got by shelves.result) shelf.result)
        =.  files  (clear-shelf-files files shelf.result ?~(prior ~ selections.u.prior) selections.next-shelf)
        =.  state
          state(shelves shelves.result, shelf-seq shelf-seq.result, shelf-receipts shelf-receipts.result)
        =/  remote=(list card)
          (visit-delivery-cards sup.bowl our.bowl works.state shelves.state audiences.state)
        =/  local=(list card)
          :~  [%give %fact ~[/shelves] %json !>((shelf-index-json shelves.state shelf-receipts.state))]
              [%give %fact ~[/shelf-preview] %json !>((public-shelves-json our.bowl works.state shelves.state))]
              [%give %fact ~[/shelf-audiences] %json !>((shelf-audiences-json shelves.state audiences.state))]
          ==
        :_  this
        (weld remote local)
      %shelf-update
        =/  result=shelf-result
          (apply-shelf-save works.state editions.state shelves.state shelf-seq.state shelf-receipts.state payload.act)
        =/  normalized=shelf-audience
          (normalize-shelf-audience audience.act)
        ?>  (valid-shelf-audience normalized)
        ::  A duplicate save acknowledges the existing receipt, never its old audience.
        =/  next-audiences=(map @ud shelf-audience)
          ?:  (~(has by shelf-receipts.state) request.payload.act)  audiences.state
          (~(put by audiences.state) shelf.result normalized)
        =.  files
          ?:  =(audiences.state next-audiences)  files
          (clear-shelf-files files shelf.result ~ ~)
        =/  prior  (~(get by shelves) shelf.result)
        =/  next-shelf  (~(got by shelves.result) shelf.result)
        =.  files  (clear-shelf-files files shelf.result ?~(prior ~ selections.u.prior) selections.next-shelf)
        =.  state
          state(shelves shelves.result, shelf-seq shelf-seq.result, shelf-receipts shelf-receipts.result, audiences next-audiences)
        =/  remote=(list card)
          (visit-delivery-cards sup.bowl our.bowl works.state shelves.state audiences.state)
        =/  local=(list card)
          :~  [%give %fact ~[/shelves] %json !>((shelf-index-json shelves.state shelf-receipts.state))]
              [%give %fact ~[/shelf-preview] %json !>((public-shelves-json our.bowl works.state shelves.state))]
              [%give %fact ~[/shelf-audiences] %json !>((shelf-audiences-json shelves.state audiences.state))]
          ==
        :_  this
        (weld remote local)
      %shelf-audience
        =/  old=(unit shelf-record)  (~(get by shelves.state) id.act)
        ?>  ?=(^ old)
        =/  normalized=shelf-audience
          (normalize-shelf-audience audience.act)
        ?>  (valid-shelf-audience normalized)
        =.  files
          ?:  =(`normalized (~(get by audiences.state) id.act))  files
          (clear-shelf-files files id.act ~ ~)
        =.  audiences.state  (~(put by audiences.state) id.act normalized)
        =/  remote=(list card)
          (visit-delivery-cards sup.bowl our.bowl works.state shelves.state audiences.state)
        =/  local=(list card)  [%give %fact ~[/shelf-audiences] %json !>((shelf-audiences-json shelves.state audiences.state))]~
        :_  this
        (weld remote local)
      %shelf-withdraw
        =/  old=(unit shelf-record)  (~(get by shelves.state) id.act)
        ?>  ?=(^ old)
        =/  removed-shelf=shelf-record  u.old
        ::  Remove only from visitor delivery; retain the private composition.
        =/  remaining  (~(del by shelves.state) id.act)
        =/  retained=shelf-record  removed-shelf(revision +(revision.removed-shelf))
        =.  files  (clear-shelf-files files id.act ~ ~)
        =.  shelves.state  (~(put by shelves.state) id.act retained)
        =.  audiences.state  (~(del by audiences.state) id.act)
        =/  removed=(list card)  (withdraw-visit-cards sup.bowl our.bowl removed-shelf)
        =/  remote=(list card)
          (visit-delivery-cards sup.bowl our.bowl works.state remaining audiences.state)
        =/  local=(list card)
          :~  [%give %fact ~[/shelves] %json !>((shelf-index-json shelves.state shelf-receipts.state))]
              [%give %fact ~[/shelf-preview] %json !>((public-shelves-json our.bowl works.state shelves.state))]
              [%give %fact ~[/shelf-audiences] %json !>((shelf-audiences-json shelves.state audiences.state))]
          ==
        :_  this
        (weld removed (weld remote local))
      %visit-follow
        ?>  !=(owner.act our.bowl)
        =/  leave=(list card)  (current-visit-leave-cards our.bowl visit-index.state visit-shelf.state)
        =/  generation=@ud  +(visit-seq.state)
        =.  visit-seq.state  generation
        =.  visit-index.state  [~ u=[owner=owner.act status=%pending generation=generation shelves=~]]
        =.  visit-shelf.state  ~
        =/  watch=card  (visit-watch-card owner.act generation ~ our.bowl)
        :_  this
        (weld leave ~[watch (visits-fact visit-index.state visit-shelf.state)])
      %visit-open
        ?>  !=(owner.act our.bowl)
        =/  leave-shelf=(list card)
          ?~  visit-shelf.state  ~
          [(visit-leave-card owner.u.visit-shelf.state generation.u.visit-shelf.state `shelf.u.visit-shelf.state our.bowl) ~]
        =/  leave-index=(list card)
          ?~  visit-index.state  ~
          ?:  =(owner.u.visit-index.state owner.act)  ~
          [(visit-leave-card owner.u.visit-index.state generation.u.visit-index.state ~ our.bowl) ~]
        =/  keep-index=(unit visit-index-state)
          ?~  visit-index.state  ~
          ?:  =(owner.u.visit-index.state owner.act)  visit-index.state  ~
        =/  generation=@ud  +(visit-seq.state)
        =.  visit-seq.state  generation
        =.  visit-index.state  keep-index
        =.  visit-shelf.state  [~ u=[owner=owner.act shelf=shelf.act status=%pending generation=generation revision=0 snapshot=~]]
        =/  watch=card  (visit-watch-card owner.act generation `shelf.act our.bowl)
        :_  this
        (weld (weld leave-shelf leave-index) ~[watch (visits-fact visit-index.state visit-shelf.state)])
      %visit-close
        =/  current-owner=(unit @p)
          ?~  visit-index.state
            ?~  visit-shelf.state  ~
            `owner.u.visit-shelf.state
          `owner.u.visit-index.state
        ?>  ?~  current-owner  %.y
            =(owner.act u.current-owner)
        =/  leave=(list card)  (current-visit-leave-cards our.bowl visit-index.state visit-shelf.state)
        =.  visit-index.state  ~
        =.  visit-shelf.state  ~
        =/  local=(list card)  [(visits-fact ~ ~) ~]
        :_  this
        (weld leave local)
    ==
  ::
      %handle-http-request
    =+  !<([id=@ta req=inbound-request:eyre] vase)
    :_  this
    %+  give-simple-payload:app:server  id
    %+  require-authorization-simple:app:server  req
    ?.  =(%'GET' method.request.req)  [[405 ~] ~]
    ::  The Landscape tile. Inside the docket, it is too slow to parse.
    ?:  =('/apps/libirl/isle-of-babel.webp' url.request.req)
      [[200 ~[['content-type' 'image/webp'] max-1-da:gen:server]] `isle]
    ::  Lets a phone install the page as an app. The icon is the launcher
    ::  hexagon: it stays legible when a phone draws it small in one colour.
    ?:  =('/apps/libirl/icon.webp' url.request.req)
      [[200 ~[['content-type' 'image/webp'] max-1-da:gen:server]] `icon]
    ?:  =('/apps/libirl/manifest.json' url.request.req)
      (json-response:gen:server manifest)
    (html-response:gen:server (as-octs:mimes:html page))
  ==
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?+    path  (on-watch:def path)
      [%http-response *]  `this
      [%downloads ~]
    ?>  =(src our):bowl
    `this
      [%folio @ @ @ @ ~]
    ?>  =(src.bowl (slav %p i.t.path))
    =/  sid  (slav %ud i.t.t.path)
    =/  slot  (slav %ud i.t.t.t.path)
    =/  allowed=?
      ?:  =(0 sid)
        =/  letter  (~(got by pages.sent.mailbox) slot)
        &(=(src.bowl reader.letter) ?=([?(%reading %returned) *] status.letter))
      (audience-allows (need (audience-for-shelf shelves audiences sid)) src.bowl)
    ?>  allowed
    =/  file  (~(got by files) [sid slot])
    :_  this
    :~  [%give %fact ~ %json !>((file-json file))]
        [%give %kick ~[path] `src.bowl]
    ==
      [%journeys ~]
    ?>  =(src our):bowl
    [[[%give %fact ~ %json !>((view:post mailbox))] ~] this]
      [%register ~]
    ?>  =(src our):bowl
    :_  this
    [%give %fact ~ %json !>((to-json-2 genres.labels pins leaves bin filed works editions copies legacy receipts))]~
      [%shelves ~]
    ?>  =(src our):bowl
    :_  this
    [%give %fact ~ %json !>((shelf-index-json shelves shelf-receipts))]~
      [%shelf-preview ~]
    ?>  =(src our):bowl
    :_  this
    [%give %fact ~ %json !>((public-shelves-json our.bowl works shelves))]~
      [%shelf-audiences ~]
    ?>  =(src our):bowl
    :_  this
    [%give %fact ~ %json !>((shelf-audiences-json shelves audiences))]~
      [%visits ~]
    ?>  =(src our):bowl
    :_  this
    [%give %fact ~ %json !>((visits-json visit-index visit-shelf))]~
      [%visit %index @ ~]
    =/  visitor=@p  (slav %p i.t.t.path)
    ?>  !=(src our):bowl
    ?>  =(src.bowl visitor)
    :_  this
    [%give %fact ~ %libirl-visit-index !>([owner=our.bowl shelves=(visit-summaries our.bowl src.bowl shelves audiences)])]~
      [%visit %shelf @ @ ~]
    =/  visitor=@p  (slav %p i.t.t.path)
    =/  shelf-id=@ud  (slav %ud i.t.t.t.path)
    ?>  !=(src our):bowl
    ?>  =(src.bowl visitor)
    =/  old=(unit shelf-record)  (~(get by shelves) shelf-id)
    ?>  ?=(^ old)
    =/  audience=shelf-audience  (need (audience-for-shelf shelves audiences shelf-id))
    ?>  (audience-allows audience src.bowl)
    :_  this
    [%give %fact ~ %libirl-visit-shelf !>([%snapshot (public-shelf our.bowl works u.old)])]~
  ==
++  on-peek
  |=  =path
  ^-  (unit (unit cage))
  ?+  path  (on-peek:def path)
    [%x %commonplace ~]
    ?>  =(src our):bowl
    ``json+!>((leaves-json leaves))
    [%x %register ~]
    ?>  =(src our):bowl
    ``json+!>((to-json-2 genres.labels pins leaves bin filed works editions copies legacy receipts))
    [%x %shelves ~]
    ?>  =(src our):bowl
    ``json+!>((shelf-index-json shelves shelf-receipts))
    [%x %shelf-preview ~]
    ?>  =(src our):bowl
    ``json+!>((public-shelves-json our.bowl works shelves))
    [%x %shelf-audiences ~]
    ?>  =(src our):bowl
    ``json+!>((shelf-audiences-json shelves audiences))
    [%x %visits ~]
    ?>  =(src our):bowl
    ``json+!>((visits-json visit-index visit-shelf))
  ==
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?.  ?=([%eyre %bound *] sign-arvo)  (on-arvo:def wire sign-arvo)
  ~?  !accepted.sign-arvo  [dap.bowl %could-not-bind binding.sign-arvo]
  `this
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?+  wire  (on-agent:def wire sign)
    [%folio @ @ ~]
      =/  token  (slav %ud i.t.t.wire)
      ?:  ?=(%watch-ack -.sign)
        ?~  p.sign  `this
        [[(download-fact token ~) ~] this]
      ?.  ?=(%fact -.sign)  `this
      ?>  =(src.bowl (slav %p i.t.wire))
      ?>  =(%json p.cage.sign)
      =/  payload=json  !<(json q.cage.sign)
      [[(download-fact token payload) ~] this]
    [%post @ @ @ ~]
      ?.  ?=(%poke-ack -.sign)  `this
      ?~  p.sign  `this
      =/  peer  (slav %p i.t.wire)
      =/  key  [peer (slav %ud i.t.t.wire)]
      =.  failure.mailbox  (crip "{<peer>} did not accept {<i.t.t.t.wire>}. Check their library.")
      =/  prev  (~(get by got.mailbox) key)
      ?~  prev  [[(mail-fact mailbox) ~] this]
      ?.  =(stage.u.prev i.t.t.t.wire)  [[(mail-fact mailbox) ~] this]
      =/  reset  ?:(=('return' stage.u.prev) 'reading' 'offered')
      =.  got.mailbox  (~(put by got.mailbox) key u.prev(stage reset))
      [[(mail-fact mailbox) ~] this]
    [%visit %index @ @ %libirl ~]
      =/  remote-owner=@p  (slav %p i.t.t.wire)
      =/  generation=@ud  (slav %ud i.t.t.t.wire)
      ?~  visit-index  `this
      =/  current=visit-index-state  u.visit-index
      ?.  =(owner.u.visit-index remote-owner)  `this
      ?.  =(generation.u.visit-index generation)  `this
      ?.  =(src.bowl remote-owner)  `this
      ?+  -.sign  (on-agent:def wire sign)
        %fact
          ?.  ?=(%libirl-visit-index p.cage.sign)  `this
          ?.  |(=(status.u.visit-index %pending) =(status.u.visit-index %active))  `this
          =/  snapshot=visit-index-snapshot  !<(visit-index-snapshot q.cage.sign)
          ?.  =(owner.snapshot remote-owner)  `this
          ?.  !(lien shelves.snapshot |=(summary=visit-shelf-summary !=(owner.summary remote-owner)))  `this
          =/  updated=visit-index-state
            [owner=owner.current status=%active generation=generation.current shelves=shelves.snapshot]
          =.  visit-index.state  [~ u=updated]
          :_  this
          [(visits-fact visit-index.state visit-shelf.state) ~]
        %watch-ack
          ?.  |(=(status.u.visit-index %pending) =(status.u.visit-index %active))  `this
          =/  updated=visit-index-state
            ?~  p.sign
              [owner=owner.current status=%active generation=generation.current shelves=shelves.current]
            [owner=owner.current status=%refused generation=generation.current shelves=~]
          =.  visit-index.state  [~ u=updated]
          ?~  p.sign
            :_  this
            [(visits-fact visit-index.state visit-shelf.state) ~]
          =/  leave-shelf=(list card)
            ?~  visit-shelf.state  ~
            [(visit-leave-card owner.u.visit-shelf.state generation.u.visit-shelf.state `shelf.u.visit-shelf.state our.bowl) ~]
          =.  visit-shelf.state  ~
          :_  this
          (weld leave-shelf ~[(visits-fact visit-index.state visit-shelf.state)])
        %kick
          =/  updated=visit-index-state
            [owner=owner.current status=%unavailable generation=generation.current shelves=~]
          =.  visit-index.state  [~ u=updated]
          =/  leave-shelf=(list card)
            ?~  visit-shelf.state  ~
            [(visit-leave-card owner.u.visit-shelf.state generation.u.visit-shelf.state `shelf.u.visit-shelf.state our.bowl) ~]
          =.  visit-shelf.state  ~
          :_  this
          (weld leave-shelf ~[(visits-fact visit-index.state visit-shelf.state)])
      ==
    [%visit %shelf @ @ @ %libirl ~]
      =/  remote-owner=@p  (slav %p i.t.t.wire)
      =/  shelf-id=@ud  (slav %ud i.t.t.t.wire)
      =/  generation=@ud  (slav %ud i.t.t.t.t.wire)
      ?~  visit-shelf  `this
      =/  current=visit-shelf-state  u.visit-shelf
      ?.  =(owner.u.visit-shelf remote-owner)  `this
      ?.  =(shelf.u.visit-shelf shelf-id)  `this
      ?.  =(generation.u.visit-shelf generation)  `this
      ?.  =(src.bowl remote-owner)  `this
      ?+  -.sign  (on-agent:def wire sign)
        %fact
          ?.  ?=(%libirl-visit-shelf p.cage.sign)  `this
          ?.  |(=(status.u.visit-shelf %pending) =(status.u.visit-shelf %active))  `this
          =/  fact=visit-shelf-fact  !<(visit-shelf-fact q.cage.sign)
          ?-  -.fact
            %snapshot
              =/  public=public-shelf-1  shelf.fact
              ?.  =(1 version.public)  `this
              ?.  =(owner.public remote-owner)  `this
              ?.  =(shelf.public shelf-id)  `this
              ?.  (gth revision.public revision.u.visit-shelf)  `this
              =/  updated=visit-shelf-state
                [owner=owner.current shelf=shelf.current status=%active generation=generation.current revision=revision.public snapshot=`public]
              =.  visit-shelf.state  [~ u=updated]
              :_  this
              [(visits-fact visit-index.state visit-shelf.state) ~]
            %removed
              ?.  =(owner.fact remote-owner)  `this
              ?.  =(shelf.fact shelf-id)  `this
              ?.  (gte revision.fact revision.u.visit-shelf)  `this
              =/  updated=visit-shelf-state
                [owner=owner.current shelf=shelf.current status=%withdrawn generation=generation.current revision=revision.fact snapshot=~]
              =.  visit-shelf.state  [~ u=updated]
              :_  this
              [(visits-fact visit-index.state visit-shelf.state) ~]
          ==
        %watch-ack
          ?.  |(=(status.u.visit-shelf %pending) =(status.u.visit-shelf %active))  `this
          =/  updated=visit-shelf-state
            ?~  p.sign
              [owner=owner.current shelf=shelf.current status=%active generation=generation.current revision=revision.current snapshot=snapshot.current]
            [owner=owner.current shelf=shelf.current status=%refused generation=generation.current revision=revision.current snapshot=~]
          =.  visit-shelf.state  [~ u=updated]
          :_  this
          [(visits-fact visit-index.state visit-shelf.state) ~]
        %kick
          ?:  =(status.u.visit-shelf %withdrawn)  `this
          =/  updated=visit-shelf-state
            [owner=owner.current shelf=shelf.current status=%unavailable generation=generation.current revision=revision.current snapshot=~]
          =.  visit-shelf.state  [~ u=updated]
          :_  this
          [(visits-fact visit-index.state visit-shelf.state) ~]
      ==
  ==
++  on-leave  on-leave:def
++  on-fail   on-fail:def
--
