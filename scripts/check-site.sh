#!/usr/bin/env bash
# Guardrail run before every deploy. Safe to run by hand: bash scripts/check-site.sh
#
# Everything in site/ is uploaded into davenn.com's web root, the same folder
# that holds every davenn.com app. A file with the wrong name would overwrite
# one of them (a site/index.html would replace davenn.com's home page), so only
# these may exist in site/:
#
#   site/mannixbros.html     the home page   -> davenn.com/mannixbros.html
#   site/mannixbros/...      everything else -> davenn.com/mannixbros/...
#
# While the site lives on davenn.com it is also refused: server-side code
# (PHP and friends), hidden files (.htaccess, .user.ini), symlinks, and code
# that would wipe or hijack the other davenn.com apps in the visitor's browser.
#
# This is a seatbelt against accidents, not a lock: anyone who can push can
# edit it. It relaxes when the site moves to mannixbros.com.

set -u
cd "$(dirname "$0")/.."

fail=0
err() {
    echo "ERROR  $1: $2"
    [ -n "${GITHUB_ACTIONS:-}" ] && echo "::error file=$1::$2"
    fail=1
}

[ -f site/mannixbros.html ] || err site/mannixbros.html "missing. The home page must exist"

shopt -s nocasematch
count=0
while IFS= read -r -d '' f; do
    count=$((count + 1))
    case "$f" in
        site/mannixbros.html | site/mannixbros/*) ;;
        *) err "$f" "not allowed here. Put it in site/mannixbros/ (anything else in site/ lands in davenn.com's own folder)"; continue ;;
    esac
    case "/$f" in
        */.*) err "$f" "hidden files (.htaccess, .user.ini, ...) are not deployed" ;;
    esac
    case "$f" in
        *.php | *.php[0-9] | *.phtml | *.phar | *.cgi | *.pl | *.py | *.rb | *.sh | *.env)
            err "$f" "no server-side code while the site is on davenn.com. Save data in the browser (localStorage, mb_ keys)" ;;
    esac
done < <(find site -mindepth 1 \( -type f -o -type l \) -print0)
shopt -u nocasematch

while IFS= read -r -d '' f; do
    err "$f" "symlinks are not deployed"
done < <(find site -type l -print0)

# Pages here share the browser origin (and so localStorage and service
# workers) with every davenn.com app, some of which keep sign-in tokens.
scan() {  # scan <regex> <message>
    local hit
    while IFS= read -r hit; do
        err "${hit%%:*}:$(echo "$hit" | cut -d: -f2)" "$2"
    done < <(grep -rnE --include='*.html' --include='*.js' "$1" site 2>/dev/null)
}
scan '(local|session)Storage\.clear[[:space:]]*\(' \
     "clears saved data for every app on davenn.com. Remove only your own mb_ keys"
scan 'serviceWorker\.register' \
     "a service worker here would take over davenn.com's pages"

if [ "$fail" -ne 0 ]; then
    echo "Site check FAILED. Nothing was deployed."
    exit 1
fi
echo "Site check passed ($count files in site/)."
