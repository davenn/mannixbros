#!/usr/bin/env bash
# Guardrail run before every deploy. Safe to run by hand: bash scripts/check-site.sh
#
# Everything in site/ is uploaded to mannixbros.com's folder on the hosting.
# This refuses a deploy with no home page, files that look like secrets or
# databases, symlinks, and PHP with a syntax error (which would break the page).

set -u
cd "$(dirname "$0")/.."

fail=0
err() {
    echo "ERROR  $1: $2"
    [ -n "${GITHUB_ACTIONS:-}" ] && echo "::error file=$1::$2"
    fail=1
}

[ -f site/index.html ] || err site/index.html "missing. The home page must exist"

shopt -s nocasematch
count=0
while IFS= read -r -d '' f; do
    count=$((count + 1))
    case "${f##*/}" in
        .env | .env.* | *.pem | *.key | id_rsa* | *.sql | *.sqlite | *.db)
            err "$f" "looks like a secret or a database. Never deploy it" ;;
    esac
done < <(find site -type f -print0)
shopt -u nocasematch

while IFS= read -r -d '' f; do
    err "$f" "symlinks are not deployed"
done < <(find site -type l -print0)

while IFS= read -r -d '' f; do
    if command -v php > /dev/null; then
        php -l "$f" > /dev/null 2>&1 || err "$f" "PHP syntax error: $(php -l "$f" 2>&1 | head -1)"
    else
        echo "note   $f: php is not installed here, so it wasn't linted (the deploy lints it)"
    fi
done < <(find site -type f -name '*.php' -print0)

if [ "$fail" -ne 0 ]; then
    echo "Site check FAILED. Nothing was deployed."
    exit 1
fi
echo "Site check passed ($count files in site/)."
