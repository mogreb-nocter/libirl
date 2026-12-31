/-  s=libirl
/+  j=journey
|%
+$  item  [stage=@t text=passage:s reply=@t]
+$  inbox  (map [@p @ud] item)
+$  desk  [sent=ledger:j got=inbox failure=@t]
++  route
  |=  [box=desk home=@p src=@p peer=@p msg=mail:s]
  ^-  [desk (unit mail:s)]
  ?>  &(!=(peer home) |(=(src home) =(src peer)))
  =/  own  =(src home)
  =/  id  num.msg
  =/  op  op.msg
  ?>  &((gth id 0) (lte id 9.007.199.254.740.991) (lte (met 3 reply.msg) 16.384))
  =.  failure.box  ''
  ?:  &(own |(=('send' op) =('recall' op)))
    =/  move=action:j  ?:(=('send' op) [%send id peer text.msg] [%recall id])
    =.  sent.box  (need (step:j sent.box home src move))
    =/  page  (~(got by pages.sent.box) id)
    ?>  =(reader.page peer)
    ?:  =('send' op)
      [box `['offer' id [title.text.page '' '' ''] '']]
    [box `['recalled' id *passage:s '']]
  ?:  &(!own |(=('accept' op) =('decline' op) =('return' op)))
    =/  move=action:j
      ?:  =('accept' op)  [%accept id]
      ?:  =('decline' op)  [%decline id]
      [%return id reply.msg]
    =.  sent.box  (need (step:j sent.box home src move))
    ?:  =('accept' op)
      [box `['reading' id (need (for-reader:j sent.box src id)) '']]
    [box `[?:(=('return' op) 'returned' 'declined') id *passage:s '']]
  =/  key  [peer id]
  =/  prev  (~(get by got.box) key)
  ?:  &(!own =('offer' op))
    ?>  &(?=(~ prev) (lth (lent ~(tap by got.box)) 256) (lte (met 3 title.text.msg) 512))
    =/  info=item  ['offered' [title.text.msg '' '' ''] '']
    [box(got (~(put by got.box) key info)) ~]
  =/  entry  (need prev)
  =/  phase  stage.entry
  ?:  own
    ?:  =('dismiss' op)  [box(got (~(del by got.box) key)) ~]
    ?>  |(&(|(=('accept' op) =('decline' op)) =('offered' phase)) &(=('return' op) =('reading' phase) !=(0 reply.msg)))
    =/  pending=item  [op text.entry reply.msg]
    [box(got (~(put by got.box) key pending)) `[op id *passage:s reply.msg]]
  =/  updated=item
    ?:  &(=('recalled' op) !=('returned' phase) !=('declined' phase))  ['recalled' [title.text.entry '' '' ''] '']
    ?:  &(=('returned' op) =('return' phase))  ['returned' text.entry reply.entry]
    ?:  &(=('declined' op) =('decline' phase))  ['declined' text.entry '']
    ?>  &(=('reading' op) =('accept' phase) =(title.text.entry title.text.msg))
    ?>  &((lte (met 3 locator.text.msg) 512) (lte (met 3 excerpt.text.msg) 16.384) (lte (met 3 question.text.msg) 4.096))
    ['reading' text.msg '']
  [box(got (~(put by got.box) key updated)) ~]
++  row
  |=  [peer=@p id=@ud rec=item]
  ^-  json
  %-  pairs:enjs:format
  :~  ['peer' [%s (scot %p peer)]]
      ['id' (numb:enjs:format id)]
      ['stage' [%s stage.rec]]
      ['title' [%s title.text.rec]]
      ['at' [%s locator.text.rec]]
      ['excerpt' [%s excerpt.text.rec]]
      ['question' [%s question.text.rec]]
      ['reply' [%s reply.rec]]
  ==
++  view
  |=  box=desk
  ^-  json
  =/  outgoing
    %+  turn  ~(tap by pages.sent.box)
    |=  [id=@ud page=journey:j]
    =/  answer  ?:(?=(%returned -.status.page) reply.status.page '')
    (row reader.page id [-.status.page text.page answer])
  =/  incoming
    %+  turn  ~(tap by got.box)
    |=  [[peer=@p id=@ud] rec=item]
    (row peer id rec)
  %-  pairs:enjs:format
  :~  ['serial' (numb:enjs:format serial.sent.box)]
      ['sent' [%a outgoing]]
      ['received' [%a incoming]]
      ['failure' [%s failure.box]]
  ==
--
