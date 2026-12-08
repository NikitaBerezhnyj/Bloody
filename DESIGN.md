# Design System: Bloody

Bloody follows the [Kolo design system](https://github.com/NikitaBerezhnyj/kolo-core/blob/main/DESIGN.md). Theme, header, bottom action, states and settings come from `kolo_app`; read that document before adding or changing UI. Only the differences are listed here.

## Accent

Seed `#E53935` (`BloodyApp.seed`).

## Domain colors

None.

## Own components

- Home banner: the countdown to the next donation, then a page with an encouragement. Its height follows the text size and long text scrolls.
- Donation wizard: a progress bar, then picker tiles, selection cards and a confirmation of tappable rows. Back and next sit side by side; next is the wider one.
- Detail rows: icon, label and value, inside a `KoloSection`.
- Achievements: round tiles with the level inside, three in a row, two with large text.
- Share card: an 800 × 800 image, always in the light theme, with its own type sizes.
