#!/usr/bin/env bash
# Gets Rattle's source at one commit, a compiler that is already built from it (its fingerprint is checked), and Bazel, the build tool Rattle uses.
set -euo pipefail
grep -qw avx2 /proc/cpuinfo || { echo "Rattle needs a processor with AVX2, and this machine has none. Please run it again."; exit 1; }
sudo rm -rf /usr/share/dotnet /opt/ghc /usr/local/.ghcup /usr/local/lib/android /usr/share/swift   # makes room on the disk

work=$HOME/work-rattle src=$HOME/work-rattle/src
mkdir -p "$src" "$HOME/kept"
git init -q "$src"
git -C "$src" remote add origin https://github.com/anthropics/rattle.git
git -C "$src" fetch -q --depth 1 origin "$RATTLE_COMMIT"
git -C "$src" checkout -q --detach FETCH_HEAD
test "$(git -C "$src" rev-parse HEAD)" = "$RATTLE_COMMIT"

mkdir -p "$src/rattle/build"
gh release download rattle-3237c149 -R ranjanj1/blood-and-rattle-for-beginners -p rattle.zst -D "$work" --clobber
zstd -q -d "$work/rattle.zst" -o "$src/rattle/build/rattle"
echo "$RATTLE_SHA256  $src/rattle/build/rattle" | sha256sum -c
chmod 755 "$src/rattle/build/rattle"

sudo curl -fsSL -o /usr/local/bin/bazel https://github.com/bazelbuild/bazelisk/releases/download/v1.25.0/bazelisk-linux-amd64
sudo chmod +x /usr/local/bin/bazel
cat > "$HOME/.bazelrc" <<RC
startup --output_user_root=$work/bazel
startup --host_jvm_args=-Xmx1200m
common --repository_cache=$HOME/kept/repositories
common --disk_cache=$HOME/kept/disk
common --curses=no --color=no --show_progress_rate_limit=60
common --define=variant=faster
build --jobs=3
RC
echo "RATTLE_DIR=$src/rattle" >> "$GITHUB_ENV"
