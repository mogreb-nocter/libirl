# Libirl

**A personal library and intellectual memory on your Urbit ship.**

> The library belongs to the reader, not the application.

Libirl is a Gall desk and a self-contained ship-served frontend for cataloguing books, keeping private reading notes, curating shelves, and sharing selected material with other ships. It is designed to be useful as a quiet, single-user library first—and to make personal distributed computing useful second.

## Install

You need an Urbit ship on the current system version (`zuse` 408). In Landscape, click **Get Urbit Apps** and search for `~ripdev-labpyl/libirl`.

Or, in the Dojo, run:

```text
|install ~ripdev-labpyl %libirl
```

When the **libirl** tile appears in Landscape, open it. This is version 0.1.0 and it is early, so keep your originals. Updates arrive from `~ripdev-labpyl` automatically.

## For readers who just want a library

Libirl is a place to keep the books you own or want to remember, the notes you make while reading, and the shelves you choose to show other people.

The current build includes:

- A library with **Covers** and **Catalogue** views.
- Adding a book in two taps: scan its barcode, check the card, add it. Full bibliographic details stay optional.
- Installing on a phone from Chrome.
- Private locations, notes, documents, and reading records.
- Curated shelves with explicit audiences rather than an automatic public profile.
- Ship-to-ship visits and letter workflows, with authorization checks on the agent.
- A restrained editorial visual system: flat colour fields, simple geometry, serif titles, uppercase authors, and the year in the top-right corner.
- Desktop and narrow-screen layouts, including touch-sized controls.

