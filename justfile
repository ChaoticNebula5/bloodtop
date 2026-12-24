set shell := ["bash", "-euo", "pipefail", "-c"]

export PATH := justfile_directory() + "/.tools:" + justfile_directory() + "/.tools/usr/bin:" + env("PATH")

[private]
_deps:
    #!/usr/bin/env bash
    set -euo pipefail
    mkdir -p .tools
    if ! command -v blood >/dev/null; then
        archive=blood-0.0.21-linux-x86_64.tar.gz
        curl -fLsS --retry 3 "https://github.com/anomalyco/blood/releases/download/v0.0.21/$archive" -o ".tools/$archive"
        echo "d04da5052614a835d88a8b8f8e6a49d1a0351bdb8d20b0428f71d397247ab53c  .tools/$archive" | sha256sum -c -
        tar -xzf ".tools/$archive" -C .tools blood std-store
    fi
    if [[ -z ${BLOOD_CC:-} ]] && ! command -v clang >/dev/null; then
        for version in {23..16}; do
            if path=$(command -v "clang-$version"); then
                ln -sf "$path" .tools/clang
                exit 0
            fi
        done
        if command -v apt-get >/dev/null && /sbin/ldconfig -p | grep 'libclang-cpp.so.19' >/dev/null; then
            cd .tools
            apt-get download clang-19
            dpkg-deb -x clang-19_*.deb .
            ln -sf usr/bin/clang-19 clang
        else
            echo 'Install Clang 16 or newer, or set BLOOD_CC to its path.' >&2
            exit 1
        fi
    fi

build: _deps
    blood build -o bloodtop

check: _deps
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
    mkdir -p "$tmp/btop"
    printf 'proc_sorting = "cpu direct"\nshown_boxes = "cpu mem net proc"\n' > "$tmp/btop/btop.conf"
    if ! type -P time >/dev/null && command -v apt-get >/dev/null; then
        (cd "$tmp" && apt-get download time && dpkg-deb -x time_*.deb .)
        export PATH="$tmp/usr/bin:$PATH"
    fi
    for round in {1..5}; do
        for app in 'btop -u 1000' ./bloodtop; do
            echo "$round $app"
            (sleep 5.4; printf q) | script -qec "stty rows 32 cols 100; env time -o '$tmp/time' -f '%U user %S system %M KiB peak' $app" /dev/null > "$tmp/out"
            grep -aiq 'pid' "$tmp/out"
            test "$(grep -ao 'CPU' "$tmp/out" | wc -l)" -ge 6
            cat "$tmp/time"
        done
    done

install: build
    install -Dm755 bloodtop "$HOME/.local/bin/bloodtop"
