# Design System: Bloody

Bloody follows the [Kolo design system](https://github.com/NikitaBerezhnyj/kolo-core/blob/main/DESIGN.md). Theme, header, bottom action, states and settings come from `kolo_app`; read that document before adding or changing UI. Only the differences are listed here.

## Accent

Seed `#E53935` (`BloodyApp.seed`).

## Domain colors

None.

## Own components

- Navigation: home, journal, progress; a `NavigationBar` below 600dp, a `NavigationRail` from 600dp. Back on a tab returns to home. Tips, profile and settings are icons in the home app bar.
- First run: no welcome screen and no account; the app opens on home. While the app is empty home offers, one at a time, to restore a backup and then to add gender and birthday (`KoloOfferCard`; a decline is remembered). Without a profile the yearly limit is the lower one, 4. The profile holds gender, birthday and an optional blood type; it has no name.
- Countdown card: the one display number on home, the days to the next donation and the date it opens; a check mark and "you can donate" when it is open. Below it, two small numbers: total donations and whole blood in the last year against the limit. A skeleton stands in until the data has loaded.
- Prepare card: a tappable row to the tips, shown when 3 days or fewer are left.
- Add donation: the bottom action is always enabled; too early asks for confirmation instead of blocking, so past donations can be entered.
- Last donation: a `KoloSection` row on home that opens the donation.
- Progress: statistics and achievements behind one segmented control.
- Journal: donations grouped by year, one tappable tile each; edit lives on the details screen.
- Donation wizard: a progress bar, then picker tiles, selection cards and a confirmation of tappable rows. Back and next sit side by side; next is the wider one.
- Detail rows: icon, label and value, inside a `KoloSection`.
- Achievements: round tiles with the level inside, three in a row, two with large text.
- Share card: an 800 × 800 image, always in the light theme, with its own type sizes.
