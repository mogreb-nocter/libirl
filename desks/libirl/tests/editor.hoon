/-  s=libirl
/+  *test-agent, post
/=  agent  /app/libirl
/=  am  /mar/libirl-action
|%
++  test-private-pin
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  notes=(map @t leaf:s)  ~
  =.  notes  (~(put by notes) 'page' ['page' 1 1 1 'margin' 'VII' 'Cave' 'Private'])
  =/  old  [%7 *desk:post %6 notes %5 ~ ~ %4 ~ ~ ~ ~ 0 0 0 0 ~ ~ 0 ~ ~ 0 ~ ~]
  =/  pin=action:s  (json:grab:am (need (de:json:html '{"pin":["page",1]}')))
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~zod, src ~zod))
  ;<  *  bind:m  (do-load agent `!>(old))
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-fail (do-poke %libirl-action !>(pin)))
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(pin))
  ;<  *  bind:m  (do-load agent ~)
  =/  expected  (need (de:json:html '{"pins":["page"],"commonplace":[{"id":"page","copy":1,"edition":1,"revision":1,"kind":"margin","at":"VII","quote":"Cave","body":"Private"}],"register":[],"legacy":[],"receipts":[]}'))
  ;<  ~  bind:m  (ex-scry-result /x/register !>(expected))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:s`[%pin 'page' 0]))
  =/  unpinned  (need (de:json:html '{"commonplace":[{"id":"page","copy":1,"edition":1,"revision":1,"kind":"margin","at":"VII","quote":"Cave","body":"Private"}],"register":[],"legacy":[],"receipts":[]}'))
  ;<  ~  bind:m  (ex-scry-result /x/register !>(unpinned))
  (ex-fail (do-poke %libirl-action !>(`action:s`[%pin 'missing' 1])))
--
