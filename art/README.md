# The Isle of Babel

The Libirl Landscape image adapts Arnold Böcklin’s *Die Toteninsel III* (1883), Alte Nationalgalerie, Berlin, from a public-domain reproduction.[1] The square composition extends the water and blends sections of the original sky above the cypresses. A passage of hexagonal, book-lined rooms opens behind the landing, a nod to Jorge Luis Borges’s *The Library of Babel*. The left cliff bears the Hoon runes `|%` (a core) and `++` (an arm). The gate rune `|=` is cut into the right cliff.

`isle-of-babel.webp` is the 512 × 512 tile. Its bytes are embedded in `desks/libirl/desk.docket-0` as a WebP data URI, not loaded from an image host. Keep the two copies in sync. `node tests/desk.mjs 390` checks the actual Docket image, app route, encoded size and browser decode. The edition shown in the Landscape grid is independent of the desktop launcher’s own icon.

## Sources

[1] https://commons.wikimedia.org/wiki/File:Arnold_B%C3%B6cklin_-_Die_Toteninsel_III_%28Alte_Nationalgalerie,_Berlin%29.jpg — Arnold Böcklin, Die Toteninsel III (1883), Alte Nationalgalerie · Wikimedia Commons
