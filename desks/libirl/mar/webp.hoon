::  WebP image. Holds octs, not a bare atom: a file may end in a zero byte,
::  which an atom would drop.
::
|_  own=octs
++  grow
  |%
  ++  mime  [/image/webp own]
  ++  noun  own
  --
++  grab
  |%
  ++  mime  |=([=mite =octs] octs)
  ++  noun  octs
  --
++  grad  %mime
--
