/-  *libirl
/+  *test
|%
++  visit-test-shelf
  |=  [id=@ud title=@t]
  ^-  shelf-record
  [id=id title=title introduction=~ selections=~ selection-seq=1 revision=1]
++  visit-test-shelves
  ^-  (map @ud shelf-record)
  =/  empty=(map @ud shelf-record)  ~
  =/  one=(map @ud shelf-record)  (~(put by empty) 1 (visit-test-shelf 1 'Open shelves'))
  =/  two=(map @ud shelf-record)  (~(put by one) 2 (visit-test-shelf 2 'Allowed shelves'))
  =/  three=(map @ud shelf-record)  (~(put by two) 3 (visit-test-shelf 3 'Private shelves'))
  =/  four=(map @ud shelf-record)  (~(put by three) 4 (visit-test-shelf 4 'Allowed again'))
  (~(put by four) 5 (visit-test-shelf 5 'Default private'))
++  visit-test-audiences
  ^-  (map @ud shelf-audience)
  =/  empty=(map @ud shelf-audience)  ~
  =/  one=(map @ud shelf-audience)  (~(put by empty) 1 [kind=%visiting ships=~])
  =/  two=(map @ud shelf-audience)  (~(put by one) 2 [kind=%restricted ships=[~nec ~]])
  =/  three=(map @ud shelf-audience)  (~(put by two) 3 [kind=%private ships=~])
  (~(put by three) 4 [kind=%restricted ships=[~nec ~]])
++  visit-test-ids
  |=  summaries=(list visit-shelf-summary)
  ^-  (list @ud)
  (turn summaries |=(summary=visit-shelf-summary shelf.summary))
++  test-visit-audience-filtering
  =/  shelves=(map @ud shelf-record)  visit-test-shelves
  =/  audiences=(map @ud shelf-audience)  visit-test-audiences
  =/  nec=(list visit-shelf-summary)  (visit-summaries ~zod ~nec shelves audiences)
  =/  stranger=(list visit-shelf-summary)  (visit-summaries ~zod ~bud shelves audiences)
  ;:  weld
    (expect-eq !>([1 2 4 ~]) !>((visit-test-ids nec)))
    (expect-eq !>([1 ~]) !>((visit-test-ids stranger)))
    (expect-eq !>(%.n) !>((audience-allows [kind=%private ships=~] ~zod)))
    (expect-eq !>(%.y) !>((audience-allows [kind=%visiting ships=~] ~zod)))
    (expect-eq !>(%.y) !>((audience-allows [kind=%restricted ships=[~nec ~]] ~nec)))
    (expect-eq !>(%.n) !>((audience-allows [kind=%restricted ships=[~nec ~]] ~bud)))
  ==
++  test-visit-audience-validation
  =/  private-valid=?  (valid-shelf-audience [kind=%private ships=~])
  =/  visiting-valid=?  (valid-shelf-audience [kind=%visiting ships=~])
  =/  restricted-valid=?  (valid-shelf-audience [kind=%restricted ships=[~nec ~zod ~]])
  =/  private-with-ship=?  (valid-shelf-audience [kind=%private ships=[~nec ~]])
  =/  visiting-with-ship=?  (valid-shelf-audience [kind=%visiting ships=[~nec ~]])
  =/  unknown-valid=?  (valid-shelf-audience [kind=%unknown ships=~])
  ;:  weld
    (expect !>(private-valid))
    (expect !>(visiting-valid))
    (expect !>(restricted-valid))
    (expect !>(!private-with-ship))
    (expect !>(!visiting-with-ship))
    (expect !>(!unknown-valid))
  ==
--