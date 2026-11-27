#!/usr/bin/env bash
# Builds the GitHub Pages site: the Karate report and a landing page with the totals.
# Expects the report in downloads/karate-report (the CI artifact).
set -euo pipefail

source_dir="downloads/karate-report"
site="site"
mkdir -p "$site"

summary="No report for this run."
if [[ -f "$source_dir/karate-summary.html" ]]; then
  cp -r "$source_dir" "$site/karate"

  # Totals from the Cucumber JSON files Karate writes for each feature
  if compgen -G "$source_dir/*.json" > /dev/null; then
    summary="$(jq -s -r '
      [ .[] | arrays | .[] | .elements[]? | select(.type == "scenario") ] as $scenarios
      | ($scenarios | length) as $total
      | ([ $scenarios[] | select([ .steps[]?.result.status ] | index("failed")) ] | length) as $failed
      | "\($total - $failed) of \($total) scenarios passed · \($failed) failed"
    ' "$source_dir"/*.json)"
  else
    summary="Report"
  fi
fi

run_info="#${GITHUB_RUN_NUMBER:-local} · $(date -u '+%Y-%m-%d %H:%M UTC') · $(echo "${GITHUB_SHA:-local}" | cut -c1-7)"
sed -e "s|RUN_INFO|$run_info|" -e "s|SUMMARY|$summary|" report/index.html > "$site/index.html"
touch "$site/.nojekyll"
echo "Site built:" && ls -la "$site"
