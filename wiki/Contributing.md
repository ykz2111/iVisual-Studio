# Contributing

The rules are short because the design is. Read them once; every review in this
repository points back at them.

## House rules

1. **No new hex.** Every colour, radius, size and space is a token from
   `brand/tokens.css` and `brand/design-tokens.json`. An alias adopted from
   `docs/DESIGN-PLAN.md` §7 lands in **both** files in the same commit, and the
   app reads it through `ios/iDE/IDETheme.swift`.
2. **One idea per screen.** Files, Editor, Terminal and Git are full-bleed
   screens swapped from the mode ring — no tab bar, no floating action button, no
   top toolbar beyond the 44 pt document strip.
3. **Controls live in the bottom 35 %.** 44 pt minimum targets, 48 pt in the
   coding bar, at least 8 pt apart, and nothing irreversible above the middle of
   the screen.
4. **Diff is never colour alone.** A `+` glyph and a 2 pt emerald rule, a `−`
   glyph and a coral rule, and a background wash under 10 %.
5. **Nothing pulses.** Motion is feedback only: 96 % scale for 80 ms on a key,
   120 ms cross-fade on a state change, native sheets. Reduce Motion zeroes the
   first two.
6. **No emoji, no illustration, no serif, no `Inter`, no bold mono.** SF Pro for
   chrome, SF Mono for code, JetBrains Mono on HTML surfaces.
7. **Copy states the outcome.** The button that says "Commit & push" produces
   "Committed and pushed"; a failure says what happened and what to do next. No
   "Oops", no "Something went wrong", no "Seamless".
8. **No fabricated numbers.** If a value is not live, it is `[metric]` — never an
   invented latency, uptime or percentage.

## Where things live

| Path | What it is |
|---|---|
| `ios/iDE/` | The app: shell, editor, transports, Git, SSH, web fallback |
| `ios/Tests/` | The seven regression suites, run by CI on every push |
| `ios/Package.swift` | The suite targets and their dependencies |
| `brand/` | Tokens, generated assets and the browser studio suite |
| `docs/` | The plans: build, design, mobile workflow, App Review notes |
| `wiki/` | These pages; the host naming rules are below |
| `DESIGN.md` | The screen-generation contract every new surface must pass |

`docs/IOS-PORT-PLAN.md` wins on **what gets built**; `docs/DESIGN-PLAN.md` wins
on **what it looks and measures like**. When a screen cannot name its tokens, it
is not ready to build.

## Branches, commits, pushes

- Branch `main` is the published branch on both hosts. Work on a branch, open a
  pull request, and let CI answer first.
- Before you edit, check what is already changed:

```sh
git status
git diff
```

- Commit locally, in the repository's own voice: a short imperative summary, then
  what changed and why.

Publishing goes to both hosts from one checkout — `origin` for GitHub and
`gitlab` for GitLab:

```sh
bin/double-push --dry-run   # preflight both destinations
bin/double-push             # publish the current commit on both
```

The helper refuses a dirty tree, an unset remote, two remotes that resolve to the
same URL, and never forces a branch update. If one push fails after the other
succeeded, it says which host holds the commit; fix the failure and rerun.

## Publishing to the GitHub and GitLab wikis

Each host keeps its wiki in a git repository of its own, outside this one, so
the two wikis are **not** part of a normal push: `bin/double-push` never
touches them.

| Host | Wiki repository |
|---|---|
| GitHub | `https://github.com/ykz2111/iVisual-Studio.wiki.git` |
| GitLab | `https://gitlab.com/groove-labs-group/iVisual-Studio.wiki.git` |

`wiki/` in this repository is the source of truth; the two wiki repositories
hold published copies. Edit a page here and publish — an edit made only in a
wiki web UI disappears at the next publish.

### One-time: create the landing page

Neither host will clone a wiki that has no page yet, so create the first page
in the web UI once per host, then clone.

| Host | Where | What to do |
|---|---|---|
| GitHub | Repository → Wiki | Create the first page, title `Home`, save it |
| GitLab | Plan → Wiki | Create your first page; the path must be `home`; create |

GitHub names its first page `Home`; GitLab accepts no other path for the front
page. That is why the three structural files carry different names per host.

### File names per host

