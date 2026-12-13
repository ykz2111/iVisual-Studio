# Architecture

Native shell, native editor, pluggable transports, WebKit as the escape hatch.

```mermaid
flowchart TB
  subgraph Shell["SwiftUI shell"]
    W["Workspaces"] --> CN["Connect"]
    CN --> ED["Editor"]
    ED --> SH["Sheets: palette, find, diff, terminal, ports"]
  end
  subgraph Providers["WorkspaceProvider"]
    LO["Local folder"]
    GH["GitHub REST Git"]
    SS["SSH host"]
    CO["Codespaces mirror"]
    WE["WebKit fallback"]
  end
  ED --> Providers
  Providers --> MI["Local mirror in Application Support"]
  Providers --> KC["Keychain credentials"]
  MI --> ED
```

## One protocol, four transports

The editor asks a `WorkspaceProvider` for a tree, a file, a base version and a
way to apply changes. It never learns whether the bytes came from a folder, an
API or a shell.

| Provider | Reads a tree | Writes | Auth | Runs where |
|---|---|---|---|---|
| Local | Files, iCloud, security-scoped bookmarks | Direct write | None | On device |
| GitHub | REST trees and blobs | Blobs → tree → commit → ref | OAuth device flow | GitHub API |
| SSH | Remote shell commands over the session | Base64 writes, digest verified, then push-back | Password or Ed25519 key, host key pinned | Your host |
| Codespaces | GitHub API plus the local mirror | Same as GitHub, per file | Device flow, `codespace` scope | Your Codespace |
| WebKit | The remote Web IDE | Whatever the Web IDE does | The app's own WebKit session | Your browser tab |

## Five decisions

1. **Native editor is the default surface.** The fastest demo is a WKWebView
   wrapper; it is also the slowest product, and it is reviewable under 4.2 and
   4.2.7(e). The editor is a `UITextView`, so paste, dictation, IME, undo and
   accessibility come from the platform rather than from us.
2. **No code runs on the device in v1.** Execution is remote. That removes most
   of the App Store risk and most of the engineering, and it is why the terminal
   is a client.
3. **The webview survives as a fallback,** never as the launch screen: OpenVSCode
   Server, JetBrains Gateway and any host without a native adapter open there.
4. **Git goes through the REST Git Data API first.** Commit and push are one
   round trip of blobs → tree → commit → ref with `force: false`, so no libgit2
   build is needed and a moved branch produces a "pull, then push" state instead
   of a silent overwrite.
5. **Credentials are Keychain items, verified before they are stored.** GitHub
   sign-in validates the identity with `/user`; GitLab does the same when it is
   enabled; a password or key is only sent after the host key is trusted.

## A pull, step by step

```mermaid
sequenceDiagram
  participant E as Editor
  participant S as WorkspaceSync
  participant R as Remote
  E->>S: pull tracked paths
  S->>R: fetch the base version of a file
  R-->>S: text, or a failure for that file
  S->>S: keep the local edit, apply the remote change, or record a conflict
  S-->>E: updated files and reported conflicts
```

The guarantees the suites check, with a fake remote in a temporary directory:

| Rule | Behaviour |
|---|---|
| A local edit and a remote change | The edit is kept; the remote change is applied around it |
| Both sides changed the same lines | A conflict is reported, never resolved silently |
| A base version cannot be fetched | That file is skipped; the other files still sync |
| A path was deleted remotely | Reported only after the tracked path is checked directly |
| A skipped directory or a scan cap | Not a deletion |

## Where the source lives

| Path | What it holds |
|---|---|
| `ios/iDE/iDEApp.swift`, `ContentView.swift` | App entry and the shell |
| `ios/iDE/EditorScreenView.swift`, `EditorTextView.swift` | The editor surface and the text view |
| `ios/iDE/WorkspaceModels.swift`, `WorkspaceSync.swift`, `WorkspaceStorage.swift` | Mirror, sync rules, persistence |
| `ios/iDE/WorkspaceTransports.swift` | The injection point the suites use instead of a real remote |
| `ios/iDE/GitHubClient.swift`, `GitHubPullResolver.swift` | REST Git and the pull resolution |
| `ios/iDE/SSHConnection.swift`, `SSHLocalForward.swift` | Session, host keys, port previews |
| `ios/iDE/CodespacesClient.swift`, `CodespacesHubView.swift` | Discovery, lifecycle, mirror |
| `ios/iDE/KeychainStore.swift`, `OAuthSessionStore.swift` | Credentials and sessions |
| `ios/iDE/IDESettings.swift`, `IDETheme.swift` | `BetaScope` gates and the token-backed theme |

## Deliberate non-goals for v1

Running a compiler, an interpreter or a VM on device; an extension marketplace
or `.vsix` loading; remote desktop or screen-streamed VS Code; multi-repository
workspaces; a merge-conflict editor (v1 says "resolve on the host"); Android,
Mac Catalyst and visionOS.
