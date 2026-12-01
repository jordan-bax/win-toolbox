param(
	[Parameter(Mandatory=$true, Position=0)]
	[string]$ShortCode
)

$ConfigPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'config\shortcuts.json'

if (-not (Test-Path -LiteralPath $ConfigPath)) {
	Write-Host "Shortcut file not found: $ConfigPath" -ForegroundColor Red
	exit 1
}

try {
	$locations = (Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json).git.locations
	$match = $locations.PSObject.Properties | Where-Object Name -eq $ShortCode
}
catch {
	Write-Host "Could not read shortcut file: $($_.Exception.Message)" -ForegroundColor Red
	exit 1
}

if (-not $match) {
	Write-Host "Unknown location short code: $ShortCode" -ForegroundColor Red
	exit 1
}

$Path = [Environment]::ExpandEnvironmentVariables([string]$match.Value)
if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
	Write-Host "Location does not exist: $Path" -ForegroundColor Red
	exit 1
}

Set-Location -LiteralPath $Path
Write-Host "Location: $PWD"
