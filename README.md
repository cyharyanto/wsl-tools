# wsl-tools

A small PowerShell module for inspecting and maintaining WSL2 distros from the Windows host.

> [!WARNING]
> `Optimize-WslVhdx` operates on the live `ext4.vhdx` files that hold your WSL distro filesystems. **Always back up important data inside your distros before running it** — at minimum copy your home directory, project repos, and any databases out, or use `wsl --export` to snapshot a full distro to a tarball.

> [!CAUTION]
> This software is provided "AS IS", without warranty of any kind, express or implied (see [LICENSE](LICENSE)). Tools that touch virtual disks can in rare cases corrupt them. **You are solely responsible for any data loss or system damage.** Read what each cmdlet does before running it; understand the steps; and keep backups.

## Cmdlets

| Cmdlet | What it does |
|---|---|
| `Get-WslDistro` | List installed distros with their state and vhdx paths. |
| `Get-WslDiskUsage` | Report each distro's vhdx size on the host, and optionally bytes used inside. |
| `Optimize-WslVhdx` | Reclaim space from a grown `ext4.vhdx` via diskpart. Self-elevates (UAC). |

## Requirements

- Windows 10 / 11 with WSL2
- Windows PowerShell 5.1 or PowerShell 7+
- Administrator rights for `Optimize-WslVhdx` (it will prompt via UAC)
- Pester 5+ for tests (optional)

## Installation

```powershell
git clone https://github.com/cyharyanto/wsl-tools.git
Import-Module .\wsl-tools\WslTools
```

## Usage

```powershell
Get-WslDistro
Get-WslDiskUsage -IncludeInside | Format-Table
Optimize-WslVhdx -Distribution Ubuntu -Verbose
```

See [`examples/`](examples/) for runnable scripts.

## Compacting: known gotcha

If Docker Desktop is running, the WSL VM auto-restarts within seconds of `wsl --shutdown` — Docker Desktop holds the VM up and keeps vhdx file handles open. The diskpart compact then fails with `file is being used by another process`. **Quit Docker Desktop fully** (tray icon -> Quit) before calling `Optimize-WslVhdx`. The cmdlet pre-flights this and aborts with a clear message; pass `-Force` to override.

## Notes on the `docker-desktop` distro

Docker Desktop registers a `docker-desktop` WSL distro whose registry path points at a small system vhdx (~100 MB). Docker stores its actual data in a separate `docker_data.vhdx` outside the standard WSL layout. This module reports only what the WSL registry exposes; manage Docker Desktop storage through Docker's own settings ("Resources -> Disk image size" / "Clean / Purge data").

## Execution policy

By default, Windows blocks unsigned PowerShell modules under `AllSigned` policy. To use this module on your machine, allow local scripts for your user:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

Or run a one-off session with `-ExecutionPolicy Bypass`.

## Tests

```powershell
Invoke-Pester ./tests                          # unit tests, mocked, fast
Invoke-Pester ./tests -TagFilter Integration   # real-WSL tests, opt-in
```

## License

MIT — see [LICENSE](LICENSE).
