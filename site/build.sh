#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
output=${1:?Usage: bash site/build.sh OUTPUT_DIR [BASE_URL]}
base_url=${2:-/cookbook}

if [[ "$output" != /* ]]; then
  output="$repo_root/$output"
fi

cp "$repo_root/site/theme.css" "$output/static/css/custom-styles.css"
cp "$repo_root/site/theme.js" "$output/static/js/cookbook-theme.js"

script_tag="<script src=\"${base_url}/static/js/cookbook-theme.js\"></script>"
shopt -s globstar nullglob
html_files=("$output"/**/*.html)
if ((${#html_files[@]} == 0)); then
  printf 'No generated HTML files found in %s\n' "$output" >&2
  exit 1
fi

SCRIPT_TAG="$script_tag" perl -0pi -e '
  s/<html lang="en"/<html lang="en" data-preview-theme="ledger"/;
  s|</body>|$ENV{SCRIPT_TAG}\n</body>|;
' "${html_files[@]}"
