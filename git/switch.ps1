param(
	[Parameter(Mandatory=$true, Position=0)]
	[string]$Branch
)

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
	Write-Host 'Git is not installed or not available in the system PATH.' -ForegroundColor Red
	exit 1
}

if (-not (Test-Path -LiteralPath '.git' -PathType Container)) {
	Write-Host 'This directory is not a Git repository.' -ForegroundColor Red
	exit 1
}

$ConfigPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'config\shortcuts.json'
$ResolvedBranch = $Branch

if (Test-Path -LiteralPath $ConfigPath) {
	try {
		$shortcuts = (Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json).git.branches
		if ($null -ne $shortcuts) {
			$match = $shortcuts.PSObject.Properties | Where-Object Name -eq $Branch
			if ($match) {
				$ResolvedBranch = [string]$match.Value
			}
		}
	}
	catch {
		Write-Host "Could not read shortcut file: $($_.Exception.Message)" -ForegroundColor Red
		exit 1
	}
}

if ($ResolvedBranch -ne $Branch) {
	Write-Host "Short code '$Branch' resolves to '$ResolvedBranch'."
}

git switch $ResolvedBranch
exit $LASTEXITCODE
