/-  *libirl
/+  *test
|%
++  simple-input
  |=  [position=@ud work=@ud edition=(unit @ud)]
  ^-  shelf-selection-input
  [id=~ position=position work=work edition=edition credit=~ translator=~ publisher=~ year=~ edition-statement=~ series=~ volume=~ inscription=~]
++  as-input
  |=  selection=shelf-selection
  ^-  shelf-selection-input
  [id=`id.selection position=position.selection work=work.selection edition=edition.selection credit=credit.selection translator=translator.selection publisher=publisher.selection year=year.selection edition-statement=edition-statement.selection series=series.selection volume=volume.selection inscription=inscription.selection]
++  reposition
  |=  [input=shelf-selection-input position=@ud]
  ^-  shelf-selection-input
  [id=id.input position=position work=work.input edition=edition.input credit=credit.input translator=translator.input publisher=publisher.input year=year.input edition-statement=edition-statement.input series=series.input volume=volume.input inscription=inscription.input]
++  selection-ids
  |=  selections=(list shelf-selection)
  ^-  (list @ud)
  (turn selections |=(selection=shelf-selection id.selection))
++  selection-positions
  |=  selections=(list shelf-selection)
  ^-  (list @ud)
  (turn selections |=(selection=shelf-selection position.selection))
++  fixture-works
  |=  @ud
  ^-  (map @ud work-record)
  =/  empty=(map @ud work-record)  ~
  =/  one=(map @ud work-record)  (~(put by empty) 1 'The Map Is Not the Territory')
  =/  two=(map @ud work-record)  (~(put by one) 2 'A Second Route')
  =/  three=(map @ud work-record)  (~(put by two) 3 'Collected Work One')
  (~(put by three) 4 'Collected Work Two')
++  fixture-editions
  |=  @ud
  ^-  (map @ud edition-record-2)
  =/  empty=(map @ud edition-record-2)  ~
  =/  one=edition-record-2  [work=1 credit=~ translator=~ publisher=~ year=~ edition=~ isbn-raw=~ isbn-normalized=~ series=~ volume=~ source=~]
  =/  two=edition-record-2  [work=2 credit=~ translator=~ publisher=~ year=~ edition=~ isbn-raw=~ isbn-normalized=~ series=~ volume=~ source=~]
  =/  three=edition-record-2  [work=3 credit=~ translator=~ publisher=~ year=~ edition=~ isbn-raw=~ isbn-normalized=~ series=~ volume=~ source=~]
  =/  four=edition-record-2  [work=4 credit=~ translator=~ publisher=~ year=~ edition=~ isbn-raw=~ isbn-normalized=~ series=~ volume=~ source=~]
  =/  one-map=(map @ud edition-record-2)  (~(put by empty) 11 one)
  =/  two-map=(map @ud edition-record-2)  (~(put by one-map) 22 two)
  =/  three-map=(map @ud edition-record-2)  (~(put by two-map) 33 three)
  (~(put by three-map) 44 four)
++  test-shelf-flow
  =/  works=(map @ud work-record)  (fixture-works 0)
  =/  editions=(map @ud edition-record-2)  (fixture-editions 0)
  =/  input-a=shelf-selection-input  (simple-input 0 1 `11)
  =/  input-b=shelf-selection-input  (simple-input 1 2 ~)
  =/  input-c=shelf-selection-input  (simple-input 2 3 `33)
  =/  payload-a=shelf-payload
    [request='req-flow-a' id=~ revision=0 title='The Map Is Not the Territory' introduction=`'A composed route' selections=[input-a input-b input-c ~]]
  =/  first=shelf-result  (apply-shelf-save works editions ~ 0 ~ payload-a)
  =/  shelf-a=shelf-record  (need (~(get by shelves.first) 1))
  =/  payload-b=shelf-payload
    [request='req-flow-b' id=~ revision=0 title='Second Reading' introduction=~ selections=[(simple-input 0 1 `11) ~]]
  =/  second=shelf-result
    (apply-shelf-save works editions shelves.first shelf-seq.first shelf-receipts.first payload-b)
  =/  shelf-b=shelf-record  (need (~(get by shelves.second) 2))
  =/  shelf-a-second=shelf-record  (need (~(get by shelves.second) 1))
  =/  reordered=(list shelf-selection-input)
    :~  (reposition (as-input (snag 2 selections.shelf-a-second)) 0)
        (reposition (as-input (snag 0 selections.shelf-a-second)) 1)
        (reposition (as-input (snag 1 selections.shelf-a-second)) 2)
    ==
  =/  payload-reorder=shelf-payload
    [request='req-flow-reorder' id=`1 revision=1 title='The Map Is Not the Territory' introduction=`'A composed route' selections=reordered]
  =/  reordered-result=shelf-result
    (apply-shelf-save works editions shelves.second shelf-seq.second shelf-receipts.second payload-reorder)
  =/  shelf-a-reordered=shelf-record  (need (~(get by shelves.reordered-result) 1))
  =/  retained=(list shelf-selection-input)
    [(reposition (as-input (snag 1 selections.shelf-a-reordered)) 0) ~]
  =/  payload-remove=shelf-payload
    [request='req-flow-remove' id=`1 revision=2 title='The Map Is Not the Territory' introduction=~ selections=retained]
  =/  removed=shelf-result
    (apply-shelf-save works editions shelves.reordered-result shelf-seq.reordered-result shelf-receipts.reordered-result payload-remove)
  =/  shelf-a-removed=shelf-record  (need (~(get by shelves.removed) 1))
  =/  duplicate=shelf-result
    (apply-shelf-save works editions shelves.removed shelf-seq.removed shelf-receipts.removed payload-remove)
  =/  payload-stale=shelf-payload
    [request='req-flow-stale' id=`1 revision=2 title='Stale' introduction=~ selections=retained]
  =/  stale=(each shelf-result tang)
    (mule |.((apply-shelf-save works editions shelves.removed shelf-seq.removed shelf-receipts.removed payload-stale)))
  =/  payload-bad=shelf-payload
    [request='req-flow-bad' id=~ revision=0 title='Bad reference' introduction=~ selections=[(simple-input 0 99 ~) ~]]
  =/  bad=(each shelf-result tang)
    (mule |.((apply-shelf-save works editions shelves.removed shelf-seq.removed shelf-receipts.removed payload-bad)))
  ;:  weld
    (expect-eq !>(1) !>(shelf-seq.first))
    (expect-eq !>(3) !>(selection-seq.shelf-a))
    (expect-eq !>([1 2 3 ~]) !>((selection-ids selections.shelf-a)))
    (expect-eq !>([0 1 2 ~]) !>((selection-positions selections.shelf-a)))
    (expect-eq !>(2) !>(~(wyt by shelves.second)))
    (expect-eq !>(1) !>(id:(snag 0 selections.shelf-b)))
    (expect-eq !>(1) !>(work:(snag 0 selections.shelf-b)))
    (expect-eq !>(`11) !>(edition:(snag 0 selections.shelf-b)))
    (expect-eq !>([3 1 2 ~]) !>((selection-ids selections.shelf-a-reordered)))
    (expect-eq !>([0 1 2 ~]) !>((selection-positions selections.shelf-a-reordered)))
    (expect-eq !>(2) !>(revision.shelf-a-reordered))
    (expect-eq !>([1 ~]) !>((selection-ids selections.shelf-a-removed)))
    (expect-eq !>(4) !>(~(wyt by works)))
    (expect-eq !>(2) !>(~(wyt by shelves.removed)))
    (expect-eq !>(shelves.removed) !>(shelves.duplicate))
    (expect-eq !>(shelf-receipts.removed) !>(shelf-receipts.duplicate))
    (expect !>(?=(%| -.stale)))
    (expect !>(?=(%| -.bad)))
  ==
--