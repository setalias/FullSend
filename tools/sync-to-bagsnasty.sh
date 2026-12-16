#!/bin/sh
# Copies FullSend into a BagsNasty checkout, the way BagsNasty has it built in:
#   Libs/FullSend                    (FullSend's own files and translations; no TOC, tests, media or engine copy)
# The kit and the engine are not copied: BagsNasty has its own.
# Records this commit in Libs/FullSend/SOURCE, which BagsNasty's CI checks the copy against (its
# tools/check-bundle.sh). Commit and push here first, so SOURCE names a pushed commit.
# Usage: tools/sync-to-bagsnasty.sh ../bagsnasty
set -eu
BN=${1:?usage: tools/sync-to-bagsnasty.sh <bagsnasty checkout>}
BN=$(cd "$BN" && pwd) # absolute, before the cd below
cd "$(dirname "$0")/.."
# The files BagsNasty loads, in load order.
FILES="Core.lua Mail.lua MailBox.lua Others.lua MailPanel.lua Settings.lua"
if [ "$BN" = "$(pwd)" ]; then
  echo "give the BagsNasty checkout, not this one" >&2
  exit 1
fi
if [ -n "$(git status --porcelain -- $FILES Locales)" ]; then
  echo "commit FullSend first: SOURCE must name a commit" >&2
  exit 1
fi
rm -rf "$BN/Libs/FullSend"
mkdir -p "$BN/Libs/FullSend/Locales"
# shellcheck disable=SC2086
cp $FILES "$BN/Libs/FullSend/"
cp Locales/*.lua "$BN/Libs/FullSend/Locales/"
git rev-parse HEAD > "$BN/Libs/FullSend/SOURCE"
echo "synced FullSend $(git rev-parse --short HEAD) into $BN"
