# Editor and thumb bar

The editor is the product. Everything else is chrome charged against code rows,
so nothing sits above the code while you type.

```text
┌──────────────────────────────────────────┐
│ 59   island / connection pill            │  text only, no pulse
├──────────────────────────────────────────┤
│ ‹   RunestoneView.swift •      ⌄    ⋯    │  44  one row, never grows
├──────────────────────────────────────────┤
│ 12 │ func makeEditor() {                 │
│ 13 │   let view = EditorView()           │  673 reading / 371 typing
│ 14 │   view.theme = .iDEObsidian         │  true black, gutter 24
├──────────────────────────────────────────┤
│ [←][→][↕][Tab][⌫]        [ RUN ▶ ]       │  64  the only filled key
│            ●○○                           │  dots in the 8 pt inset
├──────────────────────────────────────────┤
│                ▁▁▁▁▁▁ home               │  34
└──────────────────────────────────────────┘
```

Thirty lines are visible when you read and sixteen when you type — that
arithmetic is why the bottom block is one 64 pt row and why the document strip
never grows a second row.

## The bottom block is a two-state machine

Focused text surface → **key row**. No focus → **mode ring**. Never both.

| Face | Slots | Destination |
|---|---|---|
| Key row | `←` `→` `↕` `Tab` `⌫` + `RUN ▶` | Insert a character, move the caret, run |
| Mode ring | ▤ ⟨⟩ ▷_ ⑂ ⋯ ▶ | Files, Editor, Terminal, Git, actions, RUN |

The key row uses five 48 pt keys and one 72 pt RUN slot: `5×48 + 72 + 5×8 = 352 pt`
of 378 pt usable width. RUN is reachable while typing because edit-then-run is
the loop the app exists for.

## Key pages

| Page | Keys | Why these |
|---|---|---|
| 1 · caret | `←` `→` `↕` `Tab` `⌫` | `↕` moves a whole visual line: upper half up, lower half down |
| 2 · pairs | `{}` `()` `[]` `""` `''` | One tap inserts the pair with the caret between; long-press inserts the opening character only |
| 3 · symbols | `;` `=` `:` `#` `$` | The characters that cost the most keystrokes, three keyboard layers deep |

Page switching is a horizontal swipe on the key row, with three 4 pt dots under
the keys. Long-press the row opens a page picker — a 44 pt sheet, not a menu.

- Press: `scale 0.96`, 80 ms, then `UIImpactFeedbackGenerator(.light)`.
- Held: `←` `→` `↕` `⌫` repeat after 400 ms at 60 ms.
- Read-only file: 40 % opacity, the accessibility label still announced, no haptic.

## What the editor must get right

1. **Autocorrect, smart punctuation and smart insert/delete are off, always.**
   One smart quote in Swift and the app is unusable. So is autocapitalisation
   after a newline in a language where case is a value.
2. **Indentation is a model, not a view.** Tabs or spaces are detected per file
   and preserved; they apply on newline and on `Tab` inside a selection.
3. **The line box is fixed.** Code is 13.5 pt on 22 pt, so row counts never
   jump with Dynamic Type. Code scales only 100 / 115 / 135 %, and a line never
   exceeds 30 pt.
4. **No horizontal scroll in portrait.** Horizontal scrolling is off in portrait
   and on in landscape, which is also what lets the left-edge swipe pop a screen
   without fighting the text view.
5. **Saving is quiet.** Autosave debounces 0.9 s behind the last keystroke,
   drafts survive a crash, and a save conflict raises a 44 pt amber banner with
   Overwrite and Reload at 48 pt — never a modal.

## States the editor must show

| State | Presentation |
|---|---|
| Read-only | Blue-less gutter, key row at 40 % opacity, no haptic |
| Editing | Caret cyan, 2 pt wide, 18 pt tall; blinks at 1 Hz only while idle |
| Saving | Amber dirty dot becomes a 6 pt emerald dot for 600 ms — no spinner |
| Conflict | 44 pt amber banner between strip and text, two 48 pt actions |
| Unsaved on close | 48 pt confirmation row, consequence stated in words |

## Sheets around the editor

Quick Open (`.medium`, 44 pt rows, fuzzy match on an azure wash), Find and
Replace (two 44 pt fields, `Aa` `.*` `↺` toggles, replace-all behind a 48 pt
confirmation stating the count), Command Palette (44 pt rows, command and scope
in two columns, "Run custom…" at the bottom), and the terminal
(`.fraction(0.45)`, draggable to `.large`, 12 pt mono on an 18 pt line box).

## On iPad

The same grid survives at any width because key caps grow, not multiply
(52–56 pt on iPad, still ≥ 8 pt gaps). Files is a 320 pt sidebar, the editor is
flexible, and the terminal stays a bottom sheet rather than a third column. With
a hardware keyboard attached the key row hides and the mode ring becomes a 48 pt
bar anchored bottom-trailing, and `.keyboardShortcut` mirrors the visible bar:
`⌘P` palette, `⌘F` find, `⌘S` save, `⇧⌘P` run, `⌥⌘T` terminal.
