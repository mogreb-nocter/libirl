::  What this app knows, and what you can ask it to do.
|%
+$  entry   @t
::  Legacy state-0 strings stay separate from accessioned books.
::  Work, edition and copy identities are the keys of their respective maps.
+$  work-record  @t
+$  edition-record  [work=@ud credit=(unit @t) edition=(unit @t) isbn=(unit @t) series=(unit @t) volume=(unit @t)]
+$  copy-record  @ud
+$  accession-draft  [title=@t credit=(unit @t) edition=(unit @t) isbn=(unit @t) series=(unit @t) volume=(unit @t)]
+$  register-row  [copy=@ud work=@ud edition=@ud title=@t credit=(unit @t) edition-statement=(unit @t) isbn=(unit @t) series=(unit @t) volume=(unit @t)]
::  LAB-02 records. Old types above are intentionally unchanged for migration.
+$  accession-draft-2  [title=@t credit=(unit @t) translator=(unit @t) publisher=(unit @t) year=(unit @t) edition=(unit @t) isbn=(unit @t) series=(unit @t) volume=(unit @t) location=(unit @t) source=(unit @t)]
+$  edition-record-2  [work=@ud credit=(unit @t) translator=(unit @t) publisher=(unit @t) year=(unit @t) edition=(unit @t) isbn-raw=(unit @t) isbn-normalized=(unit @t) series=(unit @t) volume=(unit @t) source=(unit @t)]
+$  copy-record-2  [editions=(list @ud) location=(unit @t) accession=@ud intake=(unit accession-draft-2)]
+$  accession-payload-2  [request=@t draft=accession-draft-2 choice=@t work=(unit @ud) edition=(unit @ud) copy=(unit @ud)]
+$  receipt-record  [request=@t payload=accession-payload-2 copy=(unit @ud)]
+$  shelf-selection-input  [id=(unit @ud) position=@ud work=@ud edition=(unit @ud) credit=(unit @t) translator=(unit @t) publisher=(unit @t) year=(unit @t) edition-statement=(unit @t) series=(unit @t) volume=(unit @t) inscription=(unit @t)]
+$  shelf-selection  [id=@ud position=@ud work=@ud edition=(unit @ud) credit=(unit @t) translator=(unit @t) publisher=(unit @t) year=(unit @t) edition-statement=(unit @t) series=(unit @t) volume=(unit @t) inscription=(unit @t)]
+$  shelf-record  [id=@ud title=@t introduction=(unit @t) selections=(list shelf-selection) selection-seq=@ud revision=@ud]
+$  shelf-payload  [request=@t id=(unit @ud) revision=@ud title=@t introduction=(unit @t) selections=(list shelf-selection-input)]
+$  shelf-receipt  [payload=shelf-payload shelf=@ud revision=@ud]
+$  shelf-result  [shelves=(map @ud shelf-record) shelf-seq=@ud shelf-receipts=(map @t shelf-receipt) shelf=@ud revision=@ud]
+$  shelf-material  [selections=(list shelf-selection) next=@ud]
+$  public-position-1  [selection=@ud position=@ud title=@t credit=(unit @t) translator=(unit @t) publisher=(unit @t) year=(unit @t) edition=(unit @t) series=(unit @t) volume=(unit @t) inscription=(unit @t)]
+$  public-shelf-1  [version=@ud owner=@p shelf=@ud revision=@ud title=@t introduction=(unit @t) positions=(list public-position-1)]
+$  shelf-audience  [kind=@tas ships=(list @p)]
+$  visit-shelf-summary  [owner=@p shelf=@ud revision=@ud title=@t]
+$  visit-index-snapshot  [owner=@p shelves=(list visit-shelf-summary)]
+$  visit-shelf-fact
  $%  [%snapshot shelf=public-shelf-1]
      [%removed owner=@p shelf=@ud revision=@ud]
  ==
