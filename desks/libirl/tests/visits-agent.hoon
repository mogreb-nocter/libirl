/-  sur=libirl
/+  *test-agent
/=  agent  /app/libirl
|%
++  visit-agent-public
  ^-  public-shelf-1:sur
  [version=1 owner=~zod shelf=1 revision=1 title='Shared shelves' introduction=`'A public note' positions=~]
++  visit-agent-index
  ^-  visit-index-snapshot:sur
  [owner=~zod shelves=[[owner=~zod shelf=1 revision=1 title='Shared shelves'] ~]]
++  test-visit-lifecycle
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  public=public-shelf-1:sur  visit-agent-public
  =/  index=visit-index-snapshot:sur  visit-agent-index
  =/  fact=visit-shelf-fact:sur  [%snapshot public]
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~nec, src ~nec))
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~nec, src ~nec))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-follow ~zod]))
  ;<  *  bind:m  (do-agent /visit/index/~zod/1/libirl [~zod %libirl] [%fact %libirl-visit-index !>(index)])
  ;<  ~  bind:m  (set-src ~nec)
  =/  expected-index=json
    (need (de:json:html '{"index":{"owner":"~zod","status":"active","generation":1,"shelves":[{"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves"}]},"shelf":null}'))
  ;<  ~  bind:m  (ex-scry-result /x/visits !>(expected-index))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-open ~zod 1]))
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/2/libirl [~zod %libirl] [%fact %libirl-visit-shelf !>(fact)])
  ;<  ~  bind:m  (set-src ~nec)
  =/  expected-shelf=json
    (need (de:json:html '{"index":{"owner":"~zod","status":"active","generation":1,"shelves":[{"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves"}]},"shelf":{"owner":"~zod","shelf":1,"status":"active","generation":2,"revision":1,"snapshot":{"version":1,"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves","introduction":"A public note","positions":[]}}}'))
  ;<  ~  bind:m  (ex-scry-result /x/visits !>(expected-shelf))
  ::  A restored index can acknowledge after the shelf snapshot.
  ;<  *  bind:m  (do-agent /visit/index/~zod/1/libirl [~zod %libirl] [%watch-ack ~])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-scry-result /x/visits !>(expected-shelf))
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/2/libirl [~zod %libirl] [%fact %libirl-visit-shelf !>(fact)])
  ;<  ~  bind:m  (set-src ~nec)
  (ex-scry-result /x/visits !>(expected-shelf))
++  visit-agent-payload
  |=  [request=@t id=(unit @ud) revision=@ud title=@t]
  ^-  shelf-payload:sur
  [request id revision title ~ ~]
++  visit-agent-owner-public
  |=  [revision=@ud title=@t]
  ^-  public-shelf-1:sur
  [version=1 owner=~zod shelf=1 revision=revision title=title introduction=~ positions=~]
++  exact-card
  |=  wanted=card
  |=  candidate=card
  ^-  tang
  ?:  =(candidate wanted)  ~
  ['unexpected card' ~]
++  test-owner-visit-privacy
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  public=public-shelf-1:sur  (visit-agent-owner-public 1 'Shared shelves')
  =/  index=visit-index-snapshot:sur  [owner=~zod shelves=[[owner=~zod shelf=1 revision=1 title='Shared shelves'] ~]]
  =/  shelf-fact=visit-shelf-fact:sur  [%snapshot public]
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%shelf-save (visit-agent-payload 'req-visit-1' ~ 0 'Shared shelves')]))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%shelf-audience 1 [kind=%visiting ships=~]]))
  ;<  ~  bind:m  (set-src ~nec)
  ;<  caz=(list card)  bind:m  (do-watch /visit/index/~nec)
  ;<  ~  bind:m  (ex-cards caz (ex-fact ~ %libirl-visit-index !>(index)) ~)
  ;<  caz=(list card)  bind:m  (do-watch /visit/shelf/~nec/1)
  ;<  ~  bind:m  (ex-cards caz (ex-fact ~ %libirl-visit-shelf !>([%snapshot public])) ~)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  caz=(list card)  bind:m  (do-poke %libirl-action !>(`action:sur`[%shelf-save (visit-agent-payload 'req-visit-2' `1 1 'Updated shelves')]))
  =/  updated-public=public-shelf-1:sur  (visit-agent-owner-public 2 'Updated shelves')
  =/  updated-index=visit-index-snapshot:sur  [owner=~zod shelves=[[owner=~zod shelf=1 revision=2 title='Updated shelves'] ~]]
  ;<  ~  bind:m  (ex-cards (scag 2 caz) ~[(ex-fact ~[/visit/index/~nec] %libirl-visit-index !>(updated-index)) (ex-fact ~[/visit/shelf/~nec/1] %libirl-visit-shelf !>([%snapshot updated-public]))])
  ;<  caz=(list card)  bind:m  (do-poke %libirl-action !>(`action:sur`[%shelf-audience 1 [kind=%restricted ships=[~bud ~]]]))
  =/  empty-index=visit-index-snapshot:sur  [owner=~zod shelves=~]
  =/  wanted-kick=card  [%give %kick ~[/visit/shelf/~nec/1] `~nec]
  ;<  ~  bind:m  (ex-cards (scag 2 caz) ~[(ex-fact ~[/visit/index/~nec] %libirl-visit-index !>(empty-index)) (exact-card wanted-kick)])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-fail (do-watch /visit/shelf/~nec/1))
  ;<  ~  bind:m  (set-src ~bud)
  ;<  *  bind:m  (do-watch /visit/shelf/~bud/1)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  caz=(list card)  bind:m  (do-poke %libirl-action !>(`action:sur`[%shelf-withdraw 1]))
  =/  wanted-bud-kick=card  [%give %kick ~[/visit/shelf/~bud/1] `~bud]
  ;<  ~  bind:m  (ex-cards (scag 2 caz) ~[(ex-fact ~[/visit/shelf/~bud/1] %libirl-visit-shelf !>([%removed owner=~zod shelf=1 revision=3])) (exact-card wanted-bud-kick)])
  ::  Withdrawal must leave the owner's original shelf editable.
  ;<  ~  bind:m  (set-src ~bud)
  ;<  ~  bind:m  (ex-fail (do-watch /visit/shelf/~bud/1))
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%shelf-save (visit-agent-payload 'req-after-withdraw' `1 3 'Private again')]))
  ;<  ~  bind:m  (set-src ~bud)
  (ex-fail (do-watch /visit/shelf/~bud/1))
++  test-visit-terminal-states
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  index=visit-index-snapshot:sur  visit-agent-index
  =/  public=public-shelf-1:sur  visit-agent-public
  =/  removed=visit-shelf-fact:sur  [%removed owner=~zod shelf=1 revision=2]
  =/  nack=(unit tang)  `~[leaf+"denied"]
  =/  index-json=json
    (need (de:json:html '{"index":{"owner":"~zod","status":"active","generation":1,"shelves":[{"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves"}]},"shelf":null}'))
  =/  withdrawn-json=json
    (need (de:json:html '{"index":{"owner":"~zod","status":"active","generation":1,"shelves":[{"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves"}]},"shelf":{"owner":"~zod","shelf":1,"status":"withdrawn","generation":2,"revision":2,"snapshot":null}}'))
  =/  refused-json=json
    (need (de:json:html '{"index":{"owner":"~zod","status":"active","generation":1,"shelves":[{"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves"}]},"shelf":{"owner":"~zod","shelf":1,"status":"refused","generation":3,"revision":0,"snapshot":null}}'))
  =/  active-json=json
    (need (de:json:html '{"index":{"owner":"~zod","status":"active","generation":1,"shelves":[{"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves"}]},"shelf":{"owner":"~zod","shelf":1,"status":"active","generation":4,"revision":1,"snapshot":{"version":1,"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves","introduction":"A public note","positions":[]}}}'))
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~nec, src ~nec))
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~nec, src ~nec))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-follow ~zod]))
  ;<  *  bind:m  (do-agent /visit/index/~zod/1/libirl [~zod %libirl] [%fact %libirl-visit-index !>(index)])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-scry-result /x/visits !>(index-json))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-open ~zod 1]))
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/2/libirl [~zod %libirl] [%fact %libirl-visit-shelf !>([%snapshot public])])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/2/libirl [~zod %libirl] [%fact %libirl-visit-shelf !>(removed)])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-scry-result /x/visits !>(withdrawn-json))
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/2/libirl [~zod %libirl] [%fact %libirl-visit-shelf !>([%snapshot public])])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-scry-result /x/visits !>(withdrawn-json))
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/2/libirl [~zod %libirl] [%kick ~])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-scry-result /x/visits !>(withdrawn-json))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-open ~zod 1]))
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/3/libirl [~zod %libirl] [%watch-ack nack])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-scry-result /x/visits !>(refused-json))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-open ~zod 1]))
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/4/libirl [~zod %libirl] [%fact %libirl-visit-shelf !>([%snapshot public])])
  ;<  ~  bind:m  (set-src ~nec)
  (ex-scry-result /x/visits !>(active-json))
