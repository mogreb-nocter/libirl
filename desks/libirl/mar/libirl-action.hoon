::  Turns JSON page actions into typed Gall actions. Null means unknown;
::  the accession-desk draft keeps the original ISBN string for validation.
/-  *libirl
|_  act=action
++  grab
  |%
  ++  noun  action
  ++  draft-json
    |=  jon=^json
    ^-  accession-draft-2
    %.  jon
    %-  ot:dejs:format
    :~  title+so:dejs:format
        credit+(mu:dejs:format so:dejs:format)
        translator+(mu:dejs:format so:dejs:format)
        publisher+(mu:dejs:format so:dejs:format)
        year+(mu:dejs:format so:dejs:format)
        edition+(mu:dejs:format so:dejs:format)
        isbn+(mu:dejs:format so:dejs:format)
        series+(mu:dejs:format so:dejs:format)
        volume+(mu:dejs:format so:dejs:format)
        location+(mu:dejs:format so:dejs:format)
        source+(mu:dejs:format so:dejs:format)
    ==
  ++  shelf-selection-input-json
    |=  jon=^json
    ^-  shelf-selection-input
    %.  jon
    %-  ot:dejs:format
    :~  id+(mu:dejs:format ni:dejs:format)
        position+ni:dejs:format
        work+ni:dejs:format
        edition+(mu:dejs:format ni:dejs:format)
        credit+(mu:dejs:format so:dejs:format)
        translator+(mu:dejs:format so:dejs:format)
        publisher+(mu:dejs:format so:dejs:format)
        year+(mu:dejs:format so:dejs:format)
        edition-statement+(mu:dejs:format so:dejs:format)
        series+(mu:dejs:format so:dejs:format)
        volume+(mu:dejs:format so:dejs:format)
        inscription+(mu:dejs:format so:dejs:format)
    ==
  ++  shelf-payload-json
    |=  jon=^json
    ^-  shelf-payload
    %.  jon
    %-  at:dejs:format
    ~[so:dejs:format (mu:dejs:format ni:dejs:format) ni:dejs:format so:dejs:format (mu:dejs:format so:dejs:format) (ar:dejs:format shelf-selection-input-json)]
  ++  audience-json
    |=  jon=^json
    ^-  shelf-audience
    %.  jon
    %-  ot:dejs:format
    :~  kind+so:dejs:format
        ships+(ar:dejs:format (se:dejs:format %p))
    ==
  ++  json
    |=  jon=^json
    ^-  action
    %.  jon
    %-  of:dejs:format
    :~  [%accession (at:dejs:format ~[so:dejs:format (mu:dejs:format so:dejs:format) (mu:dejs:format so:dejs:format) (mu:dejs:format so:dejs:format) (mu:dejs:format so:dejs:format) (mu:dejs:format so:dejs:format)])]
        [%bind-file (at:dejs:format ~[ni:dejs:format ni:dejs:format ni:dejs:format audience-json so:dejs:format so:dejs:format])]
        [%enclose (at:dejs:format ~[(se:dejs:format %p) ni:dejs:format (at:dejs:format ~[so:dejs:format so:dejs:format so:dejs:format so:dejs:format]) so:dejs:format so:dejs:format])]
        [%fetch-file (at:dejs:format ~[(se:dejs:format %p) ni:dejs:format ni:dejs:format ni:dejs:format])]
        [%post (at:dejs:format ~[(se:dejs:format %p) so:dejs:format ni:dejs:format (at:dejs:format ~[so:dejs:format so:dejs:format so:dejs:format so:dejs:format]) so:dejs:format])]
        [%pin (at:dejs:format ~[so:dejs:format ni:dejs:format])]
        [%commonplace (at:dejs:format ~[so:dejs:format ni:dejs:format ni:dejs:format ni:dejs:format so:dejs:format so:dejs:format so:dejs:format so:dejs:format])]
        [%file-copy (at:dejs:format ~[so:dejs:format ni:dejs:format ni:dejs:format so:dejs:format (ar:dejs:format ni:dejs:format)])]
        [%correct (at:dejs:format ~[so:dejs:format draft-json draft-json ni:dejs:format ni:dejs:format ni:dejs:format])]
        [%accession-desk (at:dejs:format ~[so:dejs:format draft-json so:dejs:format (mu:dejs:format ni:dejs:format) (mu:dejs:format ni:dejs:format) (mu:dejs:format ni:dejs:format)])]
        [%catalogue (at:dejs:format ~[(at:dejs:format ~[so:dejs:format draft-json so:dejs:format (mu:dejs:format ni:dejs:format) (mu:dejs:format ni:dejs:format) (mu:dejs:format ni:dejs:format)]) (mu:dejs:format so:dejs:format) (mu:dejs:format so:dejs:format) (mu:dejs:format draft-json)])]
        [%shelf-save shelf-payload-json]
        [%shelf-update (at:dejs:format ~[shelf-payload-json audience-json])]
        [%shelf-audience (at:dejs:format ~[ni:dejs:format audience-json])]
        [%shelf-withdraw ni:dejs:format]
        [%visit-follow (se:dejs:format %p)]
        [%visit-open (at:dejs:format ~[(se:dejs:format %p) ni:dejs:format])]
        [%visit-close (se:dejs:format %p)]
    ==
  --
++  grow
  |%
  ++  noun  act
  --
++  grad  %noun
--
