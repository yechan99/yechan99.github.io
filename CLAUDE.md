# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Yechan Hwang's academic homepage (https://yechan99.github.io), built on the [al-folio](https://github.com/alshedivat/al-folio) Jekyll theme. The repo is a fork of the upstream template, so most files are unmodified theme code; the site-specific content lives in `_config.yml`, `_pages/about.md`, `_bibliography/papers.bib`, `_news/`, and `assets/img/`. Upstream docs remain in place: `INSTALL.md` (setup/deploy), `CUSTOMIZE.md` (how to add publications, news, projects, CV data), `FAQ.md`.

## Commands

The devcontainer already has Ruby, bundler, jekyll, node/prettier, and imagemagick (`convert`) on PATH.

```bash
bundle install                 # install gems (Gemfile.lock is gitignored and regenerated)
bundle exec jekyll serve       # local dev server, http://localhost:4000
./bin/entry_point.sh           # devcontainer's serve loop: port 8080, livereload, restarts on _config.yml change
bundle exec jekyll build       # production build into _site (bin/cibuild does exactly this)
npx prettier . --check         # formatting gate — CI fails the build on this
npx prettier . --write         # autofix
```

There are no tests. CI (`.github/workflows/`) runs: `prettier.yml` (formatting, blocking), `deploy.yml` (build + purgecss + push `_site` to `gh-pages`), `broken-links.yml` (lychee link check), and manual `axe.yml` / `lighthouse-badger.yml`.

Deployment is automatic: pushing to `master` triggers `deploy.yml`, which builds with `JEKYLL_ENV=production`, purges unused CSS via `purgecss.config.js`, and publishes `_site` to the `gh-pages` branch. `bin/deploy` is the manual equivalent.

## Architecture

Standard Jekyll layering, with the al-folio specifics that matter:

- **`_config.yml`** is the control panel. Most behavior is toggled here, not in code: the `enable_*` flags (masonry, math, darkmode, project categories, medium_zoom, progressbar), the `imagemagick:` block (responsive WebP generation), `scholar:` (jekyll-scholar bibliography settings, including which BibTeX keys are filtered out of rendered output), and `third_party_libraries:` — every CDN library with a pinned version and SRI hash, consumed by `_includes/scripts/*.liquid` and by `_plugins/download-3rd-party.rb`. Changing a library version means also updating its integrity hash.
- **Collections** (`_news`, `_projects`, `_posts`, `_pages`) render through `_layouts/*.liquid` and `_includes/*.liquid`. Blog is currently disabled in `_config.yml` (the `blog:` block is commented out), as are giscus comments and search.
- **Publications** come from `_bibliography/papers.bib` via jekyll-scholar. `_layouts/bib.liquid` renders each entry. Non-standard BibTeX keys drive the UI: `selected={true}` puts an entry on the homepage, `preview={foo.png}` adds a thumbnail (resolved against `assets/img/publication_preview/`), `annotation={...}` renders a footnote line, and `pdf`/`code`/`website`/etc. become buttons. All such keys must be listed in `filtered_bibtex_keywords` in `_config.yml` or they leak into the visible BibTeX. Author names matching `scholar.last_name`/`first_name` are auto-bolded.
- **Images** go through `_includes/figure.liquid`, not raw `<img>`. It strips the file extension and emits a `<source srcset>` pointing at `<path>-480.webp`, `-800.webp`, `-1400.webp` — files that jekyll-imagemagick generates at build time from originals under `assets/img/`. Consequences: the source image must live under an `input_directories` path from the `imagemagick:` config, and the `include.path` must carry its real extension (figure.liquid removes it). A broken srcset falls back via the `onerror` handler, so a missing image often shows up as a silently unstyled image rather than a build error. The recent `debugging images*` commit series was working through exactly this.
- **`_plugins/*.rb`** are small local Ruby extensions: `cache-bust.rb` (MD5 query strings for assets), `file-exists.rb` (a `file_exists` Liquid tag), `google-scholar-citations.rb`, `hide-custom-bibtex.rb`, `external-posts.rb`, `download-3rd-party.rb`.
- **CV** has two sources and `_layouts/cv.liquid` prefers the JSON one: if `assets/json/resume.json` loads (via jekyll-get-json into `site.data.resume`), it renders the JSON Resume includes under `_includes/resume/`; otherwise it falls back to `_data/cv.yml` with `_includes/cv/`. Currently unused: the template `_pages/cv.md` was removed, and the homepage links straight to `assets/pdf/CV_yechan.pdf`.
- **Styles** are SCSS under `_sass/`, entered through `assets/css/main.scss`. `_themes.scss` holds the light/dark CSS variables; `_variables.scss` holds the theme color.

## Conventions

- Prettier (with `@shopify/prettier-plugin-liquid`, `printWidth: 150`) formats `.liquid`, `.md`, `.scss`, `.yml`, `.js`. Run it before committing — CI blocks on it. `.prettierignore` exempts vendored/minified assets.
- Nav order and visibility on pages come from front matter `nav:` / `nav_order:`.
- News items in `_news/` use `inline: true` for the short one-line announcements shown on the homepage; `announcements.limit` in `_config.yml` caps how many appear.
- Vendored theme files (`assets/css/*.min.css`, `assets/js/`, `_sass/font-awesome/`, `_sass/tabler-icons/`) are third-party — don't hand-edit them.
