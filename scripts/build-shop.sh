#!/usr/bin/env bash
# Builds and runs the shop program and writes the answer on the page of the run.  build-shop.sh "my program" | "all five steps"
set -uo pipefail
here=$PWD
rm -rf "$RATTLE_DIR/shop"; cp -r rattle/shop "$RATTLE_DIR/shop"
cd "$RATTLE_DIR"

build() {   # name, file
  cp "$2" shop/src/main.rt
  echo "::group::$1"
  bazel run --noshow_progress --ui_event_filters=-info //shop > "$HOME/answer.txt" 2>&1; code=$?
  cat "$HOME/answer.txt"; echo "exit $code"; echo "::endgroup::"
  { echo "### $1"; [ $code = 0 ] && echo "Rattle built it, and it ran:" || echo "Rattle said no, or the program stopped:"; echo '```'; tail -n 40 "$HOME/answer.txt"; echo '```'; } >> "$GITHUB_STEP_SUMMARY"
}

if [ "$1" = "all five steps" ]; then
  wrong=0
  for f in "$here"/rattle/steps/*.rt; do
    name=$(basename "$f" .rt); build "$name" "$f"
    case $name in 1-*|4-*) grep -q "doesn't prove" "$HOME/answer.txt" || wrong=1 ;; *) [ $code = 0 ] || wrong=1 ;; esac   # Rattle should refuse steps 1 and 4
  done
  [ $wrong = 0 ] && echo "All five steps did the same as in the video." || { echo "A step did something else than in the video."; exit 1; }
else
  build "my program" "$here/rattle/shop/src/main.rt"
  exit $code
fi