+$  visit-index-state  [owner=@p status=@tas generation=@ud shelves=(list visit-shelf-summary)]
+$  visit-shelf-state  [owner=@p shelf=@ud status=@tas generation=@ud revision=@ud snapshot=(unit public-shelf-1)]
+$  register-row-2  [copy=@ud work=@ud edition=@ud accession=@ud title=@t credit=(unit @t) translator=(unit @t) publisher=(unit @t) year=(unit @t) edition-statement=(unit @t) isbn-raw=(unit @t) isbn-normalized=(unit @t) isbn-status=@tas series=(unit @t) volume=(unit @t) location=(unit @t) source=(unit @t)]
+$  leaf  [lid=@t cid=@ud eid=@ud rev=@ud kind=@t locator=@t quote=@t body=@t]
+$  passage  [title=@t locator=@t excerpt=@t question=@t]
+$  mail  [op=@t num=@ud text=passage reply=@t]
+$  action
  $%  [%accession draft=accession-draft]
      [%accession-desk payload=accession-payload-2]
      [%catalogue payload=accession-payload-2 genre=(unit @t) before=(unit @t) prior=(unit accession-draft-2)]
      [%bind-file sid=@ud slot=@ud rev=@ud viewers=shelf-audience ext=@t data=@t]
      [%enclose peer=@p num=@ud text=passage ext=@t data=@t]
      [%fetch-file peer=@p sid=@ud slot=@ud token=@ud]
      [%post peer=@p message=mail]
      [%pin lid=@t enabled=@ud]
      [%commonplace page=leaf]
      [%file-copy request=@t cid=@ud revision=@ud direction=@t members=(list @ud)]
      [%correct request=@t draft=accession-draft-2 expected=accession-draft-2 work=@ud edition=@ud copy=@ud]
      [%shelf-save payload=shelf-payload]
      [%shelf-update payload=shelf-payload audience=shelf-audience]
      [%shelf-audience id=@ud audience=shelf-audience]
      [%shelf-withdraw id=@ud]
      [%visit-follow owner=@p]
      [%visit-open owner=@p shelf=@ud]
      [%visit-close owner=@p]
  ==
++  valid-shelf-order
  |=  [inputs=(list shelf-selection-input) index=@ud]
  ^-  ?
  =/  initial=[index=@ud ok=?]  [index %.y]
  =/  final=[index=@ud ok=?]
    %+  roll  inputs
    |=  [input=shelf-selection-input state=_initial]
    =/  position-ok=?  =(index.state position.input)
    [+(index.state) &(position-ok ok.state)]
  ok.final
++  valid-shelf-reference
  |=  [works=(map @ud work-record) editions=(map @ud edition-record-2) input=shelf-selection-input]
  ^-  ?
  =/  edition-ok=?
    ?~  edition.input  %.y
    =/  found=(unit edition-record-2)  (~(get by editions) u.edition.input)
    ?~  found  %.n
    =(work.input work.u.found)
  ?&  (~(has by works) work.input)
      edition-ok
  ==
++  valid-shelf-references
  |=  [works=(map @ud work-record) editions=(map @ud edition-record-2) inputs=(list shelf-selection-input)]
  ^-  ?
  !(lien inputs |=(input=shelf-selection-input !(valid-shelf-reference works editions input)))
++  retained-shelf-id
  |=  [existing=(list shelf-selection) input=shelf-selection-input]
  ^-  ?
  ?~  id.input  %.y
  (lien existing |=(old=shelf-selection =(id.old u.id.input)))
++  valid-shelf-ids
  |=  [existing=(list shelf-selection) inputs=(list shelf-selection-input) seen=(list @ud)]
  ^-  ?
  =/  retained=?
    !(lien inputs |=(input=shelf-selection-input !(retained-shelf-id existing input)))
  =/  initial=[seen=(list @ud) duplicate=?]  [seen %.n]
  =/  final=[seen=(list @ud) duplicate=?]
    %+  roll  inputs
    |=  [input=shelf-selection-input state=_initial]
    =/  duplicate-now=?
      ?~  id.input  %.n
      (lien seen.state |=(old=@ud =(old u.id.input)))
    =/  next-seen=(list @ud)
      ?~  id.input  seen.state
      [u.id.input seen.state]
    =/  duplicate-next=?  |(duplicate.state duplicate-now)
    [next-seen duplicate-next]
  ?&  retained
      !duplicate.final
  ==
++  materialize-shelf-selections
  |=  [inputs=(list shelf-selection-input) next=@ud]
  ^-  shelf-material
  =/  initial=shelf-material  [~ next]
  =/  reversed=shelf-material
    %+  roll  inputs
    |=  [input=shelf-selection-input state=_initial]
    =/  id=@ud  ?~(id.input +(next.state) u.id.input)
    =/  new-next=@ud  ?~(id.input +(next.state) next.state)
    =/  chosen=shelf-selection
      [id position.input work.input edition.input credit.input translator.input publisher.input year.input edition-statement.input series.input volume.input inscription.input]
    [selections=[chosen selections.state] next=new-next]
  [(flop selections.reversed) next.reversed]