++  test-visit-restore
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  index=visit-index-snapshot:sur  visit-agent-index
  =/  public=public-shelf-1:sur  visit-agent-public
  =/  index-watch=card  [%pass /visit/index/~zod/1/libirl %agent [~zod %libirl] %watch /visit/index/~nec]
  =/  shelf-watch=card  [%pass /visit/shelf/~zod/1/2/libirl %agent [~zod %libirl] %watch /visit/shelf/~nec/1]
  =/  active-json=json
    (need (de:json:html '{"index":{"owner":"~zod","status":"active","generation":1,"shelves":[{"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves"}]},"shelf":{"owner":"~zod","shelf":1,"status":"active","generation":2,"revision":1,"snapshot":{"version":1,"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves","introduction":"A public note","positions":[]}}}'))
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~nec, src ~nec))
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~nec, src ~nec))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-follow ~zod]))
  ;<  *  bind:m  (do-agent /visit/index/~zod/1/libirl [~zod %libirl] [%fact %libirl-visit-index !>(index)])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-open ~zod 1]))
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/2/libirl [~zod %libirl] [%fact %libirl-visit-shelf !>([%snapshot public])])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  b=bowl  bind:m  get-bowl
  ;<  ~  bind:m  (set-bowl b(wex ~))
  ;<  caz=(list card)  bind:m  (do-load agent ~)
  ;<  ~  bind:m  (ex-cards caz ~[(exact-card index-watch) (exact-card shelf-watch)])
  ;<  ~  bind:m  (ex-scry-result /x/visits !>(active-json))
  ;<  caz=(list card)  bind:m  (do-load agent ~)
  (ex-cards caz ~)
