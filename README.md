# bloodtop

A Linux terminal monitor written in [Blood](https://github.com/anomalyco/blood). Watch CPU, memory, disks and network traffic alongside a sortable process tree. Press Enter on a process to inspect its command, runtime, threads and I/O.

![Bloodtop showing CPU history, memory, disk activity, network traffic and a filtered process list in the default crimson theme](bloodtop.png)

## Run

Download the Linux x86-64 archive and checksum from [Releases](https://github.com/sauryagur/bloodtop/releases). Extract the archive and run `./bloodtop`. The release binary needs glibc 2.36 or later.

To build from source, install [just](https://just.systems/), Clang 16 or newer, and the standard Linux build tools.

```sh
git clone https://github.com/sauryagur/bloodtop.git
cd bloodtop
just build
./bloodtop
```

The first build downloads Blood 0.0.21 with curl and verifies its SHA-256 checksum if Blood is missing. Set `BLOOD_CC` to use a specific Clang executable.

```sh
./bloodtop -u 500          # refresh every 500 ms
./bloodtop -p 2 -f nginx   # show matching processes
./bloodtop --once          # print one snapshot and exit
./bloodtop --help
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

The default palette is blood red. Load a [btop](https://github.com/aristocratos/btop) theme with `./bloodtop --theme path/to/file.theme`, or put it next to the settings file as `current.theme`. The importer reads panel borders, meter backgrounds and separate gradients for CPU, temperature, memory, network, processes and GPU activity. It interpolates RGB channels at 101 levels. A midpoint splits the range in half. With only a start color, the entire ramp stays solid.

Hardware readings depend on kernel drivers and permissions. Intel render and video estimates cover readable DRM clients discovered over multiple refreshes. RC6 measures sleep residency. AMD uses sysfs and hwmon. Proprietary NVIDIA support uses a bounded call to `/usr/bin/nvidia-smi` every five samples.

## Verify

`just check` runs the compiler, linter and tests. `just bench` alternates five live sessions per program with btop, GNU time and util-linux script. Each runs for 5.4 seconds in a 100 by 32 terminal with one-second updates. CPU time includes startup. Peak RSS covers the monitor process. The programs display different amounts of detail.

For this comparison, six sessions of each release ran in rotating order on one Linux x86-64 host with 12 logical CPUs. Each session rendered six updates at the same size and interval as `just bench`. The table shows medians and ranges from Linux `wait4` accounting. Both monitors used direct CPU sorting.

| Monitor | CPU time per session | Peak RSS |
| --- | ---: | ---: |
| bloodtop 0.4.0 | 53.1 ms (44.0–57.3) | 4,974 KiB (4,896–5,012) |
| bloodtop 0.3.0 | 77.9 ms (74.7–78.5) | 4,922 KiB (4,832–5,084) |
| btop 1.3.2 | 123.3 ms (98.1–127.2) | 6,186 KiB (6,112–6,260) |

## License

[MIT](LICENSE)
