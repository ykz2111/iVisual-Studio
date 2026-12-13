# App Review Notes — iVisualStudio

Use these notes with the App Store submission. They answer the "is this a thin
client for cloud-based apps" question before a reviewer has to ask it. Claims
here follow `README.md` ("Current Implementation Status") and
`docs/IOS-PORT-PLAN.md` §5.

Verification status of this beta: the native workflows below were checked with
offline SwiftPM suites against controlled transports and temporary workspaces,
and by reading the source. They have **not** been verified on a physical
device, in the Simulator, against live GitHub/SSH accounts, or in a signed
build — those remain outstanding checks (see "Signed build and TestFlight
checks"). Nothing below claims otherwise.

## Native editor first

iVisualStudio is a SwiftUI app with its own editor. The default surface is a native
`UITextView` editor with a line-number gutter, find and replace, undo/redo,
indent helpers and a thumb coding bar. Files are edited on the device or in a
local mirror of a GitHub or SSH workspace, then synced or committed by an
explicit action.

Guideline 4.2.7(e) rules out thin clients for cloud-based apps. iVisualStudio does not
stream a remote screen and does not wrap a website. Remote VS Code is an
opt-in web view, never the launch screen or the default editor. No
pixel-streaming remote desktop ships in this build.

## WebKit stays behind Advanced — and is not GitHub administration

`ios/iDE/WebWorkspaceView.swift` hosts the web view used for the **Web IDE**
routes: turning on the Advanced setting in `ios/iDE/SettingsScreen.swift`, or
choosing an explicit Codespaces or GitLab Web IDE link in
`ios/iDE/ConnectScreen.swift`. The web view never takes over silently and is
not the first screen after launch. This is where a Codespace's editor and
terminal actually run; the app itself never executes code.

Do not confuse that with the plain **github.com links** labeled "on GitHub",
"Issues on GitHub", "Pull requests on GitHub", and "New repository on GitHub".
Those open github.com in your browser to do repository administration
(creating, forking, settings, Issues, pull requests). The app does not
simulate any of that natively.

Before submission, confirm the web-view strip names itself as Advanced, gives
a route back to the native editor, and that the Advanced toggle starts off.

## Reviewer walkthrough

Supply any working demo accounts through the secure submission channel — never
in this document or the repository. No credential belongs here.

1. **Sample, no sign-in.** Open the bundled **iVisualStudio Sample**, edit and
   save, then quit completely and reopen: your edit is still there, and the
   bundled originals never change (edits live in an on-device overlay).
   Backgrounding flushes saves normally; the recovery draft is for an
   interrupted or failed write, and a file changed outside the editor triggers
   the warning instead of an overwrite.
2. **Share inbox.** Share a valid small UTF-8 file and import it into an
   imported folder or connected workspace (the sample is not a destination).
   A non-text or over-400 KB share is refused at share time. If the
   destination already has that name, import is refused — choose another
   destination or rename the file and share again. (An entry already damaged
   inside the inbox shows **Retry** / **Discard inbox copy** without blocking
   the valid files beside it.)
3. **Public clone, signed out.** Go to **Connect → Clone or connect over SSH →
   Public**, enter a public `owner/repository`, and tap **Clone or open
   repository**. No sign-in is requested and no authorization is sent.
   Pull/push in that workspace ask you to sign in.
4. **GitHub, signed in.** Sign in with the GitHub device flow — the project's
   public Client ID is prefilled, so no setup is needed. The repository list
   distinguishes signed-out, loading, error (with Retry), empty, and loaded
   states, and shows each repository's visibility, default branch, and
   archived state. Open a repository: its default branch clones, or your
   existing mirror reopens untouched. Edit, view the diff, commit, and push —
   the update is never forced. The "On GitHub" links (view, fork, settings,
   Issues, pull requests, new repository) open github.com in your browser.
5. **SSH trust.** Connect to a demo SSH host you control. On first contact the
   app shows the SHA-256 fingerprint of the key that host actually presents;
   verify it with the server operator, then choose **Trust fingerprint**.
   Counterpart checks: reject the prompt and no credential is sent; change the
   host key and the app rejects it until you explicitly choose **Trust new
   fingerprint**. There is no preset fingerprint anywhere in the app. Then
   confirm the mirrored tree, an explicit sync/commit, and the native SSH
   shell/tasks running on the host.
6. **Codespaces.** Sign in separately for Codespaces (device flow, its own
   credential, stored apart from REST Git; Client ID prefilled). List a
   Codespace. Opening it does not clone it: tap **Mirror Repo Natively** to
   pull its files into the editor (approving REST Git access if asked), and
   **Open Browser Web IDE** to run code in the Codespace itself.
7. **Erase credentials.** In Settings, tap **Erase stored credentials** and
   **Cancel**: nothing changes. Confirm instead: you are signed out, web
   sessions and saved SSH trust are gone, SSH sessions close, and your
   workspace files remain on the device. If any part fails to erase, the app
   reports the failure and asks you to retry — it does not claim success.

These are demo accounts, not measured performance values. Do not attach a
round-trip time or speed figure to either demo.

## Privacy and credential checklist

- [ ] `ios/iDE/PrivacyInfo.xcprivacy` is in the app target and declares the
      APIs the app uses (currently FileTimestamp and UserDefaults).
- [ ] The local-network usage description covers connecting to SSH hosts and
      development servers the user selects on their local network; the Files
      picker used for imported folders matches PrivacyInfo and App Privacy.
- [ ] **Erase stored credentials** asks for confirmation first; Cancel leaves
      everything untouched. Confirming clears the REST Git credential, the
      separate Codespaces credential, and any legacy Keychain-held GitHub or
      Codespaces token from an earlier build, the Web IDE browser session, SSH
      credentials and saved host trust, and the optional model key; it closes
      SSH sessions and leaves workspace files on device. A partial failure is
      reported with a retry prompt, never as success.
- [ ] Secrets are read through `ios/iDE/KeychainStore.swift` only. No token or
      key is bundled, logged or committed. Legacy Keychain-held tokens remain
      usable until replaced by OAuth, and are removed by erasure above.
- [ ] Onboarding says "your code runs on your server" and Skip is always
      available.
- [ ] Haptics have an off switch in Settings.
- [ ] VoiceOver, larger text and appearance checks are recorded before
      submission. (Not yet done for this beta — see verification status above.)

## No code runs on the device

The terminal displays an SSH shell or streamed task output from the user's
server. Compilation and task execution run on that server. Language assistance
and lpBOT are gated off in this beta (`ios/iDE/IDESettings.swift`), so no
selection or snippet leaves the device for a model endpoint. If they are
enabled later, lpBOT sends the selected snippet and the user's instruction to
the configured endpoint, and needs a first-send consent sheet first.

## Signed build and TestFlight checks

None of the following has been done for this beta yet; do not treat the
workflows above as device-verified until they are:

- [ ] Use the shared `iDE` scheme on Xcode 26 and record the commit, version,
      build number, and resolved package revisions.
- [ ] Set the distribution team for the app, task activity widget, and share
      extension. Assign `group.com.groovelabs.ide.shared` to the app and share
      extension identifiers in the signing configuration.
- [ ] Inspect the signed archive for both extensions and the app privacy
      manifest. Verify the Share action, task activity, and credential erasure
      on a physical device.
- [ ] Complete App Store Connect export compliance for the shipped SSH and
      cryptography dependencies.
- [ ] Validate an internal TestFlight build on iPhone and iPad and verify the
      reviewer walkthroughs against disposable demo workspaces.

## Capability labels for this beta

Every capability the listing or the reviewer may test carries one label.

| Capability | Label | Notes |
|---|---|---|
| Native editor, find and replace, crash-recovery drafts | Native | Default surface. Saved sample edits survive relaunch; bundled originals never change. |
| Public GitHub clone (signed out) | Native | No authorization sent. Read/edit in the editor; pull/push need sign-in. |
| GitHub clone, pull, diff, commit and push (REST Git Data API) | Native | Needs a GitHub OAuth sign-in (legacy Keychain tokens from earlier builds still work). Text files only. |
| GitHub repository list with visibility, default branch, archived state | Native | Signed-out, loading, error, empty, and loaded states are distinct. |
| GitHub administration: new/fork/settings, Issues, pull requests | GitHub web links | Plain links to github.com using your browser sign-in. Not simulated in the app. |
| SSH workspace mirror, diff, push-back, terminal and tasks | Native | Fingerprint of the presented host key is verified on first contact; a changed key needs explicit re-trust. Text mirror only. |
| SSH port preview | Native | Loopback only, closes with the session. |
| Codespaces discovery, lifecycle controls, local mirror | Native | Device-flow sign-in (separate credential) and listing run in the app. |
| Codespaces execution (Web IDE, browser terminal) | Browser fallback | Opens the Codespace's Web IDE in WebKit. That is where the code runs. |
| GitLab Web IDE links | Browser fallback | Opens GitLab in WebKit from a project path. |
| OpenVSCode Server, VS Code for the Web | Browser fallback | Opens an existing HTTPS server or vscode.dev. |
| Native GitLab OAuth, GitLab API and Git transport | Gated (off) | `BetaScope.nativeGitLabEnabled = false`. The sign-in UI is hidden, and a stored GitLab credential is neither refreshed nor used. |
| lpBOT assist and language-server tools | Gated (off) | `BetaScope.aiAndLanguageEnabled = false`. Settings shows the endpoint, model and language-server fields only when enabled. |
| Native Codespaces terminal, tasks and container files | Unsupported in beta | Shell-slot fallback opens the matching SSH workspace or a browser terminal link. |
| Files provider, on-device build and run, Visual Studio | Unsupported | Not in the beta promise. |

## Out of scope for this submission

- Native Codespaces execution, terminal and container files. Device-flow sign-in supports discovery, lifecycle controls and the local mirror; execution opens the Web IDE.
- Native GitLab OAuth sign-in, GitLab API client and GitLab workspace provider. Gated off, not removed.
- lpBOT and the language server. Gated off until the consent and outbound-data review is approved.
- A language-aware parser.

Sources: `README.md`, `docs/IOS-PORT-PLAN.md`, `docs/DESIGN-PLAN.md`.
