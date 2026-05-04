# Tests

Pester 5+ test suite. Two layers:

- **Unit tests** — pure-logic tests with mocked registry, file system, and `wsl.exe`. Run anywhere, in seconds, no admin or WSL needed.
- **Integration tests** — tagged `Integration`, default-skipped. Hit the real WSL state on the host machine. Read-only (`Get-WslDistro`, `Get-WslDiskUsage`); the destructive `Compact-WslVhdx` is intentionally not covered here.

## Running

From the repo root:

```powershell
# Unit tests only (default)
Invoke-Pester ./tests

# Integration tests (real WSL state)
Invoke-Pester ./tests -TagFilter Integration

# Everything
Invoke-Pester ./tests -TagFilter '*'
```

## Requirements

```powershell
Install-Module Pester -MinimumVersion 5.0 -Scope CurrentUser
```
