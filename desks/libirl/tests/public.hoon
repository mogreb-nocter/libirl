/-  *libirl
/+  *test
|%
++  test-public-schema-excludes-private-sentinels
  =/  works-empty=(map @ud work-record)  ~
  =/  works-one=(map @ud work-record)  (~(put by works-empty) 1 'The Map Is Not the Territory')
  =/  works=(map @ud work-record)  (~(put by works-one) 2 'PRIVATE-UNRELATED-WORK')
  =/  editions-empty=(map @ud edition-record-2)  ~
  =/  edition=edition-record-2
    [work=1 credit=`'Provider Credit Sentinel' translator=~ publisher=`'PRIVATE-PUBLISHER' year=`'1900' edition=`'PRIVATE-EDITION' isbn-raw=`'PRIVATE-RAW-ISBN' isbn-normalized=`'PRIVATE-NORMALIZED-ISBN' series=`'PRIVATE-SERIES' volume=~ source=`'PRIVATE-SOURCE']
  =/  editions=(map @ud edition-record-2)  (~(put by editions-empty) 11 edition)
  =/  copy=copy-record-2
    [editions=[11 ~] location=`'PRIVATE-LOCATION' accession=99 intake=~]
  =/  selection=shelf-selection-input
    [id=~ position=0 work=1 edition=`11 credit=`'Chosen Credit' translator=~ publisher=~ year=`'1961' edition-statement=`'Second edition' series=`'Atlas' volume=~ inscription=`'For the next reader']
  =/  payload=shelf-payload
    [request='req-public' id=~ revision=0 title='Cartographies' introduction=`'A composed route' selections=[selection ~]]
  =/  result=shelf-result  (apply-shelf-save works editions ~ 0 ~ payload)
  =/  shelf=shelf-record  (need (~(get by shelves.result) 1))
  =/  public=public-shelf-1  (public-shelf ~zod works shelf)
  =/  serialized=@t  (en:json:html (public-shelf-json public))
  =/  expected=@t
    '{"version":1,"owner":"~zod","shelf":1,"revision":1,"title":"Cartographies","introduction":"A composed route","positions":[{"selection":1,"position":0,"title":"The Map Is Not the Territory","credit":"Chosen Credit","translator":null,"publisher":null,"year":"1961","edition":"Second edition","series":"Atlas","volume":null,"inscription":"For the next reader"}]}'
  =/  actual-json=json  (need (de:json:html serialized))
  =/  expected-json=json  (need (de:json:html expected))
  ;:  weld
    (expect-eq !>(expected-json) !>(actual-json))
    (expect-eq !>(~) !>((find "PRIVATE-UNRELATED-WORK" (trip serialized))))
    (expect-eq !>(~) !>((find "PRIVATE-RAW-ISBN" (trip serialized))))
    (expect-eq !>(~) !>((find "PRIVATE-NORMALIZED-ISBN" (trip serialized))))
    (expect-eq !>(~) !>((find "PRIVATE-SOURCE" (trip serialized))))
    (expect-eq !>(~) !>((find "PRIVATE-LOCATION" (trip serialized))))
    (expect-eq !>(~) !>((find "PRIVATE-PUBLISHER" (trip serialized))))
    (expect-eq !>(~) !>((find "PRIVATE-EDITION" (trip serialized))))
    (expect-eq !>(~) !>((find "PRIVATE-SERIES" (trip serialized))))
  ==
--
