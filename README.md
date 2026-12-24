# lewisbb

Personal site: blog, projects and CV. Built with [Hugo](https://gohugo.io/) and a small theme of its own in `layouts/` and `assets/css/`.

## Layout

| Path | What it is |
| --- | --- |
| `content/cv.md` | The CV: the single source for the `/cv/` page, `cv.pdf` and `cv.docx` |
| `content/posts/` | Blog posts |
| `content/projects/` | Portfolio projects |
| `data/skills.toml` | The Skills & tools list on the home page. A skill links to its tag page when a post or project has a matching tag |
| `layouts/` | Templates. `_partials/sidebar.html` is the site menu; `_markup/render-heading.html` turns `### Role \| Date` into the CV's role-and-date line |
| `assets/css/` | `main.css` for the whole site (light and dark colours are the variables at the top), `cv.css` for the CV page (screen and print), `syntax.css` for code highlighting |
| `scripts/build-cv.sh` | Makes `cv.pdf` (headless Chrome prints `/cv/`) and `cv.docx` (pandoc) |

## Writing

```sh
hugo new content posts/my-post.md       # starts as a draft
hugo new content projects/my-project.md
hugo server -D                          # preview at http://localhost:1313/, drafts included
```

Set `draft: false` to publish.

### Projects

`hugo new content projects/my-project.md` creates a page from `archetypes/projects.md`. Fill in `title`, `description` (shown in lists), `tags`, and `repo` / `link` (shown as "Source code" / "Live site" buttons), then write under the three headings.

To include images, make the project a folder instead (a page bundle) and keep the images beside it:

```
content/projects/my-project/
├── index.md        # hugo new content projects/my-project/index.md
└── screenshot.png  # used in index.md as ![Screenshot](screenshot.png)
```

### Dark mode

The sidebar's toggle switches between light and dark and remembers the choice in the browser; until then the site follows the system setting. Printing (and so `cv.pdf`) is always light.

### Sidebar menu

The sidebar is built from `[menus.main]` in `hugo.toml`: add, remove or reorder entries there (`weight` sets the order). Posts and Projects only appear once they have a published page, and list their most recent pages underneath (`sidebarItems` in `[params]` sets how many). On narrow screens the sidebar becomes a top bar.

## Building

```sh
hugo --gc --minify              # site → public/
./scripts/build-cv.sh public    # adds public/cv.pdf and public/cv.docx
```

The CV script needs Hugo, pandoc, Python 3 and Chrome/Chromium (`CHROME=/path/to/browser` to choose one).

## Deploying

Pushing to `main` runs `.github/workflows/deploy.yml`, which builds the site and CV files and deploys to GitHub Pages. In the repository settings, Pages → Source must be set to **GitHub Actions**.
