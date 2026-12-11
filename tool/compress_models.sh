#!/usr/bin/env bash
# Draco-compresses every *.glb in assets/models/ in place using
# @gltf-transform/cli. Run from the project root:
#   bash tool/compress_models.sh
set -u
cd assets/models || exit 1

total_before=0
total_after=0
ok=0
fail=0

for f in *.glb; do
  before=$(stat -c%s "$f")
  total_before=$((total_before + before))

  # Output name MUST end in .glb so the CLI writes the binary GLB container.
  npx --yes @gltf-transform/cli draco "$f" "$f.compressed.glb" >/dev/null 2>&1
  if [ -f "$f.compressed.glb" ] && [ "$(head -c 4 "$f.compressed.glb")" = "glTF" ]; then
    after=$(stat -c%s "$f.compressed.glb")
    total_after=$((total_after + after))
    mv "$f.compressed.glb" "$f"
    ok=$((ok + 1))
    printf "OK   %-45s %8d KB -> %8d KB\n" "$f" $((before / 1024)) $((after / 1024))
  else
    rm -f "$f.compressed.glb"
    fail=$((fail + 1))
    printf "FAIL %-45s %8d KB\n" "$f" $((before / 1024))
  fi
done

printf '\nCompressed: %d, Failed: %d\n' "$ok" "$fail"
pct=$(( (total_before - total_after) * 100 / total_before ))
printf 'Total: %d KB -> %d KB (%d%% reduction)\n' \
  $((total_before / 1024)) $((total_after / 1024)) "$pct"
