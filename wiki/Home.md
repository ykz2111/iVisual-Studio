# iVisualStudio wiki

![Illustration of the iVisualStudio native editor and its thumb keyboard on an iPhone](assets/wiki-cover.jpg)

A native iOS 18 workspace for code, Git and remote development — Visual Studio
Code, GitHub Codespaces, OpenVSCode Server, JetBrains Gateway and SSH dev
containers, re-engineered for one-handed touch on iPhone and iPad.
Groove Labs // YkZ21.

This wiki is the reader's view of the project. The build plan
(`docs/IOS-PORT-PLAN.md`) stays the source of truth for **what gets built**; the
design plan (`docs/DESIGN-PLAN.md`) stays the source of truth for **what it looks
and measures like**. When a page here disagrees with either, the plan wins and
the page is the bug.

## Start here

| Page | The question it answers |
|---|---|
| [Getting started](Getting-Started) | How do I open, build and run it — and what do I touch first? |
| [Architecture](Architecture) | How is it built, and why one protocol with four transports? |
| [Workspaces](Workspaces) | What works natively, what is gated, what opens in WebKit? |
| [Editor](Editor) | Where do the keys live, and how does typing work on a phone? |
| [Design system](Design-System) | Which tokens, measurements, type and motion are allowed? |
| [Build and release](Build-and-Release) | What does CI check, and what blocks a submission? |
| [Changelog](Changelog) | What changed in the latest development snapshot? |
| [Roadmap](Roadmap) | Which phase is finished, and what is the gate out of it? |
| [Contributing](Contributing) | What are the house rules, and how is this wiki published? |

## The shape of the product

```mermaid
flowchart LR
  U["A thumb on a phone"] --> E["Native editor"]
  E --> P["WorkspaceProvider"]
  P --> L["Local folder"]
  P --> G["GitHub REST Git"]
  P --> S["SSH host"]
  P --> C["Codespaces mirror"]
  P --> W["WebKit: Web IDE, OpenVSCode"]
```

One protocol, four transports. The editor never knows where bytes came from, and
that is the single design decision that lets a provider be added without
rewriting a screen.

## What ships natively today

| Surface | State |
|---|---|
| Native editor, find and replace, crash-recovery drafts | Native, default surface |
| GitHub clone, pull, diff, commit, push over the REST Git Data API | Native, text files only |
| SSH workspace mirror, diff, push-back, terminal, tasks, port preview | Native, host key verified on first contact |
| Codespaces discovery, lifecycle controls, local mirror | Native; execution opens the Codespace Web IDE |
| GitLab Web IDE, OpenVSCode Server, VS Code for the Web | Browser fallback in WebKit, opt-in |
| Native GitLab OAuth and API | Gated off: `BetaScope.nativeGitLabEnabled` |
| lpBOT assist and language-server tools | Gated off: `BetaScope.aiAndLanguageEnabled` |

## What this is not

- Not a web wrapper. The editor is a native text view and the default surface;
  remote VS Code is reachable only through the Advanced toggle.
- Not a thin client. Nothing is pixel-streamed, and no compiler or interpreter
  runs on the device — the terminal is a client for a shell that runs on your
  server.
- Not a desktop IDE in a phone frame: one idea per screen, and every control in
  the bottom 35 % where a thumb already is.

## Repository

- GitHub: <https://github.com/ykz2111/iVisualStudio>
- GitLab: <https://gitlab.com/groove-labs-group/iVisual-Studio>
- Website and playgrounds: <https://ykz2111.github.io/iVisualStudio/>
- Source: `ios/iDE/`, tests: `ios/Tests/`, web suite: `brand/`, plans: `docs/`
