# Design — "Ink" (v2, modern iOS)
- **Identity:** monochrome ink + one lime highlight; numbers are the hero. Borderless surfaces, continuous (superellipse) corners, capsule buttons, frosted bottom bars. Replaces v1 "Ledger Ink" (paper + navy, bordered cards) which read as dated.
- **Palette light:** bg #F4F5F7 · surface #FFFFFF · fill #EBEDF0 · text #0B0C0E · muted #656B76 · divider #E6E8EC · ink #0B0C0E/onInk #FFFFFF · hero gradient #262A33→#0B0C0E · highlight #D4F75A · owes #D92D20 · settled #067647
- **Palette dark:** bg #000000 · surface #151518 · fill #232327 · text #F5F5F7 · muted #A1A6AF · divider #2A2A2F · ink #F5F5F7/onInk #0B0C0E · hero #2A2D36→#16171B · owes #FF7B6E · settled #43D98E
- **Avatars:** 8 soft hues hashed by customer id, squircle.
- **Fonts (bundled, OFL):** Bricolage Grotesque 600/700 (titles, amounts, tabular) + Inter 400/500/600 (UI).
- **Tokens:** spacing 4/8/12/16/24/32/48 · radius field 14 / tile 18 / card 24 / hero 30 (superellipse) · shadows: light only, 2-layer soft; dark uses 0.5 px hairline · motion press 120 ms, standard 240 ms easeOutCubic, zero under Reduce Motion.
- **Components:** Surface, GroupedList (inset hairlines), PillButton (ink primary / tinted secondary; red/green only in amounts + icons), GlassBar (blur 24), Pressable (0.97 scale, no layout shift), StatusLabel (dot + word), Avatar, capsule type toggle, tile keypad.
- **HIG notes:** 44 pt targets; status never colour-only; large titles on Home; sheets for forms. Liquid Glass: Flutter has no native material — we use honest BackdropFilter blur on bottom bars only, no fake refraction.
- **Source:** ui-ux-pro-max (Swiss minimalism rules + pro-rules checklist; its gold/purple palette was rejected as off-product).
