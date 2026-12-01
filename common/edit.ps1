[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Path = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,

    [Alias('Executable')]
    [string]$CodeCommand = 'code',

    [switch]$ReuseWindow
)

if (-not (Test-Path -LiteralPath $Path)) {
    throw "Workspace path not found: $Path"
}

$Path = (Resolve-Path -LiteralPath $Path).Path
$arguments = @()

if (-not $ReuseWindow) {
    $arguments += '--new-window'
}

$arguments += '--'
$arguments += $Path

& $CodeCommand @arguments
