# iVisualStudio maintainer handoff

Start here when taking over the native app, the web playgrounds, or publishing. The [project README](README.md) is the product overview; this file is the maintainer’s starting point.

## Where things stand

The baseline for this handoff is [`fd14b0b` on `main`](https://github.com/ykz2111/iVisual-Studio/commit/fd14b0b). It restores the Playground v5 Pages build. GitHub reported all 10 checks passing, including the native app compile, the seven SwiftPM suites, browser smoke tests in Chromium, Firefox and WebKit, and Pages deployment. That verifies this commit’s GitHub jobs, not GitLab deployment, signed distribution or physical-device behaviour. The [changelog](CHANGELOG.md) is an unreleased development snapshot, not an iOS release announcement.

- **Native beta:** SwiftUI for iPhone and iPad (iOS 18+), with a `UITextView` editor, local folders, GitHub REST Git and SSH text mirrors. SSH supplies remote terminal, tasks and port previews. GitHub Codespaces discovery, lifecycle controls and the local mirror are native; execution and container files stay in the Web IDE. The app does not build or run workspace code on the device.
- **Browser fallback:** GitLab Web IDE, Codespaces Web IDE and an existing HTTPS OpenVSCode Server are explicit WebKit routes, not the default editor. Native GitLab sign-in, lpBOT and language-server tools are off in [`BetaScope`](ios/iDE/IDESettings.swift). Do not advertise JetBrains Gateway or Visual Studio as supported iOS integrations.
- **Web suite:** [Surface Kit](brand/studio/surface-kit.html) is the landing page. The editors and exports run in the browser without an account or runtime backend. [The iPhone Studio](ide-mobile-studio.html) is an interactive prototype; its provider, latency and build indicators are not live evidence for the native app.

## Find the source

| Area | Start here |
| --- | --- |
| App entry and editing | [`iDEApp.swift`](ios/iDE/iDEApp.swift), [`ContentView.swift`](ios/iDE/ContentView.swift), [`EditorTextView.swift`](ios/iDE/EditorTextView.swift) |
| Persistence and sync | [`WorkspaceStorage.swift`](ios/iDE/WorkspaceStorage.swift), [`WorkspaceSync.swift`](ios/iDE/WorkspaceSync.swift), [`ios/Tests/`](ios/Tests/) |
| Connections and trust | [`ConnectScreen.swift`](ios/iDE/ConnectScreen.swift), [`GitHubApp.swift`](ios/iDE/GitHubApp.swift), [`KeychainStore.swift`](ios/iDE/KeychainStore.swift), [`SSHConnection.swift`](ios/iDE/SSHConnection.swift), [`WebWorkspaceView.swift`](ios/iDE/WebWorkspaceView.swift) |
| Web and branding | [`brand/studio/`](brand/studio/), [`brand/studio/shared/`](brand/studio/shared/), [`site/`](site/), [`scripts/build-preview.mjs`](scripts/build-preview.mjs) |
| Plans and design | [iOS roadmap](docs/IOS-PORT-PLAN.md) for intent; [design plan](docs/DESIGN-PLAN.md), [`DESIGN.md`](DESIGN.md) and [brand tokens](brand/tokens.css) for UI changes |

Use source and tests to settle what is implemented. In particular, Runestone is a proposal, not the current editor. The [earlier team-lead handoff](docs/TEAM-LEAD-HANDOFF.md) records the connection-badge work; its branch, build and deployment notes are historical.

## Reproduce the checks

**Native:** In FreeMilk, use Run for the `iDE` simulator scheme from [`ios/iDE.xcodeproj`](ios/iDE.xcodeproj/). Start with the sample workspace: open a file, edit, save and confirm it persists after relaunch. The [iOS workflow](.github/workflows/ios.yml) separately compiles the complete app for a generic device without signing and runs seven SwiftPM executables with controlled transports. It does not need live provider credentials. From the repository directory, run one suite with `swift run --package-path ios WorkspacePullTests`; see [Build and release](wiki/Build-and-Release.md) for the full list.

**Web:** From the repository directory, use Node 24 to match CI. Build and serve the artifact, not the raw source tree:

```sh
npm install --ignore-scripts
npm run build:static
python3 -m http.server 8000 --directory dist
```

Open `http://localhost:8000`. Check `/` (Surface Kit), `/forge.html`, `/home.html` and the page you changed. `npm run build` also runs the Chromium smoke suite; [Brand studio smoke](.github/workflows/brand-smoke.yml) contains the three-browser matrix and dependencies. The build re-extracts the v5 Workbench engine from [`playground-v5.html`](brand/studio/playground-v5.html). If Pages fails after a Workbench edit, check the source and build logs; do not patch `dist/` or the legacy `public/` copy.

## Keep these boundaries

- GitHub and SSH mirror supported text files, not a whole remote filesystem. A path missed by enumeration is not a deletion. Keep direct tracked-file checks, non-forced GitHub branch updates and SSH digest checks covered by the sync suites.
- GitHub device flow has a project-owned public client ID by default; REST Git and Codespaces credentials are separate. Verify the SHA-256 SSH host fingerprint before trusting a new host. Keep tokens, private keys and demo credentials out of commits, screenshots and logs. In-app WebKit sessions are separate from Safari and native OAuth.
- Keep old playground routes and project JSON formats working. Browser drafts are per host; export project JSON before switching hosts or clearing storage. The web suite’s BASE-2 identity does not replace the native app assets.

## What the next owner should verify

1. **Native QA:** On a physical iPhone and iPad, test the editor and coding bar, Share inbox, task Live Activity and credential erasure. With disposable workspaces, verify GitHub sign-in/clone/pull/commit/push, SSH trust and explicit sync, and Codespaces native mirror → Web IDE. Include VoiceOver and larger text. Record the build and results; simulator and CI passes do not cover these flows.
2. **Web QA and publishing:** [GitHub Pages](.github/workflows/pages.yml) publishes from `main`; [GitLab Pages](.gitlab-ci.yml) publishes from GitLab’s default branch. Both test the same `dist/` artifact format that FreeMilk uses. Check each pipeline and open its deployed URL (the `gitlab-pages` environment shows GitLab’s URL). Check real Safari/FreeMilk downloads and accessibility using the [playground release checklist](docs/PLAYGROUND-RELEASE.md).
3. **iOS release owner:** Approve the [privacy policy draft](site/privacy.html) linked from Settings and replace the reviewer demo placeholders through the submission process, not in Git. Follow the [App Review checklist](docs/APP-REVIEW-NOTES.md) for signing the app and both extensions, App Group setup, export compliance and internal TestFlight. No release sign-off is implied by this handoff.

## Repositories and wiki

In the FreeMilk project, `iVisual-Studio` is the code repository; `wiki-github` and `wiki-gitlab` are separate publish checkouts. Edit wiki sources in [`iVisual-Studio/wiki/`](wiki/), then sync the two wiki repositories separately. GitHub uses `Home.md`, `_Sidebar.md` and `_Footer.md`; GitLab uses their lowercase equivalents. The [contributing guide](wiki/Contributing.md) has the copy and verification steps. Pushing the code to `origin` does not update either wiki or the GitLab code mirror; the dual-push helper documented there requires a separately configured `gitlab` remote.
