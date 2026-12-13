# Design system

Every value here is a token from `brand/tokens.css` and its DTCG mirror
`brand/design-tokens.json`, surfaced in Swift through `ios/iDE/IDETheme.swift`.
No page in this wiki, and no screen in the app, invents a hex.

## The one grid

Six columns of 48 pt with 8 pt gaps and 12 pt gutters — `6×48 + 5×8 = 328 pt`
inside `402 − 24 = 378 pt` of usable width on iPhone 16 Pro. Seven columns
would need 384 pt and break the gap rule, so six is the maximum, and it makes
the mode ring and every sheet footer the same rhythm.

```text
 ┌─ 12 ─┬─48─┬-8-┬─48─┬-8-┬─48─┬-8-┬─48─┬-8-┬─48─┬-8-┬─48─┬─ 12 ─┐
 │      │    │   │    │   │    │   │    │   │    │   │    │      │  = 378 pt
 └──────┴────┴───┴────┴───┴────┴───┴────┴───┴────┴───┴────┴──────┘
                 key row: 5×48 + 72 + 5×8 = 352 pt, RUN on the right
```

| Block | pt | Token |
|---|---|---|
| Top safe area | 59 | `--ide-safe-top-island` |
| Document strip | 44 | `--ide-hit-min-ios` |
| Editor viewport, keyboard down | 673 | 874 − 59 − 44 − 64 − 34 |
| Editor viewport, keyboard up | 371 | 874 − 59 − 44 − 64 − 336 |
| Bottom block | 64 | 8 + 48 + 8 |
| Home indicator | 34 | `--ide-safe-bottom-home` |

## Palette and roles

| Token | Hex | Role | Limit |
|---|---|---|---|
| `--ide-bg-oled-true` | `#000000` | Editor and terminal canvas only | Full-bleed; never a card, bar or chrome |
| `--ide-bg-canvas` | `#05080E` | Navigation, list backgrounds | The app's base |
| `--ide-bg-chassis` | `#0A0F18` | Secondary panels, gutters | Behind the active bar |
| `--ide-bg-elevated` | `#111926` | Sheets, cards, key caps | Elevation only |
| `--ide-bg-thumb-bar` | `#131E2E` | The bar container, a pressed key | Never a screen background |
| `--ide-ink-primary` | `#F4F9FD` | All body text and code | 18.8:1 on canvas |
| `--ide-ink-secondary` | `#9BB0C5` | Paths, latency, line numbers | 8.9:1 — information, not decoration |
| `--ide-ink-muted` | `#64748B` | Placeholders, disabled glyphs | 4.2:1 — decorative only, never body copy |

Pure black is the one deliberate exception: it survives in exactly one job, the
full-bleed text surface you stare at for an hour, where it means zero OLED smear.
Chrome never sits on it.

## Signals: azure owns state, emerald owns action

| Token | Hex | Role |
|---|---|---|
| `--ide-signal-azure` | `#38BDF8` | Selection, focus, active tab, active page dot (≤ 14 % of a surface) |
| `--ide-signal-cyan` | `#14F1D9` | Liveness: connection OK, caret (marks and 2 pt strokes) |
| `--ide-signal-emerald` | `#34D399` | The action colour: RUN, Connect, commit, diff add, success |
| `--ide-signal-coral` | `#FC6D26` | Destructive and failure: diff remove, offline, confirm |
| `--ide-signal-amber` | `#FBBF24` | Unsaved, reconnecting, warnings, host-key prompt |
| `--ide-signal-violet` | `#A855F7` | lpBOT marker, keyword syntax (marks and 1 pt outlines) |
| `--ide-signal-vscode` | `#007ACC` | "This came from VS Code" rules and badges (4.4:1 — rules and 17 pt+ only) |

A primary button is never azure and a focus ring is never emerald. If a screen
uses four signals, two of them are lying.

## Type

SF Pro for chrome, SF Mono for code, JetBrains Mono on HTML and marketing
surfaces (OFL, bundled). Serif is banned; `Inter` is banned. Mono is never bold,
and every numeral in the product is mono.

| Size | Token | Used for |
|---|---|---|
| 34 pt | `--ide-type-large-title` | Screen headers, one line only |
| 28 pt | `--ide-type-title-1` | Titles inside sheets |
| 22 pt | `--ide-type-title-2` | Sheet titles, device-flow code |
| 17 pt | `--ide-type-headline` | Primary buttons, row titles (semibold) |
| 17 pt | `--ide-type-body` | Settings rows, an lpBOT proposal |
| 13.5 pt | `--ide-type-code` | Editor, terminal, filenames, ports |
| 12 pt | `--ide-type-caption` | Paths, latency, line numbers, badges |

Hierarchy comes from weight and ink, not from size jumps: 17 semibold over 12
mono is a complete hierarchy.

## Motion and haptics

| Event | Motion | Haptic |
|---|---|---|
| Key tap | 96 % scale, 80 ms | `.light` |
| Mode switch | Cross-fade 120 ms, no slide | none |
| Sheet | Native, `.medium` detent | none |
| Command or task run | None — text state change | `.medium` |
| Success | Emerald dot, 600 ms | `.success` |
| Failure | Coral banner in 120 ms | `.error` |
| Reconnect | Banner text updates only | none |

Nothing pulses, shimmers, floats or types on a loop: the connection pill updates
its text at most every 5 s, and the caret blinks at 1 Hz only while idle.
Reduce Motion makes every scale and fade instant, and haptics have an off switch
in Settings.

## Banned

Gradients (including violet-to-blue neon), any purple glow or gradient text,
tinted near-black standing in for obsidian, warm and cool grey in one screen,
serif, `Inter`, bold mono, monocase eyebrow labels, emoji, circular spinners,
pulsing status dots, centred heroes, three equal cards in a row, text over
imagery, a floating action button, a tab bar, a top toolbar beyond the 44 pt
strip, cards around code, and illustration of any kind. The brand is a mark, a
wordmark and mono type — an empty state is three lines of copy and one 48 pt
button.

## Zero drift

`brand/tokens.css` and `brand/design-tokens.json` are the same set of values in
two formats. An alias adopted from `docs/DESIGN-PLAN.md` §7 lands in both files
in the same commit, and the app reads them through `IDETheme.swift` rather than
its own constants.
