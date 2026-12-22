#!/usr/bin/env bash
# Import the user stories and setup tasks in ./issues as GitHub issues.
# Usage: ./import-issues.sh OWNER/KaweLink [--dry-run]
set -euo pipefail

REPO="${1:-}"
MODE="${2:-}"
if [[ -z "$REPO" || "$REPO" != */* || ( -n "$MODE" && "$MODE" != "--dry-run" ) ]]; then
  echo "Usage: $0 OWNER/KaweLink [--dry-run]" >&2
  exit 1
fi

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/issues"

# Read a header field from an issue file
field() { tr -d '\r' < "$2" | sed -n "s/^$1: *//p" | head -n 1; }
# Everything after the second '---'
body() { tr -d '\r' < "$1" | awk 'n >= 2 { print } /^---$/ { n++ }'; }

if [[ "$MODE" == "--dry-run" ]]; then
  for f in "$DIR"/*.md; do
    echo "$(field title "$f") | $(field labels "$f") | $(field milestone "$f")"
  done
  exit 0
fi

command -v gh >/dev/null || { echo "Install the GitHub CLI: https://cli.github.com" >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Run 'gh auth login' first." >&2; exit 1; }
gh repo view "$REPO" >/dev/null || { echo "Cannot access $REPO" >&2; exit 1; }

echo "Creating labels..."
for f in "$DIR"/*.md; do
  field labels "$f" | tr ',' '\n'
done | sort -u | while IFS= read -r label; do
  case "$label" in
    "user-story")       color="1D76DB" ;;
    "priority: must")   color="D93F0B" ;;
    "priority: should") color="FBCA04" ;;
    "task")             color="5319E7" ;;
    *)                  color="C5DEF5" ;;
  esac
  gh label create "$label" --repo "$REPO" --color "$color" --force </dev/null
done

echo "Creating milestones..."
existing_milestones="$(gh api "repos/$REPO/milestones?state=all&per_page=100" --jq '.[].title' | tr -d '\r')"
for f in "$DIR"/*.md; do
  field milestone "$f"
done | sort -u | while IFS= read -r milestone; do
  [[ -z "$milestone" ]] && continue
  if ! grep -Fxq -- "$milestone" <<<"$existing_milestones"; then
    gh api "repos/$REPO/milestones" -f title="$milestone" --silent </dev/null
  fi
done

echo "Creating issues..."
existing_issues="$(gh issue list --repo "$REPO" --state all --limit 1000 --json title --jq '.[].title' | tr -d '\r')"
for f in "$DIR"/*.md; do
  title="$(field title "$f")"
  id="${title%%:*}"
  if grep -q "^$id:" <<<"$existing_issues"; then
    echo "Skip $id (already exists)"
    continue
  fi
  extra=()
  milestone="$(field milestone "$f")"
  [[ -n "$milestone" ]] && extra=(--milestone "$milestone")
  body "$f" | gh issue create --repo "$REPO" \
    --title "$title" \
    --label "$(field labels "$f")" \
    ${extra[@]+"${extra[@]}"} \
    --body-file -
  sleep 1   # stay clear of GitHub's rate limits
done

echo "Done."
