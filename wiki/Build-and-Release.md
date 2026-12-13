# Build and release

Two hosts, four gates. The native gate is the one that must stay green.

```mermaid
flowchart LR
  P["push to main"] --> IOS["GitHub: ios.yml"]
  IOS --> H["harness: seven SwiftPM suites"]
  IOS --> A["app: build for a generic iOS device"]
  P --> GL["GitLab: verify-playgrounds"]
  GL --> PW["Playwright: chromium, firefox, webkit"]
  PW --> PG["deploy-pages"]
  A --> TF["TestFlight gate"]
```

## Native gate — `.github/workflows/ios.yml`

Runs on `macos-latest` on every push and pull request to `main`, in two jobs
that cover different files:

| Job | What it compiles | What it catches |
|---|---|---|
| `harness` | The transport half: `WorkspaceSync`, `WorkspaceStorage`, `WorkspaceModels`, the SSH and GitHub clients | Every pull rule, against a fake remote |
| `app` | The whole `iDE` target, including the SwiftUI screens | A broken screen |

The harness needs no simulator, no network, no credential and no host key. Both
jobs select the newest `Xcode_*.app` under `/Applications` instead of trusting
the `Xcode.app` symlink, because GitHub rotates that symlink between image
refreshes; the app targets iOS 18, which needs Xcode 16 or newer.

```sh
xcodebuild -resolvePackageDependencies \
  -project ios/iDE.xcodeproj -scheme iDE \
  -clonedSourcePackagesDirPath ios/.build/spm

xcodebuild build \
  -project ios/iDE.xcodeproj -scheme iDE -configuration Debug \
  -destination 'generic/platform=iOS' \
  -clonedSourcePackagesDirPath ios/.build/spm \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
```

Signing is disabled in CI on purpose: the project uses automatic signing with no
developer team, so without those flags `xcodebuild` would try to sign and fail.

## The seven suites

`ios/Package.swift` builds them against the real sync code, with an injectable
transport and a temporary workspace directory.

| Suite | Covers |
|---|---|
| `PullCallerTests` | The pull entry point and its per-file decisions |
| `WorkspacePullTests` | Keep a local edit, apply a remote change, report a conflict |
| `GitHubPullResolverTests` | Base-version resolution over REST Git |
| `TrackedFileLookupTests` | A local deletion is only reported after the path is checked |
| `SSHWorkspaceUpgradeTests` | Digest-verified push-back over SSH |
| `KeyboardAccessoryTests` | The 48 pt coding bar and its pages |
| `CodespaceViewTests` | Codespaces discovery and mirror state |

```sh
swift build --package-path ios
bin="$(swift build --package-path ios --show-bin-path)"
for suite in PullCallerTests WorkspacePullTests GitHubPullResolverTests \
             TrackedFileLookupTests SSHWorkspaceUpgradeTests \
             KeyboardAccessoryTests CodespaceViewTests; do
  "$bin/$suite" || exit 1
done
```

## Web gate — GitLab CI and Pages

`verify-playgrounds` runs the studio smoke suite on Node 24 in a three-way
matrix (`PW_BROWSER=chromium, firefox, webkit`), then `deploy-pages` publishes
`dist` for the default branch. GitHub does the same through `pages.yml`, which
reuses `brand-smoke.yml` as its verify job and builds with
`SITE_URL=https://ykz2111.github.io/iVisualStudio`.

```sh
npm install --ignore-scripts
npm run build:static
STUDIO_ROOT=dist npm --prefix brand test      # from the repository root
```

Rasterizing brand assets uses build-time only dependencies; the published output
carries no npm package, account or backend.

## Release checklist

- [ ] `iDE` scheme, Xcode 26, commit and build number recorded with the resolved
      package revisions.
- [ ] Distribution team set for the app, `TaskActivity` and `iDEShare`; the App
      Group `group.com.groovelabs.ide.shared` assigned to app and share targets.
- [ ] Signed archive inspected: both extensions and `PrivacyInfo.xcprivacy` are in
      the bundle.
- [ ] Credential erasure, Share action and the task Live Activity verified on a
      physical device.
- [ ] Export compliance answered for the shipped SSH and cryptography packages.
- [ ] Internal TestFlight build run on iPhone and iPad against disposable demo
      workspaces.

## App Review posture

| Guideline | How the build answers it |
|---|---|
| 2.5.2 — no downloading code that changes features | The app edits files; it does not fetch a JS bundle and run it as its UI |
| 2.5.6 — web browsing uses WebKit | The fallback is a `WKWebView`; no embedded Chromium |
| 4.2 — must go beyond a repackaged website | The native editor is the default and first screen |
| 4.2.7(e) — no thin clients for cloud apps | Nothing is pixel-streamed; remote VS Code is opt-in and never the launch screen |
| 4.7 — plug-ins are permitted software | No extension runtime ships in v1 |

Also required: the privacy manifest, purpose strings for Keychain and Files
access, no forced login, and onboarding that says "your code runs on your
server" with Skip always available.

## Capability labels for the beta

| Capability | Label |
|---|---|
| Native editor, find and replace, recovery drafts | Native |
| GitHub clone, pull, diff, commit, push | Native |
| SSH mirror, push-back, terminal, tasks, port preview | Native |
| Codespaces discovery, lifecycle, local mirror | Native |
| Codespaces execution, terminals, container files | Browser fallback |
| GitLab Web IDE, OpenVSCode Server, vscode.dev | Browser fallback |
| Native GitLab OAuth, GitLab API and Git transport | Gated off |
| lpBOT and language-server tools | Gated off |
| Files provider, on-device build and run | Unsupported |

The reviewer walkthrough is in `docs/APP-REVIEW-NOTES.md`; demo accounts are
placeholders there and no credential belongs in this repository.
