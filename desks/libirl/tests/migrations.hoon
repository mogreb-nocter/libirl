/-  sur=libirl
/+  *test-agent
/=  agent  /app/libirl
|%
++  test-state-0-migration
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  old-state=[%0 entries=(list entry:sur)]
    [%0 entries=['Legacy one' 'Legacy two' ~]]
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  *  bind:m  (do-load agent `!>(old-state))
  =/  expected=json
    (need (de:json:html '{"register":[],"legacy":["Legacy one","Legacy two"],"receipts":[]}'))
  ;<  ~  bind:m  (ex-scry-result /x/register !>(expected))
  (ex-scry-result /x/shelf-preview !>([%a ~]))
++  test-state-1-migration
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  works-empty=(map @ud work-record:sur)  ~
  =/  works=(map @ud work-record:sur)  (~(put by works-empty) 1 'Work One')
  =/  edition=edition-record:sur
    [work=1 credit=`'Credit' edition=`'Edition' isbn=~ series=`'Series' volume=`'Volume']
  =/  editions-empty=(map @ud edition-record:sur)  ~
  =/  editions=(map @ud edition-record:sur)  (~(put by editions-empty) 11 edition)
  =/  copies-empty=(map @ud copy-record:sur)  ~
  =/  copies=(map @ud copy-record:sur)  (~(put by copies-empty) 7 11)
  =/  old-state=[%1 works=(map @ud work-record:sur) editions=(map @ud edition-record:sur) copies=(map @ud copy-record:sur) legacy=(list entry:sur) work-seq=@ud edition-seq=@ud copy-seq=@ud]
    [%1 works=works editions=editions copies=copies legacy=['Legacy' ~] work-seq=1 edition-seq=11 copy-seq=7]
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  *  bind:m  (do-load agent `!>(old-state))
  =/  expected=json
    (need (de:json:html '{"register":[{"copy-id":7,"work-id":1,"edition-id":11,"accession":7,"title":"Work One","credit":"Credit","translator":null,"publisher":null,"year":null,"edition":"Edition","isbn-raw":null,"isbn-normalized":null,"isbn-status":"unknown","series":"Series","volume":"Volume","location":null,"source":null}],"legacy":["Legacy"],"receipts":[]}'))
  ;<  ~  bind:m  (ex-scry-result /x/register !>(expected))
  (ex-scry-result /x/shelf-preview !>([%a ~]))
++  test-state-2-migration-preserves-register
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  works-empty=(map @ud work-record:sur)  ~
  =/  works=(map @ud work-record:sur)  (~(put by works-empty) 1 'Work Two')
  =/  edition=edition-record-2:sur
    [work=1 credit=`'Old Credit' translator=~ publisher=~ year=~ edition=~ isbn-raw=~ isbn-normalized=~ series=~ volume=~ source=~]
  =/  editions-empty=(map @ud edition-record-2:sur)  ~
  =/  editions=(map @ud edition-record-2:sur)  (~(put by editions-empty) 11 edition)
  =/  copy=copy-record-2:sur
    [editions=[11 ~] location=`'Private location' accession=42 intake=~]
  =/  copies-empty=(map @ud copy-record-2:sur)  ~
  =/  copies=(map @ud copy-record-2:sur)  (~(put by copies-empty) 7 copy)
  =/  payload=accession-payload-2:sur
    [request='old-request' draft=[title='Old' credit=~ translator=~ publisher=~ year=~ edition=~ isbn=~ series=~ volume=~ location=~ source=~] choice='skip' work=~ edition=~ copy=~]
  =/  receipt=receipt-record:sur  [request='old-request' payload=payload copy=~]
  =/  receipts-empty=(map @t receipt-record:sur)  ~
  =/  receipts=(map @t receipt-record:sur)  (~(put by receipts-empty) 'old-request' receipt)
  =/  old-state=[%2 works=(map @ud work-record:sur) editions=(map @ud edition-record-2:sur) copies=(map @ud copy-record-2:sur) legacy=(list entry:sur) work-seq=@ud edition-seq=@ud copy-seq=@ud accession-seq=@ud receipts=(map @t receipt-record:sur)]
    [%2 works=works editions=editions copies=copies legacy=['Old legacy' ~] work-seq=1 edition-seq=11 copy-seq=7 accession-seq=42 receipts=receipts]
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  *  bind:m  (do-load agent `!>(old-state))
  =/  expected=json
    (need (de:json:html '{"register":[{"copy-id":7,"work-id":1,"edition-id":11,"accession":42,"title":"Work Two","credit":"Old Credit","translator":null,"publisher":null,"year":null,"edition":null,"isbn-raw":null,"isbn-normalized":null,"isbn-status":"unknown","series":null,"volume":null,"location":"Private location","source":null}],"legacy":["Old legacy"],"receipts":[{"request":"old-request","copy":null}]}'))
  ;<  ~  bind:m  (ex-scry-result /x/register !>(expected))
  (ex-scry-result /x/shelf-preview !>([%a ~]))
--