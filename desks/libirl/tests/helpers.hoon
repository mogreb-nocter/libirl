/-  *libirl
/+  *test
|%
++  test-order-empty
  (expect-eq !>(%.y) !>((valid-shelf-order ~ 0)))
++  test-material-empty
  =/  material=shelf-material  (materialize-shelf-selections ~ 0)
  (expect-eq !>(0) !>(next.material))
++  test-order-one
  =/  input=shelf-selection-input
    [id=~ position=0 work=1 edition=~ credit=~ translator=~ publisher=~ year=~ edition-statement=~ series=~ volume=~ inscription=~]
  =/  inputs=(list shelf-selection-input)  [input ~]
  (expect-eq !>(%.y) !>((valid-shelf-order inputs 0)))
++  test-material-one
  =/  input=shelf-selection-input
    [id=~ position=0 work=1 edition=~ credit=~ translator=~ publisher=~ year=~ edition-statement=~ series=~ volume=~ inscription=~]
  =/  inputs=(list shelf-selection-input)  [input ~]
  =/  material=shelf-material  (materialize-shelf-selections inputs 0)
  (expect-eq !>(1) !>(next.material))
++  test-reference-one
  =/  works-empty=(map @ud work-record)  ~
  =/  works=(map @ud work-record)  (~(put by works-empty) 1 'Title')
  =/  editions=(map @ud edition-record-2)  ~
  =/  input=shelf-selection-input
    [id=~ position=0 work=1 edition=~ credit=~ translator=~ publisher=~ year=~ edition-statement=~ series=~ volume=~ inscription=~]
  (expect-eq !>(%.y) !>((valid-shelf-reference works editions input)))
++  test-references-one
  =/  works-empty=(map @ud work-record)  ~
  =/  works=(map @ud work-record)  (~(put by works-empty) 1 'Title')
  =/  editions=(map @ud edition-record-2)  ~
  =/  input=shelf-selection-input
    [id=~ position=0 work=1 edition=~ credit=~ translator=~ publisher=~ year=~ edition-statement=~ series=~ volume=~ inscription=~]
  =/  inputs=(list shelf-selection-input)  [input ~]
  (expect-eq !>(%.y) !>((valid-shelf-references works editions inputs)))
++  test-ids-one
  =/  input=shelf-selection-input
    [id=~ position=0 work=1 edition=~ credit=~ translator=~ publisher=~ year=~ edition-statement=~ series=~ volume=~ inscription=~]
  =/  inputs=(list shelf-selection-input)  [input ~]
  (expect-eq !>(%.y) !>((valid-shelf-ids ~ inputs ~)))
--
