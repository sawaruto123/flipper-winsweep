# ================================================================
#  W I N S W E E P  //  STORAGE PREVIEW v2.3
#  github.com/sawaruto123/flipper-winsweep
#  Compatible with PowerShell 5+
# ================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
$Host.UI.RawUI.WindowTitle = "WINSWEEP // STORAGE PREVIEW v2.3"

try {
    $sz = $Host.UI.RawUI.WindowSize; $sz.Width = 90; $sz.Height = 46
    $Host.UI.RawUI.WindowSize = $sz
    $bf = $Host.UI.RawUI.BufferSize; $bf.Width = 90
    $Host.UI.RawUI.BufferSize = $bf
} catch {}
$Host.UI.RawUI.BackgroundColor = "Black"
$Host.UI.RawUI.ForegroundColor = "Green"
Clear-Host

# ── Pre-define all special chars as strings ──────────────────────
$FILL  = [string][char]0x2588   # █
$SHADE = [string][char]0x2592   # ▒
$PIPE  = [string][char]0x2502   # │
$DBL   = [string][char]0x2550   # ═
$SNG   = [string][char]0x2500   # ─

# ── Write helpers ────────────────────────────────────────────────
function W($t, $c="Green")  { Write-Host $t -ForegroundColor $c -NoNewline }
function WL($t, $c="Green") { Write-Host $t -ForegroundColor $c }
function NL  { Write-Host "" }
function HR  { WL ("  " + ($script:DBL * 86)) "DarkGreen" }
function HR2 { WL ("  " + ($script:SNG * 86)) "DarkGreen" }

# ── Glitch effect ────────────────────────────────────────────────
function Glitch($final, $color="Green", $cycles=7) {
    $chars = "!@#%^&*<>?/\|~0123456789ABCDEF"
    $pos = $Host.UI.RawUI.CursorPosition
    for ($i = 0; $i -lt $cycles; $i++) {
        $fake = -join ((1..$final.Length) | ForEach-Object { $chars[(Get-Random -Max $chars.Length)] })
        $Host.UI.RawUI.CursorPosition = $pos
        W $fake "DarkGreen"
        Start-Sleep -Milliseconds 40
    }
    $Host.UI.RawUI.CursorPosition = $pos
    WL $final $color
}

# ── Format bytes ─────────────────────────────────────────────────
function Format-Size([long]$bytes) {
    if (!$bytes -or $bytes -le 0) { return "0 B" }
    if ($bytes -ge 1GB) { return "{0:N2} GB" -f ($bytes / 1GB) }
    if ($bytes -ge 1MB) { return "{0:N1} MB" -f ($bytes / 1MB) }
    if ($bytes -ge 1KB) { return "{0:N0} KB" -f ($bytes / 1KB) }
    return "$bytes B"
}

