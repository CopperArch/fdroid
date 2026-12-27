#!/usr/bin/env bash
# Add an app file to the source and publish: ./publish.sh app.apk versionCode ["what changed"]
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
[ -f config.yml ] || { echo "no config.yml (signing key settings)"; exit 1; }
if [ $# -ge 2 ]; then
  cp "$1" "repo/uk.sealnav_$2.apk"
  sed -i "s/^CurrentVersionCode: .*/CurrentVersionCode: $2/; /^CurrentVersion: /d" metadata/uk.sealnav.yml
  if [ -n "${3:-}" ]; then for l in en-US en-GB; do printf '%s' "$3" > "metadata/uk.sealnav/$l/changelogs/$2.txt"; done; fi
  # Keep the newest two versions
  ls repo/uk.sealnav_*.apk | sort -t_ -k2 -V | head -n -2 | xargs -r rm -f
fi
"${FDROID:-fdroid}" update --pretty
git add -A
git diff --cached --quiet || git -c user.name=CopperArch -c user.email=143160503+CopperArch@users.noreply.github.com commit -qm "Update apps"
git push -q origin main
