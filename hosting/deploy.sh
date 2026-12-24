#!/bin/bash
# Copies each site's public/ folder from GitHub to its live folder. Runs every five minutes from cPanel's Cron Jobs.
# The copy that runs is ~/deploy.sh on the hosting. Changing this file in GitHub does not change that one.
# Files are added or replaced, never deleted. Replaced files are kept in ~/backups/<project>/<date-time>/.
export PATH=/usr/local/bin:/usr/bin:/bin GIT_TERMINAL_PROMPT=0
H=${DEPLOY_HOME:-/home/oasirble} OWNER=${DEPLOY_OWNER:-https://github.com/bobperyea-spec}
R=$H/repositories LIST=$R/bnbperyea-site/hosting/sites.txt STATUS=$H/bnbperyea.com/deploy-status.txt
exec 9>"$H/.deploy.lock"; flock -n 9 || exit 0
pull() { if [ -d "$R/$1/.git" ]; then git -C "$R/$1" pull -q --ff-only origin main; else git clone -q --depth 1 "$OWNER/$1" "$R/$1"; fi; }
pull bnbperyea-site
out=""
while read -r repo dir extra; do
  case "$repo" in ''|\#*) continue;; esac
  if ! [[ $repo =~ ^[a-z0-9][a-z0-9-]*$ && $dir =~ ^[a-z0-9][a-z0-9.-]*$ && $dir != *..* && ( $dir == *.* || $dir == public_html ) && -z $extra && -d $H/$dir ]]; then out+="$repo skipped: check its line in sites.txt"$'\n'; continue; fi
  if ! pull "$repo"; then out+="$repo could not be fetched from GitHub"$'\n'; continue; fi
  new=$(git -C "$R/$repo" rev-parse HEAD) mark=$R/$repo/.git/deployed
  if [ "$new" != "$(cat "$mark" 2>/dev/null)" ]; then
    if rsync -rc --no-perms --backup --backup-dir="$H/backups/$repo/$(date +%Y%m%d-%H%M)" "$R/$repo/public/" "$H/$dir/"; then echo "$new" > "$mark"; else out+="$repo copy failed"$'\n'; continue; fi
  fi
  out+="$repo ${new:0:7} live since $(date -r "$mark" '+%Y-%m-%d %H:%M %Z')"$'\n'
done < "$LIST"
printf '%s' "$out" | cmp -s - "$STATUS" || printf '%s' "$out" > "$STATUS"
