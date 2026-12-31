/-  sur=libirl
/+  *test-agent
/=  agent  /app/libirl
/=  action-mark  /mar/libirl-action
|%
++  test-nested-shelf-json-through-gall
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  works-empty=(map @ud work-record:sur)  ~
  =/  works-one=(map @ud work-record:sur)  (~(put by works-empty) 1 'The Map Is Not the Territory')
  =/  works-two=(map @ud work-record:sur)  (~(put by works-one) 2 'A Second Route')
  =/  works-three=(map @ud work-record:sur)  (~(put by works-two) 3 'Collected Work One')
  =/  works=(map @ud work-record:sur)  (~(put by works-three) 4 'Collected Work Two')
  =/  edition-one=edition-record-2:sur
    [work=1 credit=`'PRIVATE-CREDIT' translator=~ publisher=`'PRIVATE-PUBLISHER' year=`'1900' edition=`'PRIVATE-EDITION' isbn-raw=`'PRIVATE-RAW-ISBN' isbn-normalized=`'PRIVATE-NORMALIZED-ISBN' series=`'PRIVATE-SERIES' volume=~ source=`'PRIVATE-SOURCE']
  =/  edition-two=edition-record-2:sur
    [work=2 credit=`'Another Credit' translator=~ publisher=`'Test Press' year=`'1972' edition=~ isbn-raw=~ isbn-normalized=~ series=~ volume=`'Volume I' source=~]
  =/  edition-three=edition-record-2:sur
    [work=3 credit=`'Collector One' translator=~ publisher=`'Volume Press' year=`'1980' edition=~ isbn-raw=~ isbn-normalized=~ series=~ volume=`'I' source=~]
  =/  edition-four=edition-record-2:sur
    [work=4 credit=`'Collector Two' translator=~ publisher=`'Volume Press' year=`'1981' edition=~ isbn-raw=~ isbn-normalized=~ series=~ volume=`'II' source=~]
  =/  editions-empty=(map @ud edition-record-2:sur)  ~
  =/  editions-one=(map @ud edition-record-2:sur)  (~(put by editions-empty) 11 edition-one)
  =/  editions-two=(map @ud edition-record-2:sur)  (~(put by editions-one) 22 edition-two)
  =/  editions-three=(map @ud edition-record-2:sur)  (~(put by editions-two) 33 edition-three)
  =/  editions=(map @ud edition-record-2:sur)  (~(put by editions-three) 44 edition-four)
  =/  copy-one=copy-record-2:sur  [editions=[11 ~] location=`'PRIVATE-LOCATION' accession=7 intake=~]
  =/  copy-two=copy-record-2:sur  [editions=[22 ~] location=`'PRIVATE-LOCATION-2' accession=8 intake=~]
  =/  copy-three=copy-record-2:sur  [editions=[33 44 ~] location=`'PRIVATE-LOCATION-3' accession=9 intake=~]
  =/  copies-empty=(map @ud copy-record-2:sur)  ~
  =/  copies-one=(map @ud copy-record-2:sur)  (~(put by copies-empty) 101 copy-one)
  =/  copies-two=(map @ud copy-record-2:sur)  (~(put by copies-one) 102 copy-two)
  =/  copies=(map @ud copy-record-2:sur)  (~(put by copies-two) 103 copy-three)
  =/  old-state=[%2 works=(map @ud work-record:sur) editions=(map @ud edition-record-2:sur) copies=(map @ud copy-record-2:sur) legacy=(list entry:sur) work-seq=@ud edition-seq=@ud copy-seq=@ud accession-seq=@ud receipts=(map @t receipt-record:sur)]
    [%2 works=works editions=editions copies=copies legacy=~ work-seq=4 edition-seq=44 copy-seq=103 accession-seq=9 receipts=~]
  =/  jon=json
    (need (de:json:html '{"shelf-save":["req-7bfacefc-250c-4f6e-ad00-0fe9dd9cd17f",null,0,"The Map Is Not the Territory","A composed route",[{"id":null,"position":0,"work":1,"edition":11,"credit":"Chosen Credit","translator":null,"publisher":"Chosen Publisher","year":"1961","edition-statement":"Chosen Edition","series":"Chosen Series","volume":null,"inscription":"For the next reader"},{"id":null,"position":1,"work":2,"edition":null,"credit":null,"translator":null,"publisher":null,"year":null,"edition-statement":null,"series":null,"volume":null,"inscription":null},{"id":null,"position":2,"work":3,"edition":33,"credit":"Collected Credit","translator":null,"publisher":"Collected Publisher","year":"1980","edition-statement":null,"series":null,"volume":"I","inscription":"From the anthology"}]]}'))
  =/  act=action:sur  (json:grab:action-mark jon)
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  *  bind:m  (do-load agent `!>(old-state))
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(act))
  ;<  *  bind:m  (do-load agent ~)
  =/  expected-preview=json
    (need (de:json:html '[{"version":1,"owner":"~zod","shelf":1,"revision":1,"title":"The Map Is Not the Territory","introduction":"A composed route","positions":[{"selection":1,"position":0,"title":"The Map Is Not the Territory","credit":"Chosen Credit","translator":null,"publisher":"Chosen Publisher","year":"1961","edition":"Chosen Edition","series":"Chosen Series","volume":null,"inscription":"For the next reader"},{"selection":2,"position":1,"title":"A Second Route","credit":null,"translator":null,"publisher":null,"year":null,"edition":null,"series":null,"volume":null,"inscription":null},{"selection":3,"position":2,"title":"Collected Work One","credit":"Collected Credit","translator":null,"publisher":"Collected Publisher","year":"1980","edition":null,"series":null,"volume":"I","inscription":"From the anthology"}]}]'))
  (ex-scry-result /x/shelf-preview !>(expected-preview))
