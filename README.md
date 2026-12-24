# bloodtop

A Linux terminal monitor written in [Blood](https://github.com/anomalyco/blood). Watch CPU, memory, disks and network traffic alongside a sortable process tree. Press Enter on a process to inspect its command, runtime, threads and I/O.

![Bloodtop showing CPU history, memory, disk activity, network traffic and a filtered process list in the default crimson theme](bloodtop.png)

## Run

Download the Linux x86-64 archive and checksum from [Releases](https://github.com/sauryagur/bloodtop/releases). Extract the archive and run `./bloodtop`. The release binary needs glibc 2.36 or later.

To install from source, install [just](https://just.systems/), Clang 16 or newer, and the standard Linux build tools.

```sh
git clone https://github.com/sauryagur/bloodtop.git
cd bloodtop
just install
bloodtop
```

The recipe builds bloodtop and installs it at `~/.local/bin/bloodtop`, creating the directory if needed. If `~/.local/bin` is outside your `PATH`, run `~/.local/bin/bloodtop` directly or add the directory to your shell's `PATH`. Use `just build` to keep the binary in the checkout and run it with `./bloodtop`.

The first build downloads Blood 0.0.21 with curl and verifies its SHA-256 checksum if Blood is missing. Set `BLOOD_CC` to use a specific Clang executable.

```sh
bloodtop -u 500          # refresh every 500 ms
bloodtop -p 2 -f nginx   # show matching processes
bloodtop --once          # print one snapshot and exit
bloodtop --help
```

Redirecting output also produces one snapshot. The process list can include command arguments. Check for sensitive values before sharing a capture.

## Controls

| Keys | Action |
| --- | --- |
| `?`, `Space`, `q` | Menu, pause, quit |
| `1` through `6` | Toggle CPU, memory, network, disk, processes and hardware |
| `0`, `!`, `@`, `#` | Full, compact, processes, system |
| `7`, `8`, `9` | Restore a custom preset. Save with `&`, `*`, `(` respectively |
| `[` / `]`, `l`, `u` | Resize the split, swap sides, move CPU to the bottom |
| `a`, `n`, `d` | Cycle cores, interfaces and disks |
| `+` / `-` | Increase or decrease the refresh interval |
| `/`, `Esc` | Filter, clear filter or go back |
| Up / Down, Enter | Select and inspect a process |
| Left / Right, `r` | Change sort field and reverse order |
| `t`, `b` | Toggle the tree and fold a branch |
| `T`, `K`, `S`, `C` | Terminate, kill, stop or continue |
| `x`, `N` | Send a numbered signal or set a nice value |
| `c`, `g`, `m`, `w` | Cycle colors, change graph style, toggle mouse, save settings |

Process actions require confirmation with `y` and normal Linux permissions. Signals use pidfds. Renicing checks process identity before calling `setpriority`, but Linux accepts only a numeric PID for this call.

## Layout and themes

The full dashboard needs at least 88 columns and 25 rows. Smaller terminals use a stacked view down to 64 by 12. Use `-t` for ASCII graphs. Settings live in `$XDG_CONFIG_HOME/bloodtop/config.json`, falling back to `~/.config/bloodtop/config.json`.

The default graphs use Unicode Braille to plot two samples per character and four vertical dots per row. The CPU chart uses a shared scale. User time including nice runs above the line, and system time including interrupts runs below it. Network downloads rise above the center line and uploads extend below it. Each direction scales independently. Press `g` to cycle through dots, blocks and ASCII.

The default palette pairs blood red with copper memory meters, plum network borders and rose highlights. Press `c` to cycle through Blood, Amber, Ocean, TTY, Orchid, Forest, Glacier and Eclipse. Press `w` to keep the selection.

Load a [btop](https://github.com/aristocratos/btop) theme with `./bloodtop --theme path/to/file.theme`, or put it next to the settings file as `current.theme`. The importer reads panel borders, meter backgrounds and separate gradients for CPU, temperature, memory, network, processes and GPU activity. It interpolates RGB channels at 101 levels. A midpoint splits the range in half. With only a start color, the entire ramp stays solid.

The GPU and power panel shows a load meter, engine activity, clock speed and battery status when available. RC6 is a sleep state and never counts as GPU load. Hardware readings depend on kernel drivers and permissions. Intel render and video estimates cover readable DRM clients discovered over multiple refreshes. AMD uses sysfs and hwmon. Proprietary NVIDIA support uses a bounded call to `/usr/bin/nvidia-smi` every five samples.

## Verify

[GitHub Actions CI](https://github.com/sauryagur/bloodtop/actions/workflows/ci.yml) runs on pull requests and pushes to `main`. It checks the code, builds and installs into a fresh directory, and runs the installed binary.

`just check` runs the compiler, linter and tests. `just bench` alternates five live sessions per program with btop, GNU time and util-linux script. Each runs for 5.4 seconds in a 100 by 32 terminal with one-second updates. CPU time includes startup. Peak RSS covers the monitor process. The programs display different amounts of detail.

On a 12-thread Linux x86-64 host we ran five sessions per monitor at each interval, rotating the order between rounds. Both used direct CPU sorting. The table shows medians and ranges from Linux `wait4` accounting, including startup. At 250 ms bloodtop rendered 22 updates per session and btop rendered 21 or 22.

| Refresh | Monitor | CPU time per session | Peak RSS |
| --- | --- | ---: | ---: |
| 1000 ms | bloodtop 0.5.0 | 52.4 ms (49.8–53.9) | 4,948 KiB (4,812–4,968) |
| 1000 ms | btop 1.3.2 | 124.6 ms (110.7–129.2) | 6,192 KiB (6,044–6,272) |
| 250 ms | bloodtop 0.5.0 | 148.2 ms (110.8–149.9) | 4,948 KiB (4,872–4,992) |
| 250 ms | btop 1.3.2 | 315.0 ms (211.6–323.0) | 6,132 KiB (5,956–6,196) |

## License

[MIT](LICENSE)
