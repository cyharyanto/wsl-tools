# Examples

Runnable scripts that import the module and demonstrate common workflows.

| Script | What it does |
|---|---|
| [`Get-DiskUsageReport.ps1`](Get-DiskUsageReport.ps1) | Print a sorted disk usage table for all distros. Use `-IncludeInside` to also report what's actually used inside each. |
| [`Compact-LargestDistro.ps1`](Compact-LargestDistro.ps1) | Find the distro with the most reclaimable space and compact it. |

## Running

From the repo root:

```powershell
.\examples\Get-DiskUsageReport.ps1
.\examples\Get-DiskUsageReport.ps1 -IncludeInside
.\examples\Compact-LargestDistro.ps1
```