| Kind | GitHub | GitLab |
|---|---|---|
| Landing page | `Home.md` | `home.md` |
| Sidebar | `_Sidebar.md` | `_sidebar.md` |
| Footer | `_Footer.md` | `_footer.md` |
| Every other page | `Getting-Started.md` | `Getting-Started.md` |

The pages in `wiki/` use the GitHub names. Copy the three structural files to
their lowercase names for GitLab, and use `home` as the sidebar's home link.
Keep all other page paths and image paths the same. Do not add a `title:` front
matter block: GitLab reads it and GitHub prints it as text.

### Publish to GitHub

```sh
git clone https://github.com/ykz2111/iVisual-Studio.wiki.git
cp -R wiki/. iVisual-Studio.wiki/
cd iVisual-Studio.wiki
git add -A
git commit -m "Wiki: product, architecture and design pages"
git push
```

- A clone that asks for credentials for a repository you can open in a browser
  means the wiki has no page yet: create the landing page first.
- Push with a classic token that has `repo`, or a fine-grained token that can
  write this repository. If the push is refused for want of permission, use the
  classic token.

### Publish to GitLab

```sh
git clone https://gitlab.com/groove-labs-group/iVisual-Studio.wiki.git
cd iVisual-Studio.wiki
for page in ../wiki/*.md; do
  case "${page##*/}" in
    Home.md) cp "$page" home.md ;;
    _Sidebar.md) sed 's/\[Home\](Home)/[Home](home)/' "$page" > _sidebar.md ;;
    _Footer.md) cp "$page" _footer.md ;;
    *) cp "$page" . ;;
  esac
done
cp -R ../wiki/assets .
git add -A
git commit -m "docs(wiki): update pages and artwork"
git push
```

The token needs `write_repository`, created on an account that may edit the
project's wiki. Do not add an `origin` remote that already points at a wiki:
clone the main repository and the wiki repository into separate folders, or
name the remotes `wiki-github` and `wiki-gitlab` so a publish cannot land in
the wrong repository.

### From the app, without a computer

1. Clone the wiki repository into this project, beside the main checkout.
2. Copy the pages from `wiki/` into the clone.
3. Commit, then push with the app's GitHub sign-in.
4. For GitLab, use a Git client signed in to GitLab with write access to the
   wiki (`docs/MOBILE-WORKFLOW.md`).

### After every publish

- [ ] The landing page opens on both hosts, with the sidebar and the footer.
- [ ] The Home and [Changelog](Changelog) covers load on both hosts.
- [ ] A Mermaid diagram renders and a box-drawn wireframe stays aligned.
- [ ] Every page in the sidebar exists, and no link points at a missing page.
- [ ] GitHub's front page is `Home`; GitLab's is `home`.

### When a publish goes wrong

| Symptom | Cause | Fix |
|---|---|---|
| Clone asks for credentials, or answers 404 | Missing access or an empty wiki | Check sign-in and create the first page if needed |
| GitLab answers "404: Page not found" at the wiki root | The front page is `Home.md`, not `home.md` | Copy the landing page as `home.md` |
| Sidebar or footer missing | The file-name case belongs to the other host | `_Sidebar.md` and `_Footer.md` on GitHub, lowercase on GitLab |
| A diagram appears as a code block | The fence lost its `mermaid` info string | Restore the fence's language |
| A cover is missing | Its asset was not copied or the path does not match | Commit the image under `assets/` with the page; check case and extension |
| A push is rejected as non-fast-forward | The web UI changed the wiki since the clone | Fetch and merge the remote changes in the wiki clone, then push without force |
| A page is missing after a publish | It was created in the web UI, not in `wiki/` | Add it to `wiki/`, then publish again |

### What is compatible by construction

- **Page links** use relative slugs, for example `[Editor](Editor)`.
- **Artwork** uses relative PNG or JPEG files under `wiki/assets/` with descriptive
  alt text. Copy `assets/` into each wiki clone with the pages. Diagrams use
  Mermaid fences and wireframes use fenced text.
- **Changelog:** Update the root `CHANGELOG.md` and sync the reader-facing
  highlights in `wiki/Changelog.md` before republishing both wikis.
- **No raw HTML, wiki-link syntax, footnotes, definition lists, or table of contents macro.**
