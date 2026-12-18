#!/usr/bin/env bash
# One-time: protect main (PR required, `validate` check required, no force push)
# and enable auto-merge + delete-branch-on-merge. Requires `gh` authenticated
# as a repo admin. Usage: scripts/setup-branch-protection.sh [owner/repo]
set -euo pipefail
REPO="${1:-johnarleyburns/ponumika}"
gh api -X PATCH "repos/$REPO" -F allow_auto_merge=true -F delete_branch_on_merge=true \
  -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false >/dev/null
gh api -X PUT "repos/$REPO/branches/main/protection" --input - <<JSON
{
  "required_status_checks": { "strict": true, "contexts": ["validate"] },
  "enforce_admins": false,
  "required_pull_request_reviews": { "required_approving_review_count": 0 },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
JSON
echo "main protected on $REPO"
