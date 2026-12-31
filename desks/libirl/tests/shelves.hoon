/-  *libirl
/+  *test
|%
++  test-create-empty-shelf
  =/  payload=shelf-payload
    [request='req-create' id=~ revision=0 title='Empty shelf' introduction=~ selections=~]
  =/  result=shelf-result  (apply-shelf-save ~ ~ ~ 0 ~ payload)
  =/  shelf=shelf-record  (need (~(get by shelves.result) 1))
  ;:  weld
    (expect-eq !>(1) !>(shelf.result))
    (expect-eq !>(1) !>(revision.result))
    (expect-eq !>(1) !>(shelf-seq.result))
    (expect-eq !>('Empty shelf') !>(title.shelf))
    (expect-eq !>(1) !>(revision.shelf))
  ==
++  test-create-shelf-with-edition-selection
  =/  works-empty=(map @ud work-record)  ~
  =/  works=(map @ud work-record)  (~(put by works-empty) 1 'Atlas of Possible Cities')
  =/  editions-empty=(map @ud edition-record-2)  ~
  =/  edition=edition-record-2
    [work=1 credit=`'A. Author' translator=~ publisher=`'Ink & Orbit' year=`'1961' edition=`'Second edition' isbn-raw=~ isbn-normalized=~ series=`'Atlas' volume=~ source=~]
  =/  editions=(map @ud edition-record-2)
    (~(put by editions-empty) 11 edition)
  =/  selection=shelf-selection-input
    [id=~ position=0 work=1 edition=`11 credit=`'A. Author' translator=~ publisher=`'Ink & Orbit' year=`'1961' edition-statement=`'Second edition' series=`'Atlas' volume=~ inscription=`'For the next reader']
  =/  payload=shelf-payload
    [request='req-selection' id=~ revision=0 title='Cartographies' introduction=`'A composed route' selections=[selection ~]]
  =/  result=shelf-result  (apply-shelf-save works editions ~ 0 ~ payload)
  =/  shelf=shelf-record  (need (~(get by shelves.result) 1))
  =/  chosen=shelf-selection  (snag 0 selections.shelf)
  ;:  weld
    (expect-eq !>(1) !>(selection-seq.shelf))
    (expect-eq !>(1) !>(id.chosen))
    (expect-eq !>(0) !>(position.chosen))
    (expect-eq !>(1) !>(work.chosen))
    (expect-eq !>([~ 11]) !>(edition.chosen))
    (expect-eq !>([~ 'For the next reader']) !>(inscription.chosen))
  ==
--
