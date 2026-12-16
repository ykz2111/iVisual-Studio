# Improving the iDE Swift app: a maintainer’s guide

**Start with the Codespaces launch path in Connect.** It is a small change with a clear payoff: a maintainer should be able to answer “where does this repository and branch open?” without constructing a SwiftUI view, signing in, or contacting GitHub. Leave the workspace sync engine alone in this first change; an incorrect route is easy to spot, while an incorrect pull can silently overwrite a local edit.

This guide recommends refactors, not new features. The [iOS port plan](IOS-PORT-PLAN.md) governs scope and App Store constraints; the [design plan](DESIGN-PLAN.md) governs screen behavior and measurements. The web Studio is a design reference, not part of the native runtime.

## First change: give the launch decision one owner

**Today:** [`ConnectScreen.openCodespaces()`](../ios/iDE/ConnectScreen.swift) trims the form input, handles a blank repository, calls [`GitHubClient.parseRepository`](../ios/iDE/GitHubClient.swift), passes the pieces to [`WebIDEURLBuilder`](../ios/iDE/WebIDEURLBuilder.swift), and either opens the result or shows an error. When repository parsing moved off the view, a stale `Self.parseRepository` call broke the app build. The parser already has tests; what those tests did not exercise was how Connect uses it.

**Proposed interface:** add `WebIDEURLBuilder.codespaces(repositoryInput:branch:) throws -> URL`. Keep the overload that takes a `GitHubBinding`: callers with a saved binding should not reconstruct and reparse a string. Reuse the existing parser and path encoder. The new overload makes a decision; it must not open a browser, read credentials, or dismiss a sheet. The view keeps those presentation decisions: open once and dismiss on success; show the existing error and keep the form open on failure.

Use these cases as the acceptance contract, not just examples of inputs that compile:

| Repository field | Branch field | Expected result |
| --- | --- | --- |
| Whitespace only | `main` | `https://github.com/codespaces` (the dashboard, not a new workspace) |
| `acme/demo` | Empty | `https://codespaces.new/acme/demo?quickstart=1` (no `/tree/`) |
| `https://github.com/acme/demo.git` | ` feature/ui ` | `https://codespaces.new/acme/demo/tree/feature/ui?quickstart=1` |
| `a//b` | `main` | Validation error; do not navigate or dismiss |

**How to land it:** add the route cases to [BetaWorkflowCases](../ios/Tests/BetaWorkflowCases.swift) beside the repository-input tests, making the production URL builder available in the `PullCallerTests` harness. Implement the overload, then replace the branching in the view. Keep the existing parser tests: they also protect the clone path. Stop there. A generic provider router would make this change larger without improving any of these four outcomes.

## Where to go next

| Area | Evidence to start from | Change worth making; behavior to protect |
| --- | --- | --- |
| Workspace storage and sync | [WorkspaceStorage](../ios/iDE/WorkspaceStorage.swift) selects a filesystem root via a mutable static override; [WorkspaceSync](../ios/iDE/WorkspaceSync.swift) already accepts transport adapters in its pull paths. | When working on sync, pass a workspace root into **one pull workflow** instead of changing process-wide state. Prove two temporary roots can hold the same workspace ID without sharing files or baselines. Preserve the rule that divergent edits keep local text and report a conflict. Do not migrate persisted paths as part of this change. |
| Theme and editor appearance | [IDETheme](../ios/iDE/IDETheme.swift) contains both palette arithmetic and UIKit/SwiftUI adaptation. [ThemeTests](../ios/Tests/ThemeTests.swift) exercises the former on macOS, where the UIKit branch is excluded. | If changing appearance code, keep the palette usable without UIKit and keep observation and UIKit configuration on the iOS side. Preserve saved theme identifiers and editor state. Verify both color contrast and a live theme switch with the editor open; neither check substitutes for the other. |

## Verification before review

Run from the repository root. The [Swift package](../ios/Package.swift) builds standalone test executables against production sources linked under `ios/Harness/`; `swift build` alone does not run their assertions. Edit the sources under `ios/iDE/` and `ios/Tests/`, not copies under the harness.

```sh
# Connect and repository behavior, including the proposed launch cases once added
swift run --package-path ios PullCallerTests

# If touching sync, verify file contents, conflict reports, and retry behavior
swift run --package-path ios WorkspacePullTests

# If touching appearance, verify all four palettes in light and dark modes
swiftc ios/iDE/IDETheme.swift ios/Tests/ThemeTests.swift -o /tmp/iDE-ThemeTests && /tmp/iDE-ThemeTests
```

Finally, build the `iDE` scheme in `ios/iDE.xcodeproj` and launch it in the simulator. For the first change, try invalid input followed by a valid repository in the same Connect sheet: the first attempt should leave the fields editable; the second should open the expected destination. Report URL selection separately from a successful remote sign-in or workspace connection. A reviewer should be able to see **which decision left the view, where it now lives, and which check would fail if it changed**.
