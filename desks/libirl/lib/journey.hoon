::  Lab 10: one reader, one immutable passage, one return.
::  Run on the owner's ship. Gall must supply home and actor from our/src.bowl,
::  never from the message. This library does not perform network I/O.
|%
+$  passage  [title=@t locator=@t excerpt=@t question=@t]
+$  result   $%  [%offered ~]  [%reading ~]  [%declined ~]
                 [%recalled ~]  [%returned author=@p reply=@t]
             ==
+$  journey  [reader=@p text=passage status=result]
+$  ledger   [serial=@ud pages=(map @ud journey)]
+$  action
  $%  [%send id=@ud reader=@p text=passage]
      [%accept id=@ud]
      [%decline id=@ud]
      [%return id=@ud reply=@t]
      [%recall id=@ud]
  ==
++  step
  |=  [book=ledger home=@p actor=@p act=action]
  ^-  (unit ledger)
  ?:  ?=(%send -.act)
    ?.  &(=(actor home) !=(reader.act home) =(id.act +(serial.book)))  ~
    =/  p  text.act
    ?.  &(!=(0 title.p) !=(0 excerpt.p) (lte (met 3 title.p) 512) (lte (met 3 locator.p) 512) (lte (met 3 excerpt.p) 16.384) (lte (met 3 question.p) 4.096))  ~
    =/  page=journey  [reader.act p %offered ~]
    `[id.act (~(put by pages.book) id.act page)]
  =/  key=@ud  ?:(?=(%return -.act) id.act +.act)
  =/  found  (~(get by pages.book) key)
  ?~  found  ~
  =/  page  u.found
  ?.  ?=(?(%offered %reading) -.status.page)  ~
  ?.  ?:(?=(%recall -.act) =(actor home) =(actor reader.page))  ~
  =/  next=(unit result)
    ?-  -.act
      %recall   `[%recalled ~]
      %accept   ?:(?=(%offered -.status.page) `[%reading ~] ~)
      %decline  ?:(?=(%offered -.status.page) `[%declined ~] ~)
      %return   ?.  &(?=(%reading -.status.page) !=(0 reply.act) (lte (met 3 reply.act) 16.384))  ~
                `[%returned actor reply.act]
    ==
  ?~  next  ~
  `book(pages (~(put by pages.book) key page(status u.next)))
::  The addressed ship must accept before receiving the passage.
++  for-reader
  |=  [book=ledger actor=@p key=@ud]
  ^-  (unit passage)
  =/  found  (~(get by pages.book) key)
  ?~  found  ~
  ?.  &(=(actor reader.u.found) ?=(%reading -.status.u.found))  ~
  `text.u.found
--
