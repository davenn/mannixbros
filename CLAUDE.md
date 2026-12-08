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
| `scripts/check-site.sh` | Guardrail that CI runs before every deploy. Not deployed |
| `.github/workflows/deploy.yml` | Push to `main` → check, FTP upload of `site/`, then confirm it's live |
| `README.md` | The owner's how-to. Keep it short and non-technical |

## Making a new app

1. Create `site/<short-lowercase-name>.html`, one self-contained file. Start
   from `dice.html` and keep its shape: the theme stamp script at the top of
   `<head>`, the design tokens (`--page`, `--surface`, `--surface-2`,
   `--border`, `--text-primary`, `--text-secondary`, `--text-muted`, light and
   dark), DM Mono, and the `← Mannix Bros` back link and theme button.
2. Add a card for it at the **top** of the grid in `site/index.html`: emoji,
   name, one-line description, link `/<name>.html`.
3. Make it work well on a phone first. Most visits will be phones.
4. Run `bash scripts/check-site.sh` and fix anything it reports.

Deleting an app: delete its file (and folder, if any) and its card. The
deploy removes it from the server too.

## Rules

- Prefer apps that keep their data in the browser (`localStorage`, keys
  prefixed `mb_`). That needs no server and can't break anything else.
- **Server code (PHP) and databases:** the hosting is shared with davenn.com,
  the repo owner Davenn's site, on the same account. PHP here could read that
  site's files, so ask the user before adding the first PHP file. Never read,
  include or list files outside this site's own folder, and never accept file
  uploads, without the user agreeing first. There is no database yet: the
  owner has to create one before any app can use it.
- **No secrets** (API keys, passwords, tokens) in any file. The FTP login
  lives only in GitHub's repository secrets.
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
the user the live link(s), e.g. `https://mannixbros.com/dice.html`. Without
"deploy" (or a clear equivalent), don't push to `main`.

If the run fails, read which step failed:
- **Check site files**: fix what it reports and push again. Nothing was uploaded.
- **Check FTP secrets are set** or **Upload site**: the FTP login in the repo
  secrets is wrong. Not fixable from code; tell the user the repo owner has
  to fix it.
- **Check it's live**: the files uploaded but the site doesn't show them yet.
  Right after the domain is set up that's DNS or HTTPS settling, so re-run it
  later. If it keeps failing, tell the user.
