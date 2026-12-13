# Roadmap

Six phases, each with a binary gate. Nothing advances on "looks fine", and the
one question that decides scope is: **does this make typing code on a phone
better?** If the answer is no, it waits.

```mermaid
flowchart LR
  P0["0 · De-risk the unknowns"] --> P1["1 · Read-only skeleton"]
  P1 --> P2["2 · Editor you can use"]
  P2 --> P3["3 · Round trip"]
  P3 --> P4["4 · Run it"]
  P4 --> P5["5 · Make it smart"]
  P5 --> P6["6 · App Store hardening"]
```

## Phases and gates

| Phase | Scope | Gate | Status |
|---|---|---|---|
| 0 · De-risk | Text input on iOS 18, a 48 pt accessory row at 13.5 pt, one SSH round trip | 40 characters of Swift typed without a mis-tap that needs undo | Answered with a native `UITextView` rather than Runestone |
| 1 · Read-only skeleton | Token-driven shell, workspace list, file tree, read-only viewer, in-file search, Quick Open | `brand/` browsable at 200 % Dynamic Type, no clipping, no horizontal scroll in portrait | Shipped |
| 2 · The editor | Line numbers, key row pages, indent engine, find and replace with regex, autosave with debounce, iPad pane | 10 minutes of editing, zero accidental caret jumps, zero autocorrect changes | Shipped |
| 3 · Round trip | `WorkspaceProvider`, Local and SSH providers, GitHub REST Git, connection pill, WebKit fallback | Commit and push from the thumb arc alone; every failure state reachable in two taps | GitHub and SSH shipped; live round-trip validation and native GitLab remain open |
| 4 · Run it | SwiftTerm terminal sheet, task runner, port list, haptics, Live Activity | `npm test` read and re-run without leaving the app; the accessory row is never hidden | Terminal, tasks and ports shipped; the native Codespaces transport is pending |
| 5 · Make it smart | Language server over the existing session, selection-scoped lpBOT | One-tap import fix; lpBOT never rewrites outside the selection | In source, gated off by `BetaScope` |
| 6 · App Store hardening | Privacy manifest, purpose strings, account deletion, reviewer demos, accessibility audit | A reviewer cannot call it a thin client from screenshots alone | Manifest and labels done; signed archive and device runs open |

## What is open right now

- Live GitHub, SSH and Codespaces round trips on real hosts, on a physical
  device, recorded against the gates above.
- A native Codespaces transport and its end-to-end run gate.
- Native GitLab OAuth, the GitLab API client and a GitLab workspace provider —
  owned and accepted after the beta.
- lpBOT and the language server: off until the consent and outbound-data review
  is approved.
- A Files provider that exposes workspaces directly, and iPad Stage Manager
  polish.
- Distribution: signed archive, App Group provisioning, reviewer demos.

## Risks, ranked

| Risk | Likelihood | Mitigation |
|---|---|---|
| Text input on iPhone is worse than expected | high | The phase 0 gate; the thumb bar is a product surface, not a toolbar |
| Review calls it a thin client | medium | The native editor is the default surface; the webview sits behind Advanced |
| Running code on device creeps in | medium | 2.5.2 is a hard boundary; the terminal is a client |
| Scope creep into "desktop IDE in a phone" | high | The phase gate question above, asked before every screen |
| `swift-nio-ssh` maturity for interactive shells | medium | Phase 0 validated it; the fallback is libssh2 through a thin C shim |
| Git on-device becomes a tar pit | medium | The REST provider came first; libgit2 only when branching genuinely needs it |

## Non-goals for v1

Running compilers, interpreters or a VM on device. An extension marketplace or
`.vsix` loading. Remote desktop or screen-streamed VS Code. Multi-repository
workspaces and a merge-conflict editor. A Liquid Glass reskin before the editor
works. Android, Mac Catalyst and visionOS.

## The thinnest slice

If only one thing ever ships, it is phases 1 + 2 plus a single transport: open a
repository, see the tree, open a file, move the caret to the exact character you
meant, type it, save, and see the diff. Nothing in this wiki beats that
sentence; everything else is additive.
