/-  *libirl
/+  *test
|%
++  test-order-exact
  =/  selection=shelf-selection-input
    [id=~ position=0 work=1 edition=`11 credit=`'A. Author' translator=~ publisher=`'Ink & Orbit' year=`'1961' edition-statement=`'Second edition' series=`'Atlas' volume=~ inscription=`'For the next reader']
  =/  payload=shelf-payload
    [request='req-selection' id=~ revision=0 title='Cartographies' introduction=`'A composed route' selections=[selection ~]]
  (expect-eq !>(%.y) !>((valid-shelf-order selections.payload 0)))
++  test-references-exact
  =/  works-empty=(map @ud work-record)  ~
  =/  works=(map @ud work-record)  (~(put by works-empty) 1 'Atlas of Possible Cities')
  =/  editions-empty=(map @ud edition-record-2)  ~
  =/  edition=edition-record-2
    [work=1 credit=`'A. Author' translator=~ publisher=`'Ink & Orbit' year=`'1961' edition=`'Second edition' isbn-raw=~ isbn-normalized=~ series=`'Atlas' volume=~ source=~]
  =/  editions=(map @ud edition-record-2)  (~(put by editions-empty) 11 edition)
  =/  selection=shelf-selection-input
    [id=~ position=0 work=1 edition=`11 credit=`'A. Author' translator=~ publisher=`'Ink & Orbit' year=`'1961' edition-statement=`'Second edition' series=`'Atlas' volume=~ inscription=`'For the next reader']
  =/  payload=shelf-payload
    [request='req-selection' id=~ revision=0 title='Cartographies' introduction=`'A composed route' selections=[selection ~]]
  (expect-eq !>(%.y) !>((valid-shelf-references works editions selections.payload)))
++  test-ids-exact
  =/  selection=shelf-selection-input
    [id=~ position=0 work=1 edition=`11 credit=`'A. Author' translator=~ publisher=`'Ink & Orbit' year=`'1961' edition-statement=`'Second edition' series=`'Atlas' volume=~ inscription=`'For the next reader']
  =/  payload=shelf-payload
    [request='req-selection' id=~ revision=0 title='Cartographies' introduction=`'A composed route' selections=[selection ~]]
  (expect-eq !>(%.y) !>((valid-shelf-ids ~ selections.payload ~)))
++  test-material-exact
  =/  selection=shelf-selection-input
    [id=~ position=0 work=1 edition=`11 credit=`'A. Author' translator=~ publisher=`'Ink & Orbit' year=`'1961' edition-statement=`'Second edition' series=`'Atlas' volume=~ inscription=`'For the next reader']
  =/  payload=shelf-payload
    [request='req-selection' id=~ revision=0 title='Cartographies' introduction=`'A composed route' selections=[selection ~]]
  =/  material=shelf-material  (materialize-shelf-selections selections.payload 0)
  (expect-eq !>(1) !>(next.material))
--