++  save-new-shelf
  |=  [works=(map @ud work-record) editions=(map @ud edition-record-2) shelves=(map @ud shelf-record) shelf-seq=@ud shelf-receipts=(map @t shelf-receipt) payload=shelf-payload]
  ^-  shelf-result
  ?>  ?=(~ id.payload)
  ?>  =(0 revision.payload)
  ?>  !=('' title.payload)
  ?>  (valid-shelf-order selections.payload 0)
  ?>  (valid-shelf-references works editions selections.payload)
  ?>  (valid-shelf-ids ~ selections.payload ~)
  =/  material=shelf-material  (materialize-shelf-selections selections.payload 0)
  =/  shelf-id=@ud  +(shelf-seq)
  =/  shelf=shelf-record
    [shelf-id title.payload introduction.payload selections.material next.material 1]
  =/  new-shelves=(map @ud shelf-record)  (~(put by shelves) shelf-id shelf)
  =/  new-receipts=(map @t shelf-receipt)  (~(put by shelf-receipts) request.payload [payload shelf-id 1])
  [new-shelves shelf-id new-receipts shelf-id 1]
++  save-existing-shelf
  |=  [works=(map @ud work-record) editions=(map @ud edition-record-2) shelves=(map @ud shelf-record) shelf-seq=@ud shelf-receipts=(map @t shelf-receipt) payload=shelf-payload shelf-id=@ud]
  ^-  shelf-result
  =/  old=(unit shelf-record)  (~(get by shelves) shelf-id)
  ?>  ?=(^ old)
  =/  shelf=shelf-record  u.old
  ?>  =(revision.payload revision.shelf)
  ?>  !=('' title.payload)
  ?>  (valid-shelf-order selections.payload 0)
  ?>  (valid-shelf-references works editions selections.payload)
  ?>  (valid-shelf-ids selections.shelf selections.payload ~)
  =/  material=shelf-material  (materialize-shelf-selections selections.payload selection-seq.shelf)
  =/  next-revision=@ud  +(revision.shelf)
  =/  updated=shelf-record
    [id.shelf title.payload introduction.payload selections.material next.material next-revision]
  =/  new-shelves=(map @ud shelf-record)  (~(put by shelves) shelf-id updated)
  =/  new-receipts=(map @t shelf-receipt)  (~(put by shelf-receipts) request.payload [payload shelf-id next-revision])
  [new-shelves shelf-seq new-receipts shelf-id next-revision]
++  apply-shelf-save
  |=  [works=(map @ud work-record) editions=(map @ud edition-record-2) shelves=(map @ud shelf-record) shelf-seq=@ud shelf-receipts=(map @t shelf-receipt) payload=shelf-payload]
  ^-  shelf-result
  ?>  !=('' request.payload)
  =/  old-receipt=(unit shelf-receipt)  (~(get by shelf-receipts) request.payload)
  ?~  old-receipt
    ?~  id.payload
      (save-new-shelf works editions shelves shelf-seq shelf-receipts payload)
    (save-existing-shelf works editions shelves shelf-seq shelf-receipts payload u.id.payload)
  =/  receipt=shelf-receipt  u.old-receipt
  ?>  =(payload payload.receipt)
  =/  current=(unit shelf-record)  (~(get by shelves) shelf.receipt)
  =/  current-revision=@ud
    ?~  current  revision.receipt
    revision.u.current
  [shelves shelf-seq shelf-receipts shelf.receipt current-revision]
++  public-shelf
  |=  [owner=@p works=(map @ud work-record) shelf=shelf-record]
  ^-  public-shelf-1
  =/  positions=(list public-position-1)
    %+  turn  selections.shelf
    |=  selection=shelf-selection
    =/  title=@t  (need (~(get by works) work.selection))
    [id.selection position.selection title credit.selection translator.selection publisher.selection year.selection edition-statement.selection series.selection volume.selection inscription.selection]
  [1 owner id.shelf revision.shelf title.shelf introduction.shelf positions]