These are capabilities of the current desk, not a claim that every workflow has been verified on every ship. See [Verification and limits](#verification-and-limits).

### Why Urbit changes the model

A conventional library app usually owns a database on a service. Libirl instead keeps the authoritative records in the reader's ship. That distinction is practical, not just ideological:

| Conventional app model | Libirl / Urbit model | What it means |
| --- | --- | --- |
| The service owns the library database | The ship owns durable application state | Your records are not merely a copy stored behind someone else's login. |
| An account belongs to a platform | An `@p` ship identity belongs to you | Identity and access can be reasoned about as ships and explicit peers. |
| The app decides who sees a profile | Shelves and letters use explicit audiences and subscriptions | Sharing is a deliberate action, not an automatic exposure of private records. |
| The frontend is the product | The frontend is a replaceable presentation of ship-backed records | A new interface need not mean reconstructing the library from scratch. |
| The central service is required for ordinary use | The ship can serve the library itself | The core instrument does not depend on a hosted backend for its basic records. |
| Data is often trapped in one app | Typed records, marks, pokes, scries, and versioned state support other consumers | Other authorized tools can use the library without scraping a web page. |

### Where your books and files live

Everything you save is kept by the Libirl agent on **your own ship**, inside its pier. There is no Libirl server. Installing the app from another ship delivers code, not data, and the publisher gets no access to your library. Updates do arrive from the publisher automatically, so installing also means trusting their future versions.

| What | Where it is kept | Limit |
| --- | --- | --- |
| Books, locations, notes, shelves, reading history | Your ship | None set by Libirl |
| Private text documents (TXT, Markdown) | Your ship, attached to a book | 64 KiB each |
| PDF, EPUB and text files posted to a shared shelf or enclosed in a letter | Your ship | 10 MiB each, 32 MiB for all of them together |
| A file someone else opens from your shelf | Fetched from your ship; saved on their device if they download it | |
| Books scanned but not yet added, theme choice | That browser only | |

- When you look up an ISBN, that number goes to Open Library from your browser. Nothing else about your library is sent.
- Landscape loads the app's tile picture from this GitHub repository. That request says nothing about your library.
- **Import / export** saves books, notes, text documents and shelves as one unencrypted file. It does **not** include PDF or EPUB files, or letters. Keep your originals.
- There is no screen yet that lists stored files and their sizes, and a PDF cannot yet be attached privately to a book.
- Back up the ship itself to keep everything. Whoever runs the computer your ship lives on, including a hosting company, has access to its files.

Urbit does **not** automatically solve offline peers, consensus, moderation, or revocation. A ship can be unavailable, updates can be delayed, and revoking future access cannot take back copies already received. Libirl documents those limits rather than hiding them.

For a non-technical summary: **your library lives on your own computer/ship, your identity travels with you, and you choose exactly what to share.**

## For Urbit developers

### Source map

```text
desks/libirl/
  app/libirl.hoon          Gall agent and versioned state machine
  app/libirl/index.html    Self-contained HTML/CSS/JavaScript frontend
  sur/libirl.hoon          Public types for actions, records, shelves, and visits
  mar/                     Mark definitions and conversions
  lib/                     Agent helpers and test/support libraries
  tests/                   Hoon agent tests
  desk.docket-0            Launcher metadata and `/apps/libirl` site address
desks/libirl/tests/        Hoon agent tests
tests/desk.mjs             Isolated Chromium fixture regression harness
```

The frontend is served by the ship at `/apps/libirl`; it is not a separately hosted React application. The agent owns the durable state. The page is a client of that state, not its authoritative database.

### State and compatibility

`app/libirl.hoon` contains a versioned state chain, currently extending through `state-10`. Old versions remain in the source so saved state can be converted deliberately.

**Never edit a state version that has already run on a ship you care about.** Add the next version beside it and convert in `+on-load`. Test the upgrade with old tagged-state fixtures before release. A clean working tree is not evidence that migration is safe.

### Authorization and distribution

Pokes and subscriptions must check the requester (`src.bowl`) and the intended audience. Do not make a private record public to make a test pass. Remote data still needs validation at the mark/agent boundary.

A desk can be private without being published. Publishing is a separate effect with different permissions and consequences. In particular, updating an already distributed desk can release changes to subscribers; a private development desk must not be treated as a public one.

### Local development and verification

```sh
# Isolated Chromium regression at one width
node tests/desk.mjs 1180
node tests/desk.mjs 390
node tests/desk.mjs 320

# Full responsive matrix used for this candidate
for width in 320 390 480 535 600 701 720 800 900 1180; do
  node tests/desk.mjs "$width" || exit 1
done

# Compile from the approved Lab workspace (its wrapper is not included here)
./lab check
```

`./lab check` is a compile check, not a runtime health check. The Chromium harness uses fixture data and simulated ship responses; it does not prove authenticated ship behavior, physical-phone behavior, or multiplayer delivery.

`./lab push`, from that workspace, writes to the disposable `~zod` and `~nec` pair sequentially and requires separate approval. `./lab smoke` is not a general Libirl test runner; the project currently supports smoke only for Hello. For Libirl, use the owner-tested manual alternative and record exactly what was exercised.

See [the release guide](docs/RELEASE.md) for the general real-planet gates and approval boundaries.

## Design notes

The visual system is deliberately editorial rather than dashboard-like:

- Catalogue columns are **Title, Author, Year, Genre**, with **Shelf** when space permits.
- Series/volume is metadata, not a default column.
- Filters are available through interaction, not as a default toolbar control.
- Covers preserve the title, author, and top-right year while varying plain stock, two-tone fields, three-tone stripes, and simple geometric printer's marks.
- The optional Dürer treatment is an embedded public-domain engraving crop, not a remote artwork dependency.

Read the full [design and architecture guide](docs/DESIGN.md) for the palette, responsive rules, and the separation between presentation and authority.

## Verification and limits

For version 0.1.0:

- The browser tests passed at 320, 390, 720 and 1180 pixels wide, and the phone install test passed in Chromium. They use a stand-in ship and made-up data.
- A contrast check passed for every theme, light and dark, in rest, hover, focus and tap states.
- The app runs on its publishing ship and on one subscribing ship, which has taken its updates automatically.

Not yet verified:

- Barcode scanning with a physical phone camera on this version. The decoder has been tested with video.
- Installation by people outside the project.
- Large libraries over months of use, and every permission, revocation and reconnect case between ships on the live network.

## License and artwork

Libirl is released under the [MIT License](LICENSE). It includes library files from Urbit, also MIT ([URBIT-LICENSE.txt](URBIT-LICENSE.txt)), and a test harness by nisfeb, whose MIT notice is kept in `desks/libirl/lib/test.hoon` and `test-agent.hoon`.

- The Landscape tile, *The Isle of Babel*, adapts a public-domain painting by Arnold Böcklin. See [art/README.md](art/README.md).
- The optional Dürer cover is **Albrecht Dürer, _The Four Horsemen_**, The Met, object `19.73.209` / `DP816773`, public domain: <https://www.metmuseum.org/art/collection/search/336215>.

## Documentation

- [Design and architecture](docs/DESIGN.md)
- [Release guide](docs/RELEASE.md)
