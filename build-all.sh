#!/usr/bin/env bash
# Recompile every standalone .tex in the repo with Homebrew's tectonic.
# Usage:
#   ./build-all.sh              # all documents
#   ./build-all.sh Cornell CV   # only paths matching any of the given words
# Files without \documentclass (e.g. \input fragments) are skipped.
# Each file is built in its own directory so relative figure paths work.

set -u
TECTONIC="$(command -v tectonic || echo "$(brew --prefix 2>/dev/null || echo /opt/homebrew)/bin/tectonic")"
[ -x "$TECTONIC" ] || { echo "tectonic not found; run: brew install tectonic" >&2; exit 1; }

ROOT="$(cd "$(dirname "$0")" && pwd)"
ok=0; failed=()

while IFS= read -r -d '' tex; do
    rel="${tex#"$ROOT"/}"
    if [ $# -gt 0 ]; then
        match=0
        for pat in "$@"; do [[ "$rel" == *"$pat"* ]] && match=1; done
        [ $match -eq 1 ] || continue
    fi
    grep -q '\\documentclass' "$tex" || continue

    # Skip (rather than fail) files that need a system font that is not installed,
    # e.g. PingFang TC on the Linux CI runner. Checked only when fontconfig is available.
    # The font may be set in a file the document pulls in with \input or \include
    # (e.g. MOE-Fellowship/common/preamble.tex), so those files are scanned too (one level).
    scan=("$tex")
    while IFS= read -r inc; do
        for cand in "$(dirname "$tex")/$inc" "$(dirname "$tex")/$inc.tex"; do
            [ -f "$cand" ] && scan+=("$cand")
        done
    done < <(grep -oE '\\(input|include)\{[^}]+\}' "$tex" | sed -E 's/.*\{([^}]+)\}$/\1/')
    missing=""
    if command -v fc-list >/dev/null 2>&1; then
        while IFS= read -r font; do
            fc-list : family | grep -qF "$font" || missing="$font"
        done < <(grep -ohE '\\set(CJK)?(main|sans|mono)font(\[[^]]*\])?\{[^}]+\}' "${scan[@]}" | sed -E 's/.*\{([^}]+)\}$/\1/')
    fi
    if [ -n "$missing" ]; then
        printf '%-60s skipped (font "%s" not installed)\n' "$rel" "$missing"; continue
    fi

    # Reproducible output: tectonic otherwise embeds the build time and a random /ID,
    # so every rebuild changes the PDF. Pin both to the .tex's last commit time.
    epoch=$(git -C "$ROOT" log -1 --format=%ct -- "$rel" 2>/dev/null)
    [ -n "$epoch" ] || epoch=$(date +%s)

    printf '%-60s ' "$rel"
    if log=$(cd "$(dirname "$tex")" && SOURCE_DATE_EPOCH="$epoch" "$TECTONIC" "$(basename "$tex")" 2>&1); then
        echo "ok"; ok=$((ok + 1))
    else
        echo "FAILED"; failed+=("$rel")
        echo "$log" | grep -iE 'error' | head -5 | sed 's/^/    /'
    fi
done < <(find "$ROOT" -name '*.tex' -not -path '*/.git/*' -print0 | sort -z)

echo
echo "Built: $ok   Failed: ${#failed[@]}"
for f in "${failed[@]+"${failed[@]}"}"; do echo "  - $f"; done
[ ${#failed[@]} -eq 0 ]
