# Mannix Bros

Small self-contained web apps at **https://mannixbros.com**.

There is **no build step, no framework, no package manager**. What is in
`site/` is byte-for-byte what is served. Do not add a bundler, npm, a
`package.json` or a dependency of any kind unless asked.

## Layout

| Path | What it is |
|---|---|
| `site/index.html` | Home page, a grid of app cards → `mannixbros.com/` |
| `site/<app>.html` | One file per app, HTML + CSS + JS inline → `mannixbros.com/<app>.html` |
| `site/<app>/...` | Images or other files one app needs, if any |
| `site/logo-white.webp`, `site/logo-black.webp`, `site/favicon.svg`, `site/favicon.png`, `site/apple-touch-icon.png` | The logo, transparent: a white cube for dark mode and a dark one for light. The icons are made from it: the tab icon is transparent, a white cube on dark tab bars and a dark one on light (the SVG switches; the PNG, dark, is for browsers without SVG icons); the home-screen icon stays on black because phones fill transparency anyway |
| `site/api.php` | The server side of every app, in one file, on mannixbros.com's own database → `mannixbros.com/api.php?action=…` |
| `site/.htaccess` | Refuses every hidden file, above all `.env` |
| `.env` (server only) | The database login, beside `api.php` in the site's folder. Never in git: the owner keeps it in cPanel |
| `templates/app.html` | Starting point for a new app. Not deployed |
| `scripts/check-site.sh` | Guardrail that CI runs before every deploy. Not deployed |
| `.github/workflows/deploy.yml` | Push to `main` → check, FTP upload of `site/`, then confirm it's live |
| `README.md` | The owner's how-to. Keep it short and non-technical |

## Making a new app

1. Copy `templates/app.html` to `site/<short-lowercase-name>.html` and build
   the app in that one file. Keep the template's theme stamp at the top of
   `<head>`, its top bar (logo + "Mannix Bros" linking home, and the theme
   button), its tokens and its building blocks (`.panel`, `.btn`, inputs,
   `.big`).
2. Add a card for it at the **top** of the grid in `site/index.html`, in the
   shape shown in the comment there: name, one-line description, "Play →".
   Card colours rotate on their own, and the "Neat ideas coming soon" box
   hides itself once there is a card.
3. Make it work well on a phone first. Most visits will be phones.
4. Run `bash scripts/check-site.sh` and fix anything it reports.

Deleting an app: delete its file (and folder, if any) and its card. The
deploy removes it from the server too.

## Look

Everything follows the logo: a pixel-lettered cube with confetti in five
colours.

- **Two themes, dark by default** (the logo's own look). Dark: page
  `#0c0c0c`, white text and 2px white borders. Light: page `#f5f4f0`,
  near-black text and borders, white surfaces. The theme button on every
  page saves the choice in `localStorage['mb_theme']`, and the stamp script
  in `<head>` applies it before the page paints, so the whole site follows
  one choice. Use only the tokens, so both themes work; show
  `logo-white.webp` in dark and `logo-black.webp` in light.
- **Bright colours as text**: yellow, cyan and green are unreadable on white,
  so in light mode text that would be a confetti colour becomes
  `--text-primary` with the colour as a shadow or underline (see `.big` in
  the template and `.go` on the home page).
- **Confetti colours** are the only accents: red `#eb001d`, orange
  `#eb4b14`, yellow `#fdda00`, green `#26db6e`, cyan `#09bfdc` (the tokens
  `--red` … `--cyan`). Each app picks one as `--accent`.
- **Type**: Silkscreen (pixel font) for titles, buttons and big numbers,
  always at its regular weight: its bold fills in the M so it reads as an H.
  DM Mono for everything you read.
- **Pixel shapes**: square corners, hard offset shadows in a confetti colour
  (`6px 6px 0`), no blur, no gradients, no rounded corners.

## Rules

- **Data that stays on one device** (settings, a personal best) goes in
  `localStorage`, keys prefixed `mb_<app>_`.
- **Data that is shared or must outlast the device** (high scores, lists
  everyone sees, anything across phones) goes in **mannixbros.com's own
  MySQL database, through `site/api.php`**. That is the only database new
  apps use. Never connect to davenn.com's database, never call
  `davenn.com/api.php`, and never ask for its login.
- **How to add to `api.php`:** create the app's tables in the CREATE TABLES
  block, named with the app's prefix (`tips_scores`), and add its endpoints
  as guard clauses at column 0 in the APP ENDPOINTS section, also prefixed
  (`?action=tips_add`), each with a short comment above it saying what it is
  for. Use prepared statements for every value from a request. Pages call it
  with `fetch('/api.php?action=…')`.
- **Anything that writes is open to the whole internet.** Validate and cap
  every field's length, and cap how often one visitor can write (a table of
  recent writes per IP, checked before inserting), so nobody can flood the
  database. No sign-ins or passwords unless the user asks for them.
- **One server file.** Keep all server code in `site/api.php`; no other PHP
  files. The hosting is shared with davenn.com (the repo owner Davenn's
  site) on the same account, so PHP here could read that site's files:
  never read, include or list anything outside this site's folder, and
  never accept file uploads, without the user agreeing first.
- **The database must exist first.** Until the owner has created it and the
  `.env`, `api.php` answers 503 "The database is not set up yet." Check with
  `https://mannixbros.com/api.php?action=ping`, which answers `{"ok":true}`
  once it works. If it doesn't, tell the user the owner has to finish setup;
  it is not fixable from code.
- **No secrets** (API keys, passwords, tokens) in any file. The FTP login
  lives only in GitHub's repository secrets, the database login only in the
  server's `.env`. Never commit a `.env`; the site check refuses one.
- **Don't edit `.github/workflows/deploy.yml` or `scripts/check-site.sh`**
  unless asked. Never set `dangerous-clean-slate: true`: it empties the
  site's folder before uploading.
- Calling another site's API from the browser is fine if it needs no key.

## Deploy

Pushing to `main` is the deploy: GitHub Actions runs the check, uploads
`site/`, then confirms mannixbros.com serves the new home page. It takes
about a minute.

When the user says **"deploy"**: run the check, commit, and get the commit
onto `main` (if you are working on another branch, merge it into `main` and
push `main`). Then confirm the Actions run passed, if you can see it, and give
the user the live link(s), e.g. `https://mannixbros.com/tipsplit.html`. Without
"deploy" (or a clear equivalent), don't push to `main`.

If the run fails, read which step failed:
- **Check site files**: fix what it reports and push again. Nothing was uploaded.
- **Check FTP secrets are set** or **Upload site**: the FTP login in the repo
  secrets is wrong. Not fixable from code; tell the user the repo owner has
  to fix it.
- **Check it's live**: the files uploaded but the site doesn't show them yet.
  Right after the domain is set up that's DNS or HTTPS settling, so re-run it
  later. If it keeps failing, tell the user.
