#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
if ! chibicc=$(command -v "${CHIBICC:-chibicc}"); then
  echo "Set CHIBICC to the path of the pinned chibicc executable." >&2
  exit 1
fi
gcc_version=$(gcc -dumpfullversion)
chibicc_hash=$(sha256sum "$chibicc" | cut -d' ' -f1)
profile=${BOE_PROFILE:-"$repo/configs/compiler_wrongcode_full_type_v1.json"}
output_root=${OUTPUT_ROOT:-"$repo/work"}
mkdir -p "$output_root"
out=$(mktemp -d "$output_root/chibicc-same-source.XXXXXX")
echo "Results: $out"

gcc -std=gnu11 -O0 -fno-pie -c "$here/driver.c" -o "$out/driver.o"
gcc_flags=(-std=gnu11 -O0 -fno-pie -fno-inline -fno-omit-frame-pointer)

run_case() {
  local id=$1 original="$here/$2" snippet="$here/$3" dir="$out/$1"
  mkdir "$dir"
  "$chibicc" "$original" -o "$dir/original.chibicc"
  gcc -std=c11 -O0 "$original" -o "$dir/original.gcc"
  "$dir/original.chibicc" | tee "$dir/original.chibicc.stdout"
  "$dir/original.gcc" | tee "$dir/original.gcc.stdout"

  "$chibicc" -c "$snippet" -o "$dir/chibicc.o"
  gcc "${gcc_flags[@]}" -c "$snippet" -o "$dir/gcc.o"
  for compiler in chibicc gcc; do
    gcc -no-pie "$out/driver.o" "$dir/$compiler.o" -o "$dir/$compiler.elf"
    "$dir/$compiler.elf" | tee "$dir/$compiler.stdout"
  done
  python3 "$repo/scripts/run_current_method.py" \
    --old-source "$snippet" --new-source "$snippet" \
    --old-binary "$dir/chibicc.elf" --new-binary "$dir/gcc.elf" \
    --old-compiler "chibicc sha256=$chibicc_hash, default code generation, GCC -no-pie link" \
    --new-compiler "GCC $gcc_version, ${gcc_flags[*]}, GCC -no-pie link" \
    --signature 'int(void)' --domain-profile-json "$profile" \
    --pair-id "$id" --out-dir "$dir/boe"
}

run_case global-init global-init.c global-init-snippet.c
run_case vla-sizeof-v2 vla-sizeof.c vla-sizeof-v2-snippet.c