++  test-accession-desk-json-through-gall
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  jon=json
    (need (de:json:html '{"accession-desk":["req-accession",{"title":"Test Work","credit":"Test Credit","translator":null,"publisher":"Test Publisher","year":"2026","edition":"First","isbn":null,"series":null,"volume":null,"location":"Test Location","source":null},"new-work",null,null,null]}'))
  =/  act=action:sur  (json:grab:action-mark jon)
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(act))
  ;<  *  bind:m  (do-load agent ~)
  =/  expected-register=json
    (need (de:json:html '{"register":[{"copy-id":1,"work-id":1,"edition-id":1,"accession":1,"title":"Test Work","credit":"Test Credit","translator":null,"publisher":"Test Publisher","year":"2026","edition":"First","isbn-raw":null,"isbn-normalized":null,"isbn-status":"unknown","series":null,"volume":null,"location":"Test Location","source":null}],"legacy":[],"receipts":[{"request":"req-accession","copy":1}]}'))
  ;<  ~  bind:m  (ex-scry-result /x/register !>(expected-register))
  (ex-scry-result /x/shelf-preview !>([%a ~]))
++  test-bookplate-through-shelf-update
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  draft=accession-draft-2:sur  ['Book' ~ ~ ~ ~ ~ ~ ~ ~ ~ ~]
  =/  add=action:sur  [%accession-desk 'first' draft 'new-work' ~ ~ ~]
  =/  jon=json  (need (de:json:html '{"shelf-update":[["req-plate",null,0,"Paths","My shelf\\n\\nLibraries: ~bud, ~mar",[{"id":null,"position":0,"work":1,"edition":null,"credit":null,"translator":null,"publisher":null,"year":null,"edition-statement":null,"series":null,"volume":null,"inscription":"p. 7\\n“Underlined”\\nReviewed line"}]],{"kind":"visiting","ships":[]}]}'))
  =/  publish=action:sur  (json:grab:action-mark jon)
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(add))
  ;<  *  bind:m  (do-poke %libirl-action !>(publish))
  ;<  *  bind:m  (do-load agent ~)
  =/  expected=json  (need (de:json:html '[{"version":1,"owner":"~zod","shelf":1,"revision":1,"title":"Paths","introduction":"My shelf\\n\\nLibraries: ~bud, ~mar","positions":[{"selection":1,"position":0,"title":"Book","credit":null,"translator":null,"publisher":null,"year":null,"edition":null,"series":null,"volume":null,"inscription":"p. 7\\n“Underlined”\\nReviewed line"}]}]'))
  (ex-scry-result /x/shelf-preview !>(expected))
--