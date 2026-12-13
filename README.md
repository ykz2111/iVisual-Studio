<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./brand/repo-banner-dark.svg" />
    <source media="(prefers-color-scheme: light)" srcset="./brand/repo-banner-light.svg" />
    <img alt="iVisualStudio — Pocket VS Code, GitHub Codespaces & Cloud IDE for iOS" src="./repo-banner.png" width="100%" />
  </picture>

  <br />

  <p>
    <a href="https://ykz2111.github.io/iVisualStudio/"><strong>Website (GitHub)</strong></a> ·
    <a href="https://groovelabzzz.gitlab.io/iVisual-Studio/"><strong>Website (GitLab)</strong></a> ·
    <a href="https://ykz2111.github.io/iVisualStudio/ide-mobile-studio.html">Try the interactive studio</a> ·
    <a href="./docs/IOS-PORT-PLAN.md">Read the iOS roadmap</a>
  </p>
  <a href="https://github.com/ykz2111/iVisualStudio/actions/workflows/pages.yml"><img src="https://github.com/ykz2111/iVisualStudio/actions/workflows/pages.yml/badge.svg?branch=main" alt="GitHub Pages deployment" /></a>
  <a href="https://gitlab.com/groovelabzzz/iVisual-Studio/-/pipelines"><img src="https://gitlab.com/groovelabzzz/iVisual-Studio/badges/main/pipeline.svg" alt="GitLab Pages pipeline status" /></a>
  <p>A native workspace for code, Git, and remote development on iPhone and iPad.</p>

  <img src="./brand/buttons/codespaces.svg" alt="GitHub Codespaces" height="26" />
  <img src="./brand/buttons/gitlab-ide.svg" alt="GitLab Web IDE" height="26" />
  <img src="./brand/buttons/openvscode-server.svg" alt="OpenVSCode Server" height="26" />
  <img src="./brand/buttons/ssh-devcontainers.svg" alt="SSH hosts including dev containers" height="26" />
  <img src="./brand/buttons/visual-studio.svg" alt="Visual Studio (desktop only)" height="26" />
  <p><a href="./brand/buttons/playground.html">Edit and export the buttons</a> · Original glyphs, not provider logos. Not affiliated with or endorsed by these providers.</p>
  <p>GITLAB is a trademark of GitLab Inc. in the United States and other countries and regions. Microsoft and Visual Studio are trademarks of the Microsoft group of companies.</p>
</div>

---

# iVisualStudio

**Visual Studio Code, GitHub Codespaces, OpenVSCode Server & SSH DevContainers — re-engineered for one-handed iOS touch.**

Built under **Groove Labs // YkZ21**. One repository, two configured remotes:

- `gitlab` (GitLab): https://gitlab.com/groovelabzzz/iVisual-Studio
- `origin` (GitHub): https://github.com/ykz2111/iVisualStudio

Taking over the project? Start with the [maintainer handoff](./HANDOFF.md).

---

## Interactive Playground & Brand Studio

### Groove Labs / ykz21 identity studio

[Open the standalone Groove Labs studio](./groove-labs-brand-studio.html). This separate adaptation of the asset playground leaves both original studios intact. It creates logos, wordmarks, banners, avatars, app icons, favicons, seeded geometric sigils, phone/desktop wallpapers, signatures, business cards, stickers and brand boards.

Choose a format, edit the shared company/owner identity, then customize its mark, palette, composition and dimensions. SVG and PNG exports use the same artwork as the preview. PNG export shows its exact pixel dimensions and limits rasterization to 16 million pixels; SVG remains resolution-independent. Text stays editable SVG text and uses system font fallbacks, not embedded fonts. Business cards are digital RGB artwork, not a CMYK/bleed-ready print file; signatures are visual marks, not cryptographic signatures.

Edits autosave separately from the original studios in this browser. Save/load a project JSON file to back up or transfer them. This is a local procedural design tool, not an AI-image service, and needs no accounts, keys or external runtime libraries. All three hosts—FreeMilk, GitHub Pages and GitLab Pages—open [Surface Kit](./brand/studio/surface-kit.html). The suite menu connects all editors, including [SVG Bones](./brand/studio/svg-bones.html). BASE-2 optical micro anchors the web identity; native iOS assets are unchanged. The earlier homepage stays at `/home.html`, and Forge 2 at `/forge.html`.

