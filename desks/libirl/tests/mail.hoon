/-  s=libirl
/+  *test-agent
/=  agent  /app/libirl
/=  am  /mar/libirl-action
|%
++  exact-mail
  |=  want=card
  |=  got=card
  ^-  tang
  ?:  =(want got)  ~
  ['wrong envelope' ~]
++  test-dispatch
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  parcel  `passage:s`['Republic' 'VII' 'Cave' 'Who?']
  =/  send=action:s  (json:grab:am (need (de:json:html '{"post":["~nec","send",1,["Republic","VII","Cave","Who?"],""]}')))
  =/  accept=mail:s  ['accept' 1 *passage:s '']
  =/  reply=mail:s  ['return' 1 *passage:s 'Me']
  =/  invite=mail:s  ['offer' 1 ['Republic' '' '' ''] '']
  =/  opened=mail:s  ['reading' 1 parcel '']
  =/  receipt=mail:s  ['returned' 1 *passage:s '']
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~zod, src ~zod))
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  out=(list card)  bind:m  (do-poke %libirl-action !>(send))
  ;<  ~  bind:m  (ex-cards (scag 1 out) ~[(exact-mail [%pass /post/~nec/1/offer %agent [~nec %libirl] %poke %libirl-mail !>(invite)])])
  ;<  *  bind:m  (do-load agent ~)
  ;<  ~  bind:m  (set-src ~bud)
  ;<  ~  bind:m  (ex-fail (do-watch /journeys))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-mail !>(accept)))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(send)))
  ;<  ~  bind:m  (set-src ~nec)
  ;<  more=(list card)  bind:m  (do-poke %libirl-mail !>(accept))
  ;<  ~  bind:m  (ex-cards (scag 1 more) ~[(exact-mail [%pass /post/~nec/1/reading %agent [~nec %libirl] %poke %libirl-mail !>(opened)])])
  ;<  back=(list card)  bind:m  (do-poke %libirl-mail !>(reply))
  ;<  ~  bind:m  (ex-cards (scag 1 back) ~[(exact-mail [%pass /post/~nec/1/returned %agent [~nec %libirl] %poke %libirl-mail !>(receipt)])])
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-mail !>(reply)))
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-load agent ~)
  =/  snapshot  (need (de:json:html '{"serial":1,"sent":[{"peer":"~nec","id":1,"stage":"returned","title":"Republic","at":"VII","excerpt":"Cave","question":"Who?","reply":"Me"}],"received":[],"failure":""}'))
  ;<  out2=(list card)  bind:m  (do-watch /journeys)
  (ex-cards out2 ~[(ex-fact ~ %json !>(snapshot))])
++  test-reader
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  invite=mail:s  ['offer' 1 ['Republic' '' '' ''] '']
  =/  parcel  `passage:s`['Republic' 'VII' 'Cave' 'Who?']
  =/  opened=mail:s  ['reading' 1 parcel '']
  =/  accept=mail:s  ['accept' 1 *passage:s '']
  =/  reply=mail:s  ['return' 1 *passage:s 'Me']
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~nec, src ~nec))
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-mail !>(invite))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-mail !>(opened)))
  ;<  ~  bind:m  (set-src ~nec)
  ;<  out=(list card)  bind:m  (do-poke %libirl-action !>(`action:s`[%post ~zod accept]))
  ;<  ~  bind:m  (ex-cards (scag 1 out) ~[(exact-mail [%pass /post/~zod/1/accept %agent [~zod %libirl] %poke %libirl-mail !>(accept)])])
  ;<  *  bind:m  (do-load agent ~)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-mail !>(opened))
  ;<  ~  bind:m  (set-src ~nec)
  ;<  out2=(list card)  bind:m  (do-poke %libirl-action !>(`action:s`[%post ~zod reply]))
  ;<  ~  bind:m  (ex-cards (scag 1 out2) ~[(exact-mail [%pass /post/~zod/1/return %agent [~zod %libirl] %poke %libirl-mail !>(reply)])])
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-mail !>(`mail:s`['returned' 1 *passage:s '']))
  (ex-fail (do-poke %libirl-mail !>(opened)))
++  test-v6-mail-upgrade
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  notes=(map @t leaf:s)  ~
  =.  notes  (~(put by notes) 'page' ['page' 1 1 1 'margin' 'VII' 'Cave' 'Private'])
  =/  old  [%6 notes %5 ~ ~ %4 ~ ~ ~ ~ 0 0 0 0 ~ ~ 0 ~ ~ 0 ~ ~]
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~zod, src ~zod))
  ;<  *  bind:m  (do-load agent `!>(old))
  ;<  *  bind:m  (do-load agent ~)
  =/  expected  (need (de:json:html '[{"id":"page","copy":1,"edition":1,"revision":1,"kind":"margin","at":"VII","quote":"Cave","body":"Private"}]'))
  ;<  ~  bind:m  (ex-scry-result /x/commonplace !>(expected))
  =/  empty  (need (de:json:html '{"serial":0,"sent":[],"received":[],"failure":""}'))
  ;<  facts=(list card)  bind:m  (do-watch /journeys)
  (ex-cards facts ~[(ex-fact ~ %json !>(empty))])
--
