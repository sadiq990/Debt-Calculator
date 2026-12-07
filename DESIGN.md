# Design — "Ledger Ink"
- **Identity:** a modern take on the paper credit book: warm paper surfaces, deep ink navy, numbers as the hero (large, tabular). Calm, trustworthy, no fintech neon.
- **Palette light:** bg #F7F4EE (paper) · surface #FFFFFF · ink/primary #1D3557 · text #1A1D21 · muted #6B7078 · divider #E6E1D8 · owes #C8312B · settled #1F7A4D · accent (Remind) #25A06A
- **Palette dark:** bg #111315 · surface #1A1D21 · primary #8FB3E8 · text #F2F0EC · muted #9AA0A8 · divider #2A2E34 · owes #FF7A70 · settled #5CCB8F
- **Fonts (bundled, OFL):** Bricolage Grotesque (headings, balance numbers) + Inter (body, tabular figures `tnum`).
- **Tokens:** spacing 4/8/12/16/24/32 · radius 10 (fields) / 16 (cards) / 28 (sheets) · elevation: none — hairline borders + one soft shadow for the summary card · motion 150 ms (tap), 250 ms (sheet), easeOutCubic.
- **Icons:** Cupertino icons, 1.5 px line feel.
- **HIG notes:** CupertinoNavigationBar large titles; sheets for add/edit; haptic light on save, medium on delete; 44 pt min targets; Dynamic Type up to ~1.6×; red/green always paired with sign + label (not colour alone). Liquid Glass: native only in SwiftUI/UIKit — Flutter cannot render it faithfully; use subtle blur on the nav bar only (BackdropFilter), no fakes.
