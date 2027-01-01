#!/usr/bin/env bash
# Updates the frozen tack pins (.tack/pins.toml) whose newest version has been
# out for a while, and leaves the others. Writes what moved, as Markdown, to
# the file given. Run by .github/workflows/update-frozen.yml.
#
# usage: update-frozen.sh SUMMARY
set -euo pipefail

summary=$1
min_days=7
lock=.tack/pins.lock.json
: >"$summary"

# shellcheck disable=SC2016 # Nix's ${n}, not the shell's
mapfile -t pins < <(nix eval --json --impure --expr '
  let pins = (builtins.fromTOML (builtins.readFile ./.tack/pins.toml)).inputs;
  in builtins.filter (n: pins.${n} ? frozen) (builtins.attrNames pins)' | jq -r '.[]')

field() { jq -r --arg pin "$1" ".[\$pin].$2 // empty" "$lock"; }

before=$(mktemp)
for pin in "${pins[@]}"; do
  cp "$lock" "$before"
  old=$(field "$pin" rev)
  nix run github:manic-systems/tack/v2.0.0 -- update "$pin"
  new=$(field "$pin" rev)
  if [[ $new == "$old" ]]; then
    echo "$pin: nothing new"
    continue
  fi

  owner=$(field "$pin" owner) repo=$(field "$pin" repo) tag=$(field "$pin" tag)
  # When GitHub says the release came out: a commit's own date can be made up.
  # Without a release, the commit's date is all there is.
  published=""
  if [[ -n $owner && -n $tag ]]; then
    published=$(gh api "repos/$owner/$repo/releases/tags/$tag" --jq .published_at || true)
  fi
  if [[ $published == 20* ]]; then
    at=$(date -d "$published" +%s)
  else
    at=$(field "$pin" lastModified)
  fi
  days=$((($(date +%s) - at) / 86400))
  if ((days < min_days)); then
    echo "$pin: ${tag:-$new} is $days days old; waiting"
    cp "$before" "$lock"
    continue
  fi

  if [[ -n $owner ]]; then
    changes="https://github.com/$owner/$repo/compare/$old...$new"
  else
    changes="$(field "$pin" url), \`$old\` to \`$new\`"
  fi
  echo "- **$pin** ${tag:-${new:0:12}}, $days days old: $changes" | tee -a "$summary"
done