++  test-visit-claim-guards
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  index=visit-index-snapshot:sur  visit-agent-index
  =/  public=public-shelf-1:sur  visit-agent-public
  =/  wrong-index=visit-index-snapshot:sur
    [owner=~bud shelves=[[owner=~bud shelf=9 revision=99 title='Wrong'] ~]]
  =/  wrong-owner=public-shelf-1:sur
    [version=1 owner=~bud shelf=1 revision=2 title='Wrong' introduction=~ positions=~]
  =/  wrong-shelf=public-shelf-1:sur
    [version=1 owner=~zod shelf=2 revision=2 title='Wrong' introduction=~ positions=~]
  =/  index-json=json
    (need (de:json:html '{"index":{"owner":"~zod","status":"active","generation":1,"shelves":[{"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves"}]},"shelf":null}'))
  =/  active-json=json
    (need (de:json:html '{"index":{"owner":"~zod","status":"active","generation":1,"shelves":[{"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves"}]},"shelf":{"owner":"~zod","shelf":1,"status":"active","generation":2,"revision":1,"snapshot":{"version":1,"owner":"~zod","shelf":1,"revision":1,"title":"Shared shelves","introduction":"A public note","positions":[]}}}'))
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~nec, src ~nec))
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~nec, src ~nec))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-follow ~zod]))
  ;<  *  bind:m  (do-agent /visit/index/~zod/1/libirl [~zod %libirl] [%fact %libirl-visit-index !>(index)])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  *  bind:m  (do-agent /visit/index/~zod/1/libirl [~zod %libirl] [%fact %libirl-visit-index !>(wrong-index)])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-scry-result /x/visits !>(index-json))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-open ~zod 1]))
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/2/libirl [~zod %libirl] [%fact %libirl-visit-shelf !>([%snapshot public])])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/2/libirl [~zod %libirl] [%fact %libirl-visit-shelf !>([%snapshot wrong-owner])])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  *  bind:m  (do-agent /visit/shelf/~zod/1/2/libirl [~zod %libirl] [%fact %libirl-visit-shelf !>([%snapshot wrong-shelf])])
  ;<  ~  bind:m  (set-src ~nec)
  (ex-scry-result /x/visits !>(active-json))
