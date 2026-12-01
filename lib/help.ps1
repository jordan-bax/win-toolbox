param(
    [string]$Path
)
$toolboxRoot = Split-Path -Parent $PSScriptRoot
$exclusionList = @('lib')
$exclusionList += '.git'
$colorList = @{
	'Directory' = 'Cyan'
	'subdirectory' = 'Cyan'
	'Command'   = 'Yellow'
	'File'      = 'Green'
}
. "$PSScriptRoot\ascii_color.ps1"
. "$PSScriptRoot\write.ps1"
function Get-CommandTree {
    param(
        [string]$Path,
        [string]$Prefix = "",
        [bool]$IsLast = $true
    )

    $items = Get-ChildItem -LiteralPath $Path -Force -ErrorAction SilentlyContinue |
        Where-Object {
            $_.Name -notin $exclusionList -and
            ($_.PSIsContainer -or $_.Extension -ieq '.ps1')
        } |
        Sort-Object @{ Expression = { $_.PSIsContainer }; Descending = $true }, Name

    for ($i = 0; $i -lt $items.Count; $i++) {
        $item = $items[$i]
        $isLastItem = $i -eq $items.Count - 1
        $branch = if ($isLastItem) { "+-- " } else { "|-- " }
        $color = if ($item.PSIsContainer) { $colorList['Directory'] } else { $colorList['File'] }

        # write-Host "$Prefix$branch$($item.Name)" -ForegroundColor $color $color
        # $item_color = (colorize $item  $color)

        if ($item.PSIsContainer) {
            Write-Output "#$Prefix$branch$(colorize $item.Name $color)"
            $childPrefix = $Prefix + $(if ($isLastItem) { "    " } else { "|   " })
            Get-CommandTree -Path $item.FullName -Prefix $childPrefix -IsLast $isLastItem
        }
        else {
            Write-Output "#$Prefix$branch$(colorize $([System.IO.Path]::GetFileNameWithoutExtension($item.Name)) $color)"
        }
    }
}

if (-not $Path) {
    $Path = $toolboxRoot
}
else {
    $Path = Join-Path -Path $toolboxRoot -ChildPath $Path
}
# $path = $toolboxRoot + "\" + $Path
if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
    Write-Host "Invalid path: $Path" -ForegroundColor Red
    exit 1
}
# Print top-level commands and nested command folders.
Get-CommandTree -Path $path
