/-  s=libirl
/+  *test-agent
/=  agent  /app/libirl
/=  am  /mar/libirl-action
|%
++  test-file-access
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  draft=accession-draft-2:s  ['Book' ~ ~ ~ ~ ~ ~ ~ ~ ~ ~]
  =/  add=action:s  [%accession-desk 'first' draft 'new-work' ~ ~ ~]
  =/  pick=shelf-selection-input:s  [~ 0 1 `1 ~ ~ ~ ~ ~ ~ ~ ~]
  =/  shelve=action:s  [%shelf-update ['shelf' ~ 0 'Books' ~ ~[pick]] [%restricted ~[~nec]]]
  =/  put=action:s  (json:grab:am (need (de:json:html '{"bind-file":[1,1,1,{"kind":"restricted","ships":["~nec"]},"txt","Qm9vaw=="]}')))
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~zod, src ~zod))
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  *  bind:m  (do-poke %libirl-action !>(add))
  ;<  *  bind:m  (do-poke %libirl-action !>(shelve))
  ::  Boundary atoms exercise the encoded size guard without a large fixture.
  ?>  ?=(%bind-file -.put)
  =/  max=@t  (lsh [3 13.981.014] '==')
  =/  over=@t  (lsh [3 13.981.014] 'A=')
  ;<  *  bind:m  (do-poke %libirl-action !>(put(data max)))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(put(data over))))
  ;<  *  bind:m  (do-poke %libirl-action !>(put))
  ;<  *  bind:m  (do-load agent ~)
  ;<  ~  bind:m  (set-src ~bud)
  ;<  ~  bind:m  (ex-fail (do-watch /folio/~bud/1/1/1))
  ;<  ~  bind:m  (ex-fail (do-watch /downloads))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(put)))
  ;<  ~  bind:m  (set-src ~nec)
  ;<  *  bind:m  (do-watch /folio/~nec/1/1/2)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:s`[%shelf-audience 1 [%private ~]]))
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(put)))
  ;<  ~  bind:m  (set-src ~nec)
  (ex-fail (do-watch /folio/~nec/1/1/3))
++  test-private-letter
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  send=action:s  (json:grab:am (need (de:json:html '{"enclose":["~nec",1,["Republic","Letter - TXT","Hi",""],"txt","Qm9vaw=="]}')))
  =/  accept=mail:s  ['accept' 1 *passage:s '']
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~zod, src ~zod))
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  *  bind:m  (do-poke %libirl-action !>(send))
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-fail (do-watch /folio/~nec/0/1/1))
  ;<  *  bind:m  (do-poke %libirl-mail !>(accept))
  ;<  *  bind:m  (do-watch /folio/~nec/0/1/2)
  ;<  ~  bind:m  (set-src ~bud)
  ;<  ~  bind:m  (ex-fail (do-watch /folio/~nec/0/1/3))
  (ex-fail (do-watch /folio/~bud/0/1/4))
++  test-file-relay
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  req=action:s  (json:grab:am (need (de:json:html '{"fetch-file":["~nec",1,2,42]}')))
  =/  file=json  (need (de:json:html '{"ext":"txt","data":"Qm9vaw=="}'))
  =/  reply=json  [%a ~[(numb:enjs:format 42) file]]
  =/  expected=card  [%pass /folio/~nec/42 %agent [~nec %libirl] %watch /folio/~zod/1/2/42]
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~zod, src ~zod))
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  *  bind:m  (do-watch /downloads)
  ;<  caz=(list card)  bind:m  (do-poke %libirl-action !>(req))
  ?>  =(caz ~[expected])
  ;<  more=(list card)  bind:m  (do-agent /folio/~nec/42 [~nec %libirl] [%fact %json !>(file)])
  (ex-cards more ~[(ex-fact ~[/downloads] %json !>(reply))])
--