# ── Folder helpers ───────────────────────────────────────────────
function Get-FolderSize($path) {
    if (-not (Test-Path $path)) { return [long]0 }
    try {
        $sum = (Get-ChildItem $path -Recurse -Force -ErrorAction SilentlyContinue |
                Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        if ($sum) { return [long]$sum } else { return [long]0 }
    } catch { return [long]0 }
}

# ── Progress bar ─────────────────────────────────────────────────
function Show-Bar($label, [int]$pct, [long]$measured, $color="Green", $done=$false) {
    $barW   = 34
    $filled = [int][math]::Round($barW * $pct / 100)
    $empty  = $barW - $filled
    $bar    = ($script:FILL * $filled) + ($script:SHADE * $empty)
    $lpad   = " " * [math]::Max(0, (20 - $label.Length))
    $sizeStr = if ($done -and $measured -gt 0) { Format-Size $measured }
               elseif ($done) { "empty or unavailable" }
               else { "scanning..." }
    $line = "  {0}{1} {2}{3}{4} {5,4}%  {6}" -f $label, $lpad, $script:PIPE, $bar, $script:PIPE, $pct, $sizeStr
    Write-Host "`r$line" -ForegroundColor $color -NoNewline
}

function Run-Step($label, $color="Green", [scriptblock]$action) {
    $frames = @(0,8,18,30,45,60,74,85,93,98,100)
    foreach ($p in $frames) {
        Show-Bar $label $p 0 $color $false
        Start-Sleep -Milliseconds (Get-Random -Min 50 -Max 130)
    }
    [long]$measured = 0
    try { $measured = [long](& $action) } catch {}
    Show-Bar $label 100 $measured $color $true
    Write-Host ""
    return $measured
}

# ════════════════════════════════════════════════════════════════
#  BOOT SEQUENCE
# ════════════════════════════════════════════════════════════════
Clear-Host
NL
WL "  __    __ ___ _  _ _____      __ ___ ___ ___" "Green"
WL "  \ \  / /|_ _| \| / __\ \    / /| __| __| _ \" "Green"
WL "   \ \/ /  | || .  \__ \\ \/\/ / | _|| _||  _/" "Green"
WL "    \__/  |___|_|\_|___/ \_/\_/  |___|___|_|  " "DarkGreen"
NL
HR
W  "  STORAGE PREVIEW " "Cyan"; W "v2.3" "Green"
W  "   //   " "DarkGray"; W "FLIPPER ZERO" "Green"
W  "   //   " "DarkGray"
WL "CACHE REVIEW" "DarkGreen"
HR
NL

Start-Sleep -Milliseconds 200

WL "  READ ONLY | Cache size estimates. No files will be deleted." "Cyan"
NL
[long]$total = 0
$steps = @(
    @{ label="USER TEMP"; color="Green"; code={ Get-FolderSize $env:TEMP } },
    @{ label="CHROME CACHE"; color="Yellow"; code={ Get-FolderSize "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache" } },
    @{ label="EDGE CACHE"; color="Yellow"; code={ Get-FolderSize "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache" } }
)

foreach ($step in $steps) {
    [long]$measured = Run-Step $step.label $step.color $step.code
    $total += $measured
    $tag    = if ($measured -gt 0) { "FOUND " } else {  "EMPTY?" }
    $tagCol = if ($measured -gt 0) { "Green"  } else { "DarkGray" }
    W "  [$tag] " $tagCol
    W "$($step.label)" "DarkGray"
    W (" " * [math]::Max(1, (16 - $step.label.Length))) "DarkGray"
    WL (Format-Size $measured) "White"
    Start-Sleep -Milliseconds 60
}

NL; HR; NL

# ════════════════════════════════════════════════════════════════
#  SUMMARY
# ════════════════════════════════════════════════════════════════
WL "  [COMPLETE]  Estimate finished." "Green"
NL

[long]$display  = 0
$ticks          = 50
[long]$stepSize = [math]::Max(1, [long]($total / $ticks))

for ($i = 0; $i -lt $ticks; $i++) {
    $display = [long][math]::Min($total, $display + $stepSize)
    $pct     = if ($total -gt 0) { [int]($display * 40 / $total) } else { 40 }
    $bar     = ($FILL * $pct) + ($SHADE * (40 - $pct))
    $pos     = $Host.UI.RawUI.CursorPosition
    W "  TOTAL FOUND  $PIPE" "DarkGray"; W $bar "Green"; W "$PIPE  " "DarkGray"; W (Format-Size $display) "Cyan"
    $Host.UI.RawUI.CursorPosition = $pos
    Start-Sleep -Milliseconds 22
}
$bar = $FILL * 40
W "  TOTAL FOUND  $PIPE" "DarkGray"; W $bar "Green"; W "$PIPE  " "DarkGray"; WL (Format-Size $total) "Cyan"

NL

WL "  Estimated file sizes only. No files have been removed." "Cyan"
WL "  To review removal options, open Windows Settings > System > Storage." "Gray"
