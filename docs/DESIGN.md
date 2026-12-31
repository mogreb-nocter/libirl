# Libirl design and architecture

## 1. The product idea

Libirl is intended to feel like a personal library, not an engagement dashboard. The useful object is a durable collection of works, editions, physical copies, notes, and selected shelves. The interface should help a reader find and understand those records without turning reading into a metrics exercise.

The design has two audiences:

1. **A reader** who wants a calm place for a collection and private thoughts.
2. **An Urbit developer** who needs stable records, explicit authorization, and a frontend that can be replaced without replacing the library.

Those audiences share the same constraint: presentation must not become the source of truth.

## 2. Catalogue: make the useful columns visible

The default catalogue is deliberately sparse:

```text
Title | Author | Year | Genre | Shelf (when space permits)
```

### Why no default Series/Volume column?

Series and volume are real bibliographic information, but many records do not have them. A mostly empty default column makes the table harder to scan. Series and volume remain available in the record, detail view, sorting, and filtering logic; they are not forced into the primary row.

### Filters are interaction, not decoration

Filters remain available through the catalogue disclosure. They are not a default toolbar control, including on desktop. This keeps the initial view quiet while preserving the ability to narrow a large collection.

### Narrow screens

At phone widths:

- Shelf/location is hidden from the row because it is secondary and often long.
- Author moves beneath the title.
- Year and genre remain visible.
- The layout avoids horizontal scrolling and preserves readable text.

The responsive harness exercises widths from 320px through 1180px. That is evidence about layout, not a substitute for testing a physical phone.

## 3. Covers: a small editorial language

The cover system is a deterministic presentation layer over the same book record. A book does not need a remote image service to have a cover.

### Fixed typography and placement

The cover keeps the approved editorial layout:

- Serif title, bottom-left, with a bounded line clamp.
- Uppercase author beneath the title.
- Monospace year in the top-right corner.
- A thin accent rule and quiet, flat colour treatment.

The title uses Georgia with Times New Roman as a fallback. The author uses the interface sans stack; the year uses the interface monospace stack. The year's opacity is kept high enough to remain legible on dark stock.

### Four deterministic compositions

| Motif | Visual treatment | Purpose |
| --- | --- | --- |
| Plain | Solid stock, no additional geometry | Let the typography carry the cover. |
| Two-tone | One full-width colour field in the upper composition area | A restrained two-colour cover. |
| Three-tone | Full-width field/stripe rhythms using stock, field, and accent | A university-print or NYRB-like device. |
| Printer's mark | A centered roundel, diamond, or arch | A small heraldic/editorial reference without a repeated crest or generated illustration. |

The geometry stays in the upper composition area, away from the bottom title/author block and the top-right year. The SVG is decorative and hidden from assistive technology; the book title and metadata remain real text.

### Palette family

The current muted palette pairs are:

| Stock | Text ink | Secondary field | Accent |
| --- | --- | --- | --- |
| `#d8d2c4` bone | `#202126` | `#1d3557` navy | `#a34a35` rust |
| `#1d3557` navy | `#f1eee6` cream | `#d8d2c4` bone | `#b34a3c` red |
| `#b7c8bd` sage | `#17251f` forest | `#e5e0d5` paper | `#9b4b3c` terracotta |
| `#d9c9b8` sand | `#2a211d` | `#315b6b` slate | `#a34a35` rust |
| `#c7c2d4` lavender | `#25212e` plum | `#1d3557` navy | `#8b4c3c` oxblood |
| `#e5e0d5` paper | `#1c1d20` charcoal | `#2f4858` slate | `#a34a35` rust |

The palette is intentionally close in value and saturation. The goal is a family of covers, not six unrelated illustrations.

### Dürer option

The optional **Dürer** cover uses an embedded crop of Albrecht Dürer's _The Four Horsemen_. It is a public-domain work from The Met:

- Object: `19.73.209`
- Image identifier: `DP816773`
- Source: <https://www.metmuseum.org/art/collection/search/336215>

The image is bundled as source data; the basic editorial cover does not depend on fetching it at runtime. Review attribution and licensing before public distribution.

## 4. Why the separation matters on Urbit

A cover is derived presentation. The authoritative record remains the work/edition/copy state in the Gall agent.

That separation gives several concrete benefits:

- **Determinism:** the same record produces the same editorial composition without a remote artwork service.
- **Replaceability:** a new theme or cover renderer does not require a new database or a new identity.
- **Privacy:** changing a cover cannot accidentally widen a shelf audience.
- **Interoperability:** another authorized client can present the same records differently.
- **Persistence:** the library remains useful if the original frontend is replaced.

The same principle applies to notes and shelves. A note is not made public because it appears in a pretty card, and a physical location is not included in a public shelf snapshot merely because the frontend can display it.

## 5. Interaction and accessibility

The current interface uses quiet, transparent controls rather than boxed dashboard chrome. The regression harness checks, among other things:

- No horizontal overflow at the tested widths.
- Touch targets of at least 44px in the narrow layouts.
- Visible navigation labels at compact sizes.
- Separate editorial and Dürer cover modes.
- Catalogue column behavior and the absence of a default Filters control.
- Private picks not leaking between share-list choices in the fixture.

These are useful regression checks, not a complete accessibility audit. Keyboard behavior, screen readers, camera/share sheets, and physical touch still need owner testing.

### Adding a book: one step at a time

The first version put every control on one page: scan, look up, fill empty fields, add to pile, review, save. Each worked, and the owner still could not tell which came next. The flow is now:

```text
Scan -> book card -> Add to library -> scan the next one, or choose a shelf
```

- **One step on screen.** `showStep()` derives the step from what is happening: `start`, `find`, `edit`, `book` or `done`. Nothing else shows or hides a step.
- **One leading action per step,** in the accent colour. On a phone it stays at the bottom, in the same place for Add and for Next.
- **The app does what it can work out.** A scanned ISBN is looked up at once, a book already in the library is recognized, and the button says what it will do: *Add to library*, *Add another copy*, *Add this edition*.
- **Ask only when the answer matters.** A matching title with a different ISBN needs a choice. Missing details do not.
- **Show what is known.** The card leaves out empty fields rather than listing them as unknown.
- **Nothing is lost.** Closing partway keeps the book under *Waiting to be added*, and a dropped connection never sends it twice.

### Text never disappears into its own box

Buttons used to turn solid pale when pressed. A phone keeps the hover style after a tap, so a later colour rule could leave pale text on a pale block. Controls now change colour or gain a rule, and never become a filled block. `tests/desk.mjs` refuses a stylesheet that pairs an ink or accent fill with paper-coloured text.

### Two pictures, two jobs

The Isle of Babel is the Landscape tile. A home screen draws icons at about 48 pixels, sometimes in one colour, where the painting becomes a blur. The phone uses the launcher hexagon instead.

## 6. What is vision rather than current fact

The longer-term Libirl vision includes richer commonplace records, interoperable agent consumers, distributed reading communities, and portable migration tools. Those are design directions, not claims that every integration is installed or verified.

In particular:

- Do not claim that a future app can read private records without authorization.
- Do not claim that revocation recalls copies already delivered.
- Do not claim that a ship being reachable proves the agent or page is healthy.
- Do not claim that a fixture test proves physical-phone or real-ship behavior.

## 7. Design review artifacts

The owner-review screenshots and QR images are intentionally kept outside the repository. They can contain fixture identities, private routes, or local paths. Publish only privacy-reviewed artifacts.