++  test-index-refusal-cleanup
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  index=visit-index-snapshot:sur  visit-agent-index
  =/  public=public-shelf-1:sur  visit-agent-public
  =/  index-wire=wire  /visit/index/~zod/1/libirl
  =/  shelf-wire=wire  /visit/shelf/~zod/1/2/libirl
  =/  leave=card  [%pass shelf-wire %agent [~zod %libirl] %leave ~]
  =/  nack=(unit tang)  `~[leaf+"denied"]
  =/  refused-json=json
    (need (de:json:html '{"index":{"owner":"~zod","status":"refused","generation":1,"shelves":[]},"shelf":null}'))
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~nec, src ~nec))
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-bowl %*(. *bowl our ~nec, src ~nec))
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-follow ~zod]))
  ;<  *  bind:m  (do-agent index-wire [~zod %libirl] [%fact %libirl-visit-index !>(index)])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%visit-open ~zod 1]))
  ;<  *  bind:m  (do-agent shelf-wire [~zod %libirl] [%fact %libirl-visit-shelf !>([%snapshot public])])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  caz=(list card)  bind:m  (do-agent index-wire [~zod %libirl] [%watch-ack nack])
  ;<  ~  bind:m  (set-src ~nec)
  ;<  ~  bind:m  (ex-cards (scag 1 caz) ~[(exact-card leave)])
  (ex-scry-result /x/visits !>(refused-json))
++  test-shelf-update-revokes-atomically
  %-  eval-mare
  =/  m  (mare ,~)
  ^-  form:m
  =/  public=public-shelf-1:sur  (visit-agent-owner-public 1 'Shared shelves')
  =/  index=visit-index-snapshot:sur
    [owner=~zod shelves=[[owner=~zod shelf=1 revision=1 title='Shared shelves'] ~]]
  =/  empty-index=visit-index-snapshot:sur  [owner=~zod shelves=~]
  =/  wanted-kick=card  [%give %kick ~[/visit/shelf/~nec/1] `~nec]
  ;<  *  bind:m  (do-init %libirl agent)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%shelf-update payload=(visit-agent-payload 'req-update-1' ~ 0 'Shared shelves') audience=[kind=%visiting ships=~]]))
  ;<  ~  bind:m  (set-src ~nec)
  ;<  caz=(list card)  bind:m  (do-watch /visit/index/~nec)
  ;<  ~  bind:m  (ex-cards caz (ex-fact ~ %libirl-visit-index !>(index)) ~)
  ;<  caz=(list card)  bind:m  (do-watch /visit/shelf/~nec/1)
  ;<  ~  bind:m  (ex-cards caz (ex-fact ~ %libirl-visit-shelf !>([%snapshot public])) ~)
  ;<  ~  bind:m  (set-src ~zod)
  ;<  caz=(list card)  bind:m
    (do-poke %libirl-action !>(`action:sur`[%shelf-update payload=(visit-agent-payload 'req-update-2' `1 1 'Revised private shelf') audience=[kind=%private ships=[~nec ~]]]))
  ;<  ~  bind:m  (ex-cards (scag 2 caz) ~[(ex-fact ~[/visit/index/~nec] %libirl-visit-index !>(empty-index)) (exact-card wanted-kick)])
  ::  Replaying an old public save cannot undo revocation.
  ;<  *  bind:m  (do-poke %libirl-action !>(`action:sur`[%shelf-update payload=(visit-agent-payload 'req-update-1' ~ 0 'Shared shelves') audience=[kind=%visiting ships=~]]))
  ;<  ~  bind:m  (set-src ~nec)
  (ex-fail (do-watch /visit/shelf/~nec/1))
--