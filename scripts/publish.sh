#!/usr/bin/env bash
# Überträgt dist/ auf cyon. Vorher wird der bisherige Stand gesichert; "rollback" stellt ihn wieder her.
set -euo pipefail
export RSYNC_RSH='ssh -i /home/runner/.ssh/cyon_deploy -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes'
remote=wandertl@s002.cyon.net
root=/home/wandertl/public_html/delegation
backup=/home/wandertl/delegation-backups/release-${GITHUB_RUN_ID}-${GITHUB_RUN_ATTEMPT}
if [[ ${1:-} == rollback ]]; then
  $RSYNC_RSH "$remote" "set -eu; cd '$root'; while IFS= read -r f; do rm -f -- \"\$f\"; done < '$backup/new-files'; if [ -s '$backup/existing' ]; then tar -xzf '$backup/previous.tar.gz'; fi"
  exit
fi
# Nur Dateien aus dist/ werden angefasst; unbekannte Dateien auf dem Server bleiben unberührt.
find dist -type f -printf '%P\n' > "$RUNNER_TEMP/deploy-files"
$RSYNC_RSH "$remote" "mkdir -p '$backup' '$root'"
rsync -rtz "$RUNNER_TEMP/deploy-files" "$remote:$backup/files"
$RSYNC_RSH "$remote" "set -eu; cd '$root'; : > '$backup/existing'; : > '$backup/new-files'; while IFS= read -r f; do if test -f \"\$f\"; then printf '%s\\n' \"\$f\" >> '$backup/existing'; else printf '%s\\n' \"\$f\" >> '$backup/new-files'; fi; done < '$backup/files'; if [ -s '$backup/existing' ]; then tar -czf '$backup/previous.tar.gz' -T '$backup/existing'; fi"
printf 'backup_ready=true\n' >> "$GITHUB_OUTPUT"
rsync -rtz --delay-updates --chmod=D755,F644 dist/ "$remote:$root/"
curl --fail --silent --show-error --retry 3 "https://delegation.wollebservices.ch/index.html?deployment=$GITHUB_SHA" -o "$RUNNER_TEMP/live-file"
cmp dist/index.html "$RUNNER_TEMP/live-file"