++  public-shelves
  |=  [owner=@p works=(map @ud work-record) shelves=(map @ud shelf-record)]
  ^-  (list public-shelf-1)
  (turn ~(val by shelves) |=(shelf=shelf-record (public-shelf owner works shelf)))
++  shelf-json-text
  |=  value=(unit @t)
  ^-  json
  ?~  value  ~
  [%s p=u.value]
++  shelf-json-number
  |=  value=(unit @ud)
  ^-  json
  ?~  value  ~
  (numb:enjs:format u.value)
++  public-position-json
  |=  position=public-position-1
  ^-  json
  %-  pairs:enjs:format
  :~  ['selection' (numb:enjs:format selection.position)]
      ['position' (numb:enjs:format position.position)]
      ['title' [%s p=title.position]]
      ['credit' (shelf-json-text credit.position)]
      ['translator' (shelf-json-text translator.position)]
      ['publisher' (shelf-json-text publisher.position)]
      ['year' (shelf-json-text year.position)]
      ['edition' (shelf-json-text edition.position)]
      ['series' (shelf-json-text series.position)]
      ['volume' (shelf-json-text volume.position)]
      ['inscription' (shelf-json-text inscription.position)]
  ==
++  public-shelf-json
  |=  shelf=public-shelf-1
  ^-  json
  %-  pairs:enjs:format
  :~  ['version' (numb:enjs:format version.shelf)]
      ['owner' [%s p=(scot %p owner.shelf)]]
      ['shelf' (numb:enjs:format shelf.shelf)]
      ['revision' (numb:enjs:format revision.shelf)]
      ['title' [%s p=title.shelf]]
      ['introduction' (shelf-json-text introduction.shelf)]
      ['positions' [%a (turn positions.shelf public-position-json)]]
  ==
++  public-shelves-json
  |=  [owner=@p works=(map @ud work-record) shelves=(map @ud shelf-record)]
  ^-  json
  [%a (turn (public-shelves owner works shelves) public-shelf-json)]
++  normalize-shelf-audience
  |=  audience=shelf-audience
  ^-  shelf-audience
  ?:  =(%restricted kind.audience)
    audience(ships ~(tap in (sy ships.audience)))
  audience(ships ~)
++  valid-shelf-audience
  |=  audience=shelf-audience
  ^-  ?
  ?:  =(%private kind.audience)  ?=(~ ships.audience)
  ?:  =(%visiting kind.audience)  ?=(~ ships.audience)
  =(%restricted kind.audience)
++  audience-allows
  |=  [audience=shelf-audience ship=@p]
  ^-  ?
  ?:  =(%private kind.audience)  %.n
  ?:  =(%visiting kind.audience)  %.y
  ?:  =(%restricted kind.audience)
    (~(has in (sy ships.audience)) ship)
  %.n
++  audience-for-shelf
  |=  [shelves=(map @ud shelf-record) audiences=(map @ud shelf-audience) id=@ud]
  ^-  (unit shelf-audience)
  =/  shelf=(unit shelf-record)  (~(get by shelves) id)
  ?~  shelf  ~
  =/  audience=(unit shelf-audience)  (~(get by audiences) id)
  ?~  audience  [~ u=[kind=%private ships=~]]
  audience
++  visit-summary
  |=  [owner=@p shelf=shelf-record]
  ^-  visit-shelf-summary
  [owner=owner shelf=id.shelf revision=revision.shelf title=title.shelf]
++  visit-summaries
  |=  [owner=@p ship=@p shelves=(map @ud shelf-record) audiences=(map @ud shelf-audience)]
  ^-  (list visit-shelf-summary)
  =/  filtered=(list visit-shelf-summary)
    %+  murn
      ~(val by shelves)
    |=  shelf=shelf-record
    ^-  (unit visit-shelf-summary)
    =/  audience=shelf-audience  (need (audience-for-shelf shelves audiences id.shelf))
    ?.  (audience-allows audience ship)  ~
    [~ u=(visit-summary owner shelf)]
  %+  sort  filtered
  |=  [a=visit-shelf-summary b=visit-shelf-summary]
  (lth shelf.a shelf.b)
::  ISBN normalization is deliberately total: malformed input is invalid,
::  while an absent unit remains unknown. Raw input is never replaced.
::  Separators are ASCII space, hyphen, tab, LF and CR, matching the page.
++  isbn-separator
  |=  c=@
  ^-  ?
  ?|  =(' ' c)
      =('-' c)
      =(9 c)
      =(10 c)
      =(13 c)
  ==
