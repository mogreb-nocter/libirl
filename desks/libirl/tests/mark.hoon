/-  sur=libirl
/+  *test
/=  action-mark  /mar/libirl-action
|%
++  test-shelf-action-decode
  =/  jon=json  (need (de:json:html '{"shelf-save":["req-mark",null,0,"Mark shelf",null,[]]}'))
  =/  expected=action:sur
    [%shelf-save payload=[request='req-mark' id=~ revision=0 title='Mark shelf' introduction=~ selections=~]]
  (expect-eq !>(expected) !>((json:grab:action-mark jon)))
++  test-shelf-selection-action-decode
  =/  selection=shelf-selection-input:sur
    [id=~ position=0 work=1 edition=`11 credit=`'Chosen Credit' translator=~ publisher=`'Ink & Orbit' year=`'1961' edition-statement=`'Second edition' series=`'Atlas' volume=~ inscription=`'For the next reader']
  =/  jon=json
    (need (de:json:html '{"shelf-save":["req-selection",null,0,"Cartographies","A composed route",[{"id":null,"position":0,"work":1,"edition":11,"credit":"Chosen Credit","translator":null,"publisher":"Ink & Orbit","year":"1961","edition-statement":"Second edition","series":"Atlas","volume":null,"inscription":"For the next reader"}]]}'))
  =/  expected=action:sur
    [%shelf-save payload=[request='req-selection' id=~ revision=0 title='Cartographies' introduction=`'A composed route' selections=[selection ~]]]
  (expect-eq !>(expected) !>((json:grab:action-mark jon)))
++  test-visit-follow-action-decode
  =/  jon=json  (need (de:json:html '{"visit-follow":"~zod"}'))
  =/  expected=action:sur  [%visit-follow ~zod]
  (expect-eq !>(expected) !>((json:grab:action-mark jon)))
++  test-visit-open-action-decode
  =/  jon=json  (need (de:json:html '{"visit-open":["~zod",1]}'))
  =/  expected=action:sur  [%visit-open ~zod 1]
  (expect-eq !>(expected) !>((json:grab:action-mark jon)))
++  test-visit-close-action-decode
  =/  jon=json  (need (de:json:html '{"visit-close":"~zod"}'))
  =/  expected=action:sur  [%visit-close ~zod]
  (expect-eq !>(expected) !>((json:grab:action-mark jon)))
++  test-shelf-audience-action-decode
  =/  jon=json
    (need (de:json:html '{"shelf-audience":[1,{"kind":"restricted","ships":["~nec","~bud"]}]}'))
  =/  expected=action:sur
    [%shelf-audience 1 [kind=%restricted ships=[~nec ~bud ~]]]
  (expect-eq !>(expected) !>((json:grab:action-mark jon)))
++  test-shelf-update-action-decode
  =/  jon=json
    (need (de:json:html '{"shelf-update":[["req-update",1,2,"Revised","Note",[]],{"kind":"visiting","ships":[]}]}'))
  =/  expected=action:sur
    [%shelf-update payload=[request='req-update' id=`1 revision=2 title='Revised' introduction=`'Note' selections=~] audience=[kind=%visiting ships=~]]
  (expect-eq !>(expected) !>((json:grab:action-mark jon)))
++  test-shelf-withdraw-action-decode
  =/  jon=json  (need (de:json:html '{"shelf-withdraw":1}'))
  =/  expected=action:sur  [%shelf-withdraw 1]
  (expect-eq !>(expected) !>((json:grab:action-mark jon)))
--
