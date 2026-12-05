# windows-toolbox

Everyday Windows fixes as plain `.cmd` files. Double-click them or run them from a terminal. No installs, nothing runs in the background, and the code is short enough to read before you run it.

| Script | What it does | Admin |
| --- | --- | :---: |
| `cleanup.cmd` | Clears user/system temp, Windows Update cache, crash dumps, error reports and the DirectX shader cache. `--dry-run` shows sizes only. | optional |
| `netfix.cmd` | Flush DNS → release/renew DHCP → reset Winsock → reset TCP/IP. Asks before doing anything and offers a restart at the end. | yes |
| `port.cmd` | `port 3000` shows which process is using a port. `port 3000 --kill` ends it. | no |
| `sysinfo.cmd` | One-screen specs: OS, CPU, RAM, GPU, disks, IP, uptime. `--copy` puts it on the clipboard. | no |
| `dev-setup.cmd` | Installs everything in `packages.txt` with winget and skips what's already installed. | no |

## Usage

```bat
cleanup --dry-run
cleanup

port 30120
port 5173 --kill

sysinfo --copy

dev-setup
dev-setup my-packages.txt
```

Put the folder on your `PATH` to call them from anywhere:

```bat
setx PATH "%PATH%;C:\tools\windows-toolbox"
```

## packages.txt

One winget ID per line. Lines starting with `#` are ignored. Find IDs with `winget search <name>`.

```
Git.Git
Microsoft.VisualStudioCode
OpenJS.NodeJS.LTS
```

## Safety

- `cleanup` only touches cache/temp locations. It doesn't empty the recycle bin or go near Downloads/Documents. Locked files are skipped.
- `netfix` keeps static IPs and custom DNS servers. You do need to restart afterwards.
- `port --kill` won't touch PID 0 or 4 (System).

## License

MIT
