# Getting started

Open, build and run the app, then do something real with it in five minutes.

## Requirements

| Need | Version | Why |
|---|---|---|
| Xcode | 26 or newer | The app targets iOS 18, which needs the iOS 18 SDK; CI picks the newest Xcode installed |
| A simulator or device | iOS 18.0 or newer | `IPHONEOS_DEPLOYMENT_TARGET = 18.0` |
| Swift language mode | 5 | The app target builds in Swift 5 mode |
| Node.js | 24 or newer | Only for the web playgrounds and the brand build; the app does not need it |

The two Swift packages are resolved from `ios/Package.resolved`: SwiftNIO,
swift-nio-ssh, swift-crypto and SwiftTerm.

## Build and run

```sh
open ios/iDE.xcodeproj
```

Choose the `iDE` scheme and Run. CI does the same thing without a device, and
disables signing because it has no team or profile:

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

The package checkout path must stay under `ios/.build`: `.gitignore` ignores
`ios/.build/`, and resolve and build must pass the same path so the build reuses
the checkouts instead of downloading them again.

## Run the regression suites

Seven executables in `ios/Tests` compile the transport half of the app against a
fake remote, so they need no simulator, no network, no credential and no host
key.

```sh
swift build --package-path ios
bin="$(swift build --package-path ios --show-bin-path)"
for suite in PullCallerTests WorkspacePullTests GitHubPullResolverTests \
             TrackedFileLookupTests SSHWorkspaceUpgradeTests \
             KeyboardAccessoryTests CodespaceViewTests; do
  "$bin/$suite" || exit 1
done
```

## First five minutes

1. **Open the sample workspace.** It is bundled, so nothing is required to see
   the editor, the file tree and the 48 pt coding bar.
2. **Edit something.** Type, move the caret with `←` `→`, indent with `Tab`, try
   `{}` and `""` from the second key page. Autosave fires 0.9 s after you stop.
3. **Connect a host.** SSH needs host, user and either a password or an
   unencrypted OpenSSH Ed25519 key; on first contact the app shows the SHA-256
   host-key fingerprint and waits for you to verify it.
4. **Read the diff, then commit.** Changes lists modified, added and deleted
   paths; the diff is unified with a `+` or `−` glyph and a leading rule, never
   colour alone. Commit and push goes through GitHub's blobs → tree → commit →
   ref API.
5. **Open the terminal.** It is an SSH pseudo-terminal in a sheet, and it closes
   with the session.

## Provider sign-in

Both providers are registered as OAuth apps named **iVisual-Studio**, and no
client secret is stored in the app.

| Provider | Flow | Scopes | Entry point |
|---|---|---|---|
| GitHub | Device flow | `repo`, `offline_access` for Codespaces | Public client ID in Connections; the verification page opens in a browser sheet with the code copied |
| GitLab | Authorization code with PKCE | `read_user`, redirect `ivede://oauth/gitlab` | Gated off for the beta: the controls are hidden and a stored credential is neither refreshed nor used |

Credentials live in the Keychain only. Erase stored credentials clears them,
closes SSH sessions and the app's own WebKit sessions, and leaves workspace
files on the device.

## When something goes wrong

| Symptom | Cause | What to do |
|---|---|---|
| The GitHub remote has newer commits | The app never force-pushes | Pull, then push; Git reports the rejected update instead of overwriting it |
| SSH refuses the key | The key is encrypted, or the type is not Ed25519 | Use an unencrypted OpenSSH Ed25519 key, or a password |
| A file never appears in a clone | It is a symlink, a binary, or larger than 400 KB | Native transports mirror text only; open the file in the Web IDE instead |
| The mirror stops at 2,500 files | The SSH discovery cap | Narrow the workspace, or use a closer folder |
| A language feature does nothing | lpBOT and the language client are gated off | They are off in this beta by design: `BetaScope` |
