# Changelog

![Release notes cover: native editor, GitHub and SSH workspaces, and local browser playgrounds](assets/changelog-cover.jpg)

## Unreleased — December 12, 2026 development snapshot

These notes cover [changes since the December 6 deployment tag](https://github.com/ykz2111/iVisual-Studio/compare/deploy-20261206-1530...9ea2349). They do not announce a tagged iOS release.

### Added

- A guided GitHub sign-in and repository flow on iPhone and iPad, with a command palette, configurable editor and terminal keys, and four themes.
- A native Codespaces hub for discovery, lifecycle controls and local repository mirrors. Terminals, container files and execution open in the Codespace Web IDE.
- A touch key bar and Quick Actions for embedded Web IDEs. Shortcuts target the software keyboard and depend on what the host accepts.
- SVG and PNG exports and ZIP kits in Surface Kit, plus deterministic prompt-to-SVG creation in SVG Bones. Artwork generation runs in the browser, without an AI service or an upload.
- A draft privacy policy, linked from Settings and available for owner review.

### Changed

- The beta focuses on native editing, GitHub and SSH. GitLab Web IDE remains available as an opt-in fallback; native GitLab sign-in, lpBOT and language servers are disabled. Builds and tasks run remotely.
- Surface Kit is the shared Pages landing page. Earlier playground URLs and project formats remain available, and browser smoke checks gate Pages deployment.

### Fixed

- The SSH Ports sheet now discovers wildcard-bound listeners reported by `netstat`.
- Playground export controls and previews work better at narrow widths. Connection badges handle long labels and give clearer export feedback.
- Pages previews in WebKit no longer stretch the layout past the viewport.

[Getting started](Getting-Started) · [Workspace support](Workspaces) · [Build and release](Build-and-Release)
