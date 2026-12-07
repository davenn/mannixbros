# Mannix Bros

Small self-contained web apps. For now the site lives inside davenn.com, the
owner's brother's site, at **https://davenn.com/mannixbros.html**. It moves to
mannixbros.com later.

There is **no build step, no framework, no package manager**. What is in
`site/` is byte-for-byte what is served. Do not add a bundler, npm, a
`package.json` or a dependency of any kind unless asked.

## Layout

| Path | What it is |
|---|---|
| `site/mannixbros.html` | Home page, a grid of app cards → `davenn.com/mannixbros.html` |
| `site/mannixbros/<app>.html` | One file per app, HTML + CSS + JS inline → `davenn.com/mannixbros/<app>.html` |
| `site/mannixbros/<app>/...` | Images or other files one app needs, if any |
| `scripts/check-site.sh` | Guardrail that CI runs before every deploy. Not deployed |
| `.github/workflows/deploy.yml` | Push to `main` → check, then FTP upload of `site/` |
| `README.md` | The owner's how-to. Keep it short and non-technical |

## Making a new app

1. Create `site/mannixbros/<short-lowercase-name>.html`, one self-contained
   file. Start from `dice.html` and keep its shape: the theme stamp script at
   the top of `<head>`, the design tokens (`--page`, `--surface`,
   `--surface-2`, `--border`, `--text-primary`, `--text-secondary`,
   `--text-muted`, light and dark), DM Mono, the `← Mannix Bros` back link
   and theme button, and the page-view beacon script just before `</body>`.
2. Add a card for it at the **top** of the grid in `site/mannixbros.html`:
   emoji, name, one-line description, link `/mannixbros/<name>.html`.
3. Make it work well on a phone first. Most visits will be phones.
4. Run `bash scripts/check-site.sh` and fix anything it reports.

Deleting an app: delete its file (and folder, if any) and its card. The
deploy removes it from the server too.

## Rules: these protect davenn.com

The site shares a server folder and a browser origin with all of davenn.com's
apps. These rules keep a mistake here from breaking them.

- **Only `site/mannixbros.html` and files under `site/mannixbros/` may exist
  in `site/`.** Anything else uploads into davenn.com's own folder and can
  overwrite one of its apps (a `site/index.html` would replace davenn.com's
  home page). The check script enforces this.
- **No server-side code** (PHP, etc.), no `.htaccess`, no hidden files, while
  the site is on davenn.com. Apps keep data in the browser with
  `localStorage`. Apps that need a shared database or logins wait for
  mannixbros.com.
- **`localStorage` is shared with every davenn.com app**, some of which keep
  sign-in tokens there. Prefix every key with `mb_` (e.g. `mb_dice_history`).
  Never call `localStorage.clear()` or `sessionStorage.clear()`, and never
  read, change or remove a key without the `mb_` prefix.
- **No service worker and no web app manifest.** A service worker here would
  take over davenn.com's pages.
- **No secrets** (API keys, passwords, tokens) in any file. The repo is
  deployed with an FTP login kept only in GitHub's repository secrets.
- **Don't edit `.github/workflows/deploy.yml` or `scripts/check-site.sh`**
  unless asked. Never change `state-name` or `server-dir`, and never set
  `dangerous-clean-slate: true`. Any of these can delete davenn.com's files.
- Calling another site's API from the browser is fine if it needs no key.
  Anything that needs a key waits for mannixbros.com.

## Deploy

Pushing to `main` is the deploy: GitHub Actions runs the check and uploads
`site/`, live in about a minute.

When the user says **"deploy"**: run the check, commit, and get the commit
onto `main` (if you are working on another branch, merge it into `main` and
push `main`). Then confirm the Actions run passed, if you can see it, and give
the user the live link(s), e.g. `https://davenn.com/mannixbros/dice.html`.
Without "deploy" (or a clear equivalent), don't push to `main`.

If the check or the upload fails, nothing on the live site changed. Fix what
the log reports and push again. A failure at "Check FTP secrets are set" is
not fixable from code: the repo owner has to add the secrets.

## Later: mannixbros.com

Once the domain is set up on the hosting, the deploy will point at the new
site's own folder with its own FTP login, and the rules above relax (server
code and a database become possible). Until the owner makes that change, the
rules above stand.
