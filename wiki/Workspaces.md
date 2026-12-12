# Workspaces and transports

A workspace is a tree you can read, a file you can edit, and a diff you can send.
What differs between providers is where the tree is and what "send" means.

## The transport matrix

| Workspace | Native | Browser fallback | Notes |
|---|---|---|---|
| Bundled sample | Yes | — | Always available; the first thing you can open |
| Imported folder | Yes | — | A security-scoped bookmark, kept across relaunch |
| GitHub repository | Yes | — | Clone, pull, diff, commit, push; text only |
| SSH host | Yes | — | Mirrored tree, per-file push-back, terminal, tasks |
| Codespaces | Yes, discovery and mirror | Yes, execution | The Web IDE opens for terminals and container files |
| GitLab project | Gated off | Yes | The Web IDE opens from a project path or namespace |
| OpenVSCode Server, vscode.dev | — | Yes | Advanced setting, or an explicit HTTPS link |
| JetBrains Gateway | — | Yes | Any host without a native adapter |

Remote workspaces can be archived and restored together with their local
mirrors, so connection metadata and the edits you had made survive a relaunch.

## What each provider promises

### Local

Files and iCloud through security-scoped bookmarks. The app owns the container;
a cloud-shimmed folder cannot host a `.git` directory, which is why Git actions
are only offered for GitHub and SSH workspaces. Export writes a snapshot of the
editor contents to Files, and the Share extension queues an incoming UTF-8 file in
the app inbox.

### GitHub

Reads trees and blobs, writes blobs → tree → commit → ref. Clone and pull skip
symlinks and blobs over 400 KB and keep readable UTF-8 text only. The ref update
is non-forced: when the branch has moved, the app asks you to pull and retry
rather than overwriting someone else's commit.

### SSH

`swift-nio-ssh` with password authentication or an unencrypted OpenSSH Ed25519
key. One credential is used at a time — the last key or password you saved.

- **First contact:** the app shows the SHA-256 host-key fingerprint and asks you
  to verify it before any credential is sent. A later key change needs re-trust.
- **Mirror:** files are mirrored into Application Support with a checked remote
  baseline per file. Discovery stops at 2,500 files under 400 KB and filters to
  recognised text paths.
- **Push-back:** remote shell commands verify the host's file digest before
  changing content, so a file that moved underneath you is reported, not
  clobbered.
- **Git:** status is read-only over SSH, and local changes travel only on an
  explicit sync or commit, targeting the selected paths.
- **Terminal and tasks:** a PTY with resize and interrupt, and a separate
  cancellable stream of task output. Named tasks come from `.ide/tasks.json` or
  `.vscode/tasks.json`, and a running task can carry a Live Activity.
- **Ports:** an HTTP preview of a loopback service over the authenticated
  session, through a temporary listener that closes with the preview or session.

### Codespaces

Sign-in uses GitHub's device flow with the public client ID of the project's own
OAuth App. Listing, lifecycle controls and the local mirror are native; the
terminal, container files and execution open the Codespace's Web IDE in WebKit.
A matching SSH workspace slot is offered when the host has one.

### GitLab and the Web IDE

GitLab opens from a project URL or namespace path in WebKit, using the user's
browser session, and adds neither an API client nor a native provider. Native
GitLab OAuth exists in source and is gated off for the beta:

```swift
BetaScope.nativeGitLabEnabled == false   // controls hidden, credential unused
BetaScope.aiAndLanguageEnabled == false  // lpBOT and the language client off
```

## Limits worth knowing

| Limit | Value | Where |
|---|---|---|
| Largest mirrored blob | 400 KB | GitHub and SSH |
| SSH discovery cap | 2,500 files | SSH |
| Encoded files | UTF-8 text only | All remote providers |
| Symlinks | Skipped | GitHub clone and pull |
| Port listener | Device loopback, temporary | SSH preview |
| One credential at a time | Last key or password saved | SSH |
