# iVisualStudio changelog

![Release notes cover: native editor, GitHub and SSH workspaces, and local browser playgrounds](wiki/assets/changelog-cover.jpg)

## [Unreleased]

Development snapshot through December 12, 2026. This is not a tagged iOS release. The [commit history](https://github.com/ykz2111/iVisual-Studio/compare/deploy-20261206-1530...9ea2349) starts at the December 6 deployment tag.

### Added

- **iPhone and iPad:** Guided setup and repository management, GitHub device-code sign-in, a command palette, and configurable coding keys for the editor and terminal. Settings offers four themes, including OLED black and an outdoor high-contrast palette.
- **Codespaces:** Browse and manage Codespaces from the app and edit a local mirror of repository files. Terminals, container files and execution still open in the Codespace Web IDE.
- **Web IDE:** A dedicated touch key bar and native Quick Actions send common shortcuts to the embedded workspace. This covers the software keyboard; support for individual shortcuts depends on the host.
- **Playgrounds:** SVG Bones turns a text prompt into editable SVG without an AI service. Surface Kit exports SVGs, PNGs, or a ZIP with generated brand assets and the project seed.
- **Documentation:** Added the project wiki, with setup, workspace capabilities, architecture, design, and release guidance. Settings now links to a privacy policy draft for owner review.

### Changed

- **Beta scope:** The native editor, GitHub and SSH are the focus. GitLab is available through the optional Web IDE, but native GitLab sign-in, lpBOT and language-server tools are disabled. The device edits files; builds and tasks run remotely.
- **Pages:** Surface Kit is the default landing page for the local-only BASE-2 suite. Existing playground URLs and project formats remain supported. GitHub and GitLab Pages run browser smoke checks before deploying.

### Fixed

- **SSH Ports** now lists wildcard-bound services on hosts that report listeners through `netstat` instead of `ss`.
- **Playground layout** keeps export controls readable on narrow screens and shows tiny assets at a useful preview size without changing their export dimensions. Long connection-badge labels and export feedback are clearer.
- **WebKit previews** keep wide content from stretching the Pages layout past the viewport.

[Getting started](wiki/Getting-Started.md) · [Workspace support](wiki/Workspaces.md) · [Build and release](wiki/Build-and-Release.md)
