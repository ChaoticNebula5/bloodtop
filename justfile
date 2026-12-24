set shell := ["bash", "-euo", "pipefail", "-c"]

build:
    blood build -o bloodtop

check:
    blood check
    blood lint
    blood test

run: build
    ./bloodtop

bench: build
    #!/usr/bin/env bash
    set -euo pipefail
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    export XDG_CONFIG_HOME="$tmp" TERM=xterm-256color
    for round in {1..5}; do
        for app in 'btop -u 1000' ./bloodtop; do
            echo "$round $app"
            (sleep 2.4; printf q) | script -qec "stty rows 32 cols 100; env time -o '$tmp/time' -f '%U user %S system %M KiB peak' $app" /dev/null > "$tmp/out"
            grep -aiq 'pid' "$tmp/out"
            test "$(grep -ao 'CPU' "$tmp/out" | wc -l)" -ge 3
            cat "$tmp/time"
        done
    done
