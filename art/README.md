# The Isle of Babel

The Libirl Landscape image adapts Arnold Böcklin’s *Die Toteninsel III* (1883), Alte Nationalgalerie, Berlin, from a public-domain reproduction.[1] The square composition extends the water and blends sections of the original sky above the cypresses. A passage of hexagonal, book-lined rooms opens behind the landing, a nod to Jorge Luis Borges’s *The Library of Babel*. The left cliff bears the Hoon runes `|%` (a core) and `++` (an arm). The gate rune `|=` is cut into the right cliff.

`isle-of-babel.webp` is the 512 × 512 tile. The app serves an identical copy, `desks/libirl/app/libirl/isle-of-babel.webp`, at `/apps/libirl/isle-of-babel.webp`, as a fallback. `desk.docket-0` links to this file on GitHub, pinned to one commit, so people browsing Landscape see the painting before they install. If the painting changes, update that link and keep the two copies in sync. Do not embed the image in the docket: parsing a long cord on a planet takes longer than the release tools allow. `node tests/desk.mjs 390` checks the tile address, app route, matching bytes and browser decode. The edition shown in the Landscape grid is independent of the desktop launcher’s own icon.

`desks/libirl/app/libirl/icon.webp` is that launcher hexagon at 512 × 512, for phones. It is a whole-pixel enlargement whose corners stay inside Android’s safe circle.

## Sources

[1] https://commons.wikimedia.org/wiki/File:Arnold_B%C3%B6cklin_-_Die_Toteninsel_III_%28Alte_Nationalgalerie,_Berlin%29.jpg — Arnold Böcklin, Die Toteninsel III (1883), Alte Nationalgalerie · Wikimedia Commons