[![Open the product site](./brand/og-image.png)](https://ykz2111.github.io/iVisualStudio/)

Visit the [GitHub Pages site](https://ykz2111.github.io/iVisualStudio/) or the [GitLab Pages mirror](https://groovelabzzz.gitlab.io/iVisual-Studio/), [open the interactive design studio](https://ykz2111.github.io/iVisualStudio/ide-mobile-studio.html), or [edit the connection buttons](./brand/buttons/playground.html).

Use the [interactive studio](https://ykz2111.github.io/iVisualStudio/ide-mobile-studio.html) in any browser to:
1. **Play with the Live iPhone 16 Pro Pocket VS Code Simulator**:
   - Tap the **Dynamic Island Tunnel Pill** (demo label `codespace-main · 14ms`, not a measurement; prototype only — platform/timing switches here do not run in the native app) to switch between GitHub Codespaces, OpenVSCode Server, and SSH DevContainers mock surfaces.
   - Tap the **48pt Ergonomic Thumb-Zone Coding Bar** (`{ }`, `=>`, `⌘P`, `RUN ▶`, `lpBOT`, `3000`, `GIT`, `SSH`) to insert snippets, open the iOS Bottom-Sheet Command Palette, run builds in the pull-up terminal sheet, or invoke `lpBOT` AI refactoring.
   - Toggle the **Fitts' Law Thumb-Zone Heatmap (`H`)** and test **OLED True-Black (`#000000`)**, **Machined Obsidian (`#05080E`)**, **VS Code Dark+**, and **Outdoor Sunlight High-Contrast** themes.
2. **Customize & Export the iVisualStudio & `lpBOT` Icon Suite**:
   - Switch between 8 structural icon variants (4 shipped + 4 new), tweak colors/tilt/squircle radius, inspect the `16×16` 8× pixel loupe, and export SVGs or PNGs (`1024px`, `512px`, `180px`, `1200×630` OG, `1280×360` Repo Banner).

---

## Native iOS app (`./ios/`)

A SwiftUI shell with a native editor. The [iOS roadmap](./docs/IOS-PORT-PLAN.md)
records the remaining device, provider, and release gates.

```sh
open ios/iDE.xcodeproj    # Xcode 26+, iOS 18+
```

| Surface | What it does |
|---|---|
| Workspaces | Sample project, imported folders (security-scoped bookmarks), GitHub clones, and SSH workspaces. Sample edits are saved on the device in an overlay — the bundled originals never change — so an edit is still there after you quit and reopen the app. Unsaved work is kept as a recovery draft until you save or discard it. |
| Editor | Native `UITextView` editing, line numbers, indent engine, find & replace with regex, autosave with a 0.9 s debounce, and a warning if a file changed outside the editor so your draft is not silently overwritten. |
| Thumb bar | 48 pt cursor cluster, brackets, symbols page, undo/redo, above the keyboard |
| GitHub | **Clone a public repository without signing in.** Signed in, you can also list your repositories (public, private, or internal, with archived ones marked), open the repository's default branch, pull changes without overwriting local edits, see a unified diff, and commit through GitHub's blobs → tree → commit → ref API. Branch updates are never forced. Repository administration — creating, forking, settings, Issues, and pull requests — opens on GitHub in your browser; the app does not pretend to do it itself. |
| SSH | `swift-nio-ssh` with a mirrored tree and per-file push-back, terminal sheet, task runner, and port list. On first contact you check the fingerprint the host actually presents and choose **Trust fingerprint** before any credential is sent; if the host key later changes you must explicitly choose **Trust new fingerprint**. There is no preset fingerprint to match. |
| Connections | The signature pill: host · protocol · live round trip, text only, no pulsing |

Credentials live in the Keychain. No code executes on device by design (build
plan §5); SSH runs natively against your host — its shell and tasks execute
there over SSH — and Codespaces code runs in its Web IDE, never on the phone.

Sign-in needs no setup: the project's public GitHub OAuth Client ID is already
filled in (registering your own GitHub OAuth App and entering a different ID
are both optional). GitHub REST Git requests `repo` and `offline_access`;
Codespaces requests `codespace` and `offline_access`, stored separately; the
callback URL is unused by device flow — any HTTPS address works. Tapping Sign
in copies the verification code, opens `github.com/login/device` in a secure
browser sheet, and completes when you approve there. You do **not** need to
sign in just to clone a public repository: choose **Connect → Clone or connect
over SSH → Public**, enter `owner/repository`, then tap **Clone or open
repository**. Pulling and pushing do need sign-in. The app validates the
identity with `/user` before saving each credential and refreshes tokens where
refresh tokens are issued. If you already have a GitHub or Codespaces token
saved in the Keychain from an earlier build, it keeps working until you sign
in with OAuth — you do not have to re-enter anything. The external browser may
already know your account, but its cookies cannot be imported; the Web IDE
reuses only this app's own WebKit cookie store. There is no native GitLab
sign-in in this beta: a stored GitLab credential from an earlier build is
neither refreshed nor used, and its controls stay hidden. GitLab itself still
opens through its Web IDE link.

---

## Mobile UX & UI Design System (`@mobile-design` + `@ui-design-system`)

| Principle | Desktop VS Code Problem on Phone | iVisualStudio iOS Solution |
|---|---|---|
| **Fitts' Law & Thumb Zone** | Menu bar, file tabs, and activity bar sit in the top-left stretch zone with `<28px` targets. | **48pt × 46pt (`≥8pt` gap) Thumb-Zone Coding Bar** + pull-up **Terminal & `⌘P` Bottom Sheets** in the bottom 35% arc. |
| **OLED Battery & Outdoor Legibility** | Washed-out gray themes drain OLED power and fail in sunlight. | **OLED True-Black (`#000000`)** & **Machined Obsidian (`#05080E`)** surfaces + contrast-checked syntax tokens (per-token ratios in `docs/DESIGN-PLAN.md` §7) and an outdoor sunlight mode. |
| **iOS HIG & Safe Areas** | Web wrappers clip under the Dynamic Island and Home Indicator. | **Dynamic Island** becomes the live SSH/Codespace latency pill; **SF Pro / SF Mono Dynamic Type** (`11pt`–`34pt`) + native haptic feedback (`.light`, `.medium`, `.success`). |

---

## Complete Brand, Xcode & Workspace Asset Pack (`./brand/`)

See [`./brand/README.md`](./brand/README.md) for the full inventory:
- **Xcode `AppIcon.appiconset`**: `./brand/ios/AppIcon.appiconset/` (`1024`, `180`, `167`, `152`, `120`, `87`, `80`, `60`, `58`, `40` opaque 24-bit RGB PNGs + `Contents.json`).
- **Master & Micro Vectors**: `ide-icon.svg`, `ide-icon-micro.svg`, `ide-icon-mono.svg`, `ide-wordmark-{dark,light,compact}.svg`.
- **Announcements & Social**: `og-image.png` (`1200×630`), `social-announcement-square.png` (`1080×1080`), `repo-banner.png` (`1280×360`).
- **Workspace & iPhone OLED Wallpapers**: `backgrounds/ide-workspace-bg-4k.png` (`3840×2160`), `ide-workspace-bg-fhd.png` (`1920×1080`), and `ide-ios-wallpaper.png` (`1179×2556`).
- **Design Tokens**: `brand/tokens.css` & `brand/design-tokens.json` (W3C DTCG format).

---

## Current Implementation Status (Source Review)

The iVisualStudio SwiftUI application targets iOS 18 on iPhone and iPad and uses Swift 5 language mode. The Xcode project resolves SwiftNIO, swift-nio-ssh, swift-crypto, and SwiftTerm from its package lock.

### Implemented native app

- **Workspace library:** bundled sample project, imported folders, GitHub repositories, and SSH workspaces. Remote workspaces can be archived and restored with their local mirrors; opening a repository you already mirror reuses that mirror instead of downloading over your local edits.
- **Share into a workspace:** sharing a small UTF-8 text file queues it in the app inbox; a file that is not UTF-8 text or is over 400 KB is refused at share time and never enters the inbox. Open Shared Files in the app and choose a destination folder or connected workspace (the sample is not a destination). If an entry already sitting in the inbox turns out damaged, it is shown as unreadable with **Retry** and **Discard inbox copy**, while the valid files beside it stay importable. Import never overwrites: if the name already exists in that workspace, choose another destination or rename the file and share it again.
- **Code editor:** native `UITextView` with syntax colouring, line numbers, find and replace, jump to line, save shortcuts, and a 48 pt coding bar. A saved sample edit is stored on the device and survives quitting and reopening the app, while the bundled originals stay unchanged. Leaving the editor normally — switching away, backgrounding the app, or closing the file — flushes the save; if that write is interrupted or fails, your work is kept as a recovery draft and the editor says so. If the file then changes outside the editor, you are warned and your draft is kept rather than silently replaced. The iPad file list can open an editor in a side pane. Export to Files writes a snapshot of the editor contents.
- **GitHub — signed out:** you can clone any public repository without signing in (**Connect → Clone or connect over SSH → Public**, then **Clone or open repository**) and read it in the editor. No authorization is sent. GitHub rate-limits unsigned requests; if you hit the limit, sign in. Pulling and pushing always need sign-in.
- **GitHub — signed in:** OAuth device sign-in stores access/refresh credentials in the Keychain, separately for REST Git and for Codespaces. The app distinguishes signed-out, loading, error (with Retry), empty, and loaded repository lists; each repository shows its real visibility, default branch, and archived state. Opening one clones its default branch, or reopens your existing mirror untouched. Pull reports files that changed both here and upstream instead of overwriting either. Diffs are unified, and commits go through GitHub's REST Git Data API with non-forced branch updates — a rejected update asks you to pull and retry. Existing Keychain-held legacy tokens remain usable until replaced by OAuth. Administration is not simulated: **New repository on GitHub**, **View repository**, **Fork repository**, **Repository settings**, **Issues on GitHub**, and **Pull requests on GitHub** are plain links to github.com that use your browser sign-in.
- **SSH transport:** SwiftNIO SSH supports password authentication and unencrypted OpenSSH Ed25519 private keys. On first contact the app shows the SHA-256 fingerprint of the key the selected host actually presents and asks you to verify it with the server operator before sending any credential; a changed key is rejected until you explicitly trust the new fingerprint. Workspace files are mirrored through remote shell commands and base64; SSH Git status is read-only, while local changes are sent only by an explicit sync or commit action.
- **Remote terminal and tasks:** the Shell tab opens a native SSH PTY in SwiftTerm — the shell itself runs on your SSH host over SSH, not in a web page — with resize and interrupt support. The Tasks tab streams cancellable remote commands over that same connection, loads named tasks from `.ide/tasks.json` or `.vscode/tasks.json`, and can show task status in a Live Activity.
- **SSH port preview:** Ports can open an HTTP preview for a selected service on the SSH host's loopback interface. The temporary listener binds to this device's loopback interface and closes with the preview or SSH session.
- **Codespaces discovery and Web IDE access:** sign-in needs no setup — the project's public GitHub OAuth Client ID is already filled in (you may register your own app and enter a different ID, but need not). Sign-in opens the verification page in a browser sheet with the code pre-copied; complete verification at GitHub to list the signed-in account's Codespaces. This credential is stored separately from REST Git. Opening a Codespace does **not** clone it automatically: choose **Mirror Repo Natively** (approving REST Git access if asked) to pull its files into the native editor, and use **Open Browser Web IDE** for the Codespace's own editor and terminal in the in-app Web IDE — that, not the mirror, is where Codespaces code executes. The Web IDE uses its own in-app WebKit browser session (persisted between visits, erased by Erase stored credentials); neither Safari cookies nor OAuth tokens are imported into it. Custom remote URLs remain configurable in Settings.
- **App setup, privacy, and erasing credentials:** onboarding, system/light/dark appearance, and a privacy manifest. **Erase stored credentials** first asks you to confirm, and **Cancel** leaves everything untouched. Confirming signs you out of providers and web sessions, removes saved SSH host trust, clears the model key, and closes SSH sessions — while your workspace files stay on the device. If any part cannot be erased, the app says so and asks you to try again instead of reporting success.

### Current boundaries and important constraints

- GitHub REST Git requires OAuth `repo` scope once you sign in (the GitHub OAuth App must have device flow enabled); cloning a public repository works signed out, and pull/push refuse to run without sign-in. Codespaces device-flow sign-in covers discovery, lifecycle controls and the local mirror; execution happens in the Web IDE. There is no native GitLab sign-in in this beta (gated off, controls hidden, any stored GitLab credential unused); GitLab Web IDE opens in the browser. Native Codespaces terminal/tasks and any GitLab Git transport remain unsupported; Safari or another app's cookies cannot be imported.
- Beta scope is set in one place, `ios/iDE/IDESettings.swift` (`BetaScope`). Off for the beta: lpBOT, the language server, and native GitLab sign-in — none of them is presented as available. The labels for each capability are in [`docs/APP-REVIEW-NOTES.md`](./docs/APP-REVIEW-NOTES.md#capability-labels-for-this-beta).
- GitHub and SSH workspaces mirror text, not a complete repository/filesystem. GitHub clone/pull skips symlinks and blobs over 400 KB and only keeps readable UTF-8 text. SSH discovery is capped at 2,500 files under 400 KB and filters to recognized text paths. The local browser and Quick Open also cap enumeration.
- Git and SSH check tracked paths directly before reporting a local deletion. A skipped directory, scan limit, or unreadable file does not count as a deletion.
- SSH push-back uses remote shell commands and verifies the host's file digest before changing tracked content. Selected-path commits preserve unrelated staging, and a failed push can be retried from the Git screen.
- The local-folder workspace path does not expose Git actions in the app; Git UI is available for GitHub and SSH workspaces.
- Syntax colouring is a lightweight token/regex pass, not Tree-sitter or a language-aware parser. The editor is not Runestone-based.
- The [macOS CI workflow](./.github/workflows/ios.yml) builds the app target for a generic iOS device and runs the seven [SwiftPM suites](./ios/Package.swift) against controlled transports and temporary workspaces. Device editing, live GitHub and SSH round trips, and signed distribution are separate acceptance gates.

### Repository state and source of truth

The single live HTML studio, `ide-mobile-studio.html`, is an interactive design/playground prototype separate from the native SwiftUI implementation. The previous v1 is preserved at `archive/ide-mobile-studio-v1-2026-11-30.html`, not as a second entrypoint. `docs/IOS-PORT-PLAN.md` and `docs/DESIGN-PLAN.md` describe intended scope and acceptance gates, so planned items should not be read as implemented unless listed above.

For implementation details, see [`docs/IOS-PORT-PLAN.md`](./docs/IOS-PORT-PLAN.md), [`docs/DESIGN-PLAN.md`](./docs/DESIGN-PLAN.md), and the [`ios/iDE/`](./ios/iDE/) source directory. App Review notes are in [`docs/APP-REVIEW-NOTES.md`](./docs/APP-REVIEW-NOTES.md).


<## Website

The repository publishes the same static playground suite to FreeMilk, GitHub Pages ([workflow](.github/workflows/pages.yml)) and GitLab Pages ([`.gitlab-ci.yml`](.gitlab-ci.yml)). The landing route `/` opens [Surface Kit](./brand/studio/surface-kit.html); `/forge.html` and `/home.html` remain available. Node 24, pinned build-time Sharp and the existing Playwright test dependency produce and check the artifact. No runtime framework or backend is added.

```sh
npm install
npm run build
python3 -m http.server 8000 --directory dist
```

Open `http://localhost:8000` to preview. The build uses Python's standard library and reads `SITE_URL` (GitHub Actions) or `CI_PAGES_URL` (GitLab CI) for the canonical URL and social preview metadata.