++  normalize-tape
  |=  raw=@t
  ^-  tape
  (cuss (skip (trip raw) |=(c=@ (isbn-separator c))))
++  normalize-isbn
  |=  raw=@t
  ^-  @t
  (crip (normalize-tape raw))
++  digit-char
  |=  c=@
  ^-  ?
  ?&  (gte c '0')
      (lte c '9')
  ==
++  all-digits
  |=  t=tape
  ^-  ?
  ?~  t  %.y
  ?&  (digit-char i.t)
      $(t t.t)
  ==
++  digit-value
  |=  c=@
  ^-  @ud
  ?:  (digit-char c)  (sub c '0')
  ?:  =(c 'X')  10
  0
++  isbn10-last-char
  |=  c=@
  ^-  ?
  ?|  (digit-char c)
      =(c 'X')
  ==
++  isbn10-char-at
  |=  [c=@ index=@ud]
  ^-  ?
  ?:  =(9 index)  (isbn10-last-char c)
  (digit-char c)
++  isbn10-chars
  |=  [t=tape index=@ud]
  ^-  ?
  ?~  t  %.y
  =/  c=@  i.t
  ?&  (isbn10-char-at c index)
      $(t t.t, index (add index 1))
  ==
++  char-at
  |=  [t=tape index=@ud]
  ^-  @
  =/  rest=tape  (slag index t)
  ?~  rest  0
  i.rest
++  char-value
  |=  [t=tape index=@ud]
  ^-  @ud
  (digit-value (char-at t index))
++  isbn10-total
  |=  t=tape
  ^-  @ud
  %+  add  (mul 10 (char-value t 0))
  %+  add  (mul 9 (char-value t 1))
  %+  add  (mul 8 (char-value t 2))
  %+  add  (mul 7 (char-value t 3))
  %+  add  (mul 6 (char-value t 4))
  %+  add  (mul 5 (char-value t 5))
  %+  add  (mul 4 (char-value t 6))
  %+  add  (mul 3 (char-value t 7))
  %+  add  (mul 2 (char-value t 8))
  (char-value t 9)
++  isbn13-total
  |=  t=tape
  ^-  @ud
  %+  add  (char-value t 0)
  %+  add  (mul 3 (char-value t 1))
  %+  add  (char-value t 2)
  %+  add  (mul 3 (char-value t 3))
  %+  add  (char-value t 4)
  %+  add  (mul 3 (char-value t 5))
  %+  add  (char-value t 6)
  %+  add  (mul 3 (char-value t 7))
  %+  add  (char-value t 8)
  %+  add  (mul 3 (char-value t 9))
  %+  add  (char-value t 10)
  %+  add  (mul 3 (char-value t 11))
  (char-value t 12)
++  isbn13-prefix
  |=  t=tape
  ^-  @t
  (crip (scag 3 t))
++  valid-isbn13-prefix
  |=  t=tape
  ^-  ?
  =/  prefix=@t  (isbn13-prefix t)
  ?|  =(prefix '978')
      =(prefix '979')
  ==
++  valid-isbn10
  |=  t=tape
  ^-  ?
  ?&  =(10 (lent t))
      (isbn10-chars t 0)
      =(0 (mod (isbn10-total t) 11))
  ==
++  valid-isbn13
  |=  t=tape
  ^-  ?
  ?&  =(13 (lent t))
      (all-digits t)
      (valid-isbn13-prefix t)
      =(0 (mod (isbn13-total t) 10))
  ==
++  valid-isbn
  |=  raw=@t
  ^-  ?
  ?|  (valid-isbn10 (normalize-tape raw))
      (valid-isbn13 (normalize-tape raw))
  ==
++  isbn-status
  |=  raw=(unit @t)
  ^-  @tas
  ?~  raw  %unknown
  ?:  (valid-isbn u.raw)  %valid
  %invalid
++  normalize-valid-isbn
  |=  raw=@t
  ^-  @t
  ?>  (valid-isbn raw)
  (normalize-isbn raw)
++  checked-isbn
  |=  raw=(unit @t)
  ^-  (unit @t)
  ?~  raw  ~
  `(normalize-valid-isbn u.raw)
--
