/+  *test, j=journey
|%
++  parcel
  ^-  passage:j
  ['Republic' 'VII, 514a' 'The cave' 'Who turns around?']
++  start
  ^-  ledger:j
  (need (step:j *ledger:j ~zod ~zod [%send 1 ~nec parcel]))
++  reading
  ^-  ledger:j
  (need (step:j start ~zod ~nec [%accept 1]))
++  test-homecoming
  =/  saved  (cue (jam reading))
  =/  back  (need (step:j (ledger:j saved) ~zod ~nec [%return 1 'The prisoner.']))
  =/  page  (~(got by pages.back) 1)
  ;:  weld
    (expect-eq !>(parcel) !>(text.page))
    (expect-eq !>(`result:j`[%returned ~nec 'The prisoner.']) !>(status.page))
    (expect !>(=(~ (step:j back ~zod ~nec [%return 1 'overwrite']))))
    (expect !>(=(~ (step:j back ~zod ~zod [%recall 1]))))
  ==
++  test-boundaries
  ;:  weld
    (expect !>(=(~ (step:j *ledger:j ~zod ~nec [%send 1 ~bud parcel]))))
    (expect !>(=(~ (step:j start ~zod ~zod [%send 1 ~bud parcel]))))
    (expect !>(=(~ (step:j start ~zod ~bud [%accept 1]))))
    (expect !>(=(~ (step:j start ~zod ~nec [%return 1 'early']))))
    (expect !>(=(~ (step:j reading ~zod ~bud [%return 1 'forged']))))
    (expect !>(=(~ (step:j reading ~zod ~nec [%return 1 '']))))
    (expect !>(=(~ (step:j reading ~zod ~nec [%recall 1]))))
    (expect !>(=(~ (step:j reading ~zod ~nec [%return 2 'wrong']))))
  ==
++  test-closed
  =/  recalled  (need (step:j reading ~zod ~zod [%recall 1]))
  =/  declined  (need (step:j start ~zod ~nec [%decline 1]))
  ;:  weld
    (expect !>(=(~ (step:j recalled ~zod ~nec [%return 1 'late']))))
    (expect !>(=(~ (step:j declined ~zod ~nec [%accept 1]))))
    (expect !>(=(~ (step:j declined ~zod ~zod [%send 1 ~nec parcel]))))
  ==
++  test-reader-scope
  =/  recalled  (need (step:j reading ~zod ~zod [%recall 1]))
  ;:  weld
    (expect-eq !>(`parcel) !>((for-reader:j reading ~nec 1)))
    (expect !>(=(~ (for-reader:j start ~nec 1))))
    (expect !>(=(~ (for-reader:j reading ~bud 1))))
    (expect !>(=(~ (for-reader:j recalled ~nec 1))))
    (expect !>(=(~ (for-reader:j reading ~nec 2))))
    (expect !>(=(~ (step:j reading ~zod ~nec [%return 1 (bex 131.072)]))))
  ==
--
