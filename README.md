# Flipper WinSweep

A read-only Windows storage preview with a PowerShell terminal display. Version 2.3 estimates the size of your temporary folder and the default Chrome and Edge profile caches. It leaves cleanup decisions to you.

> Older versions could empty the Recycle Bin and clear event logs without a separate confirmation. Check that the script says **STORAGE PREVIEW v2.3** before using it.

## Reading the results

- **Total found** adds file lengths. The result is an estimate. Locked or inaccessible files may be skipped, and empty or missing folders can both report zero.
- The animation shows which folder is being measured. It does not show real disk activity or a percentage of files scanned.
- To choose files for removal, use **Settings → System → Storage** in Windows. The script does not remove files, stop services or clear logs.

The console window changes size, colours and title. Use a separate PowerShell window if you want to keep your current console layout.

[Review the script](clean.ps1) · [MIT license](LICENSE)
