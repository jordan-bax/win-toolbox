param(
	[parameter(
		Mandatory=$true,
		Position=0
	)]
	[string]$command,

	[Parameter(
		ValueFromRemainingArguments
	)]
    [string[]]$Arguments
)

$Dir = $PSScriptRoot
if ($command -eq "help" -or $command -eq "-h" -or $command -eq "--help" -or $command -eq "h") {
	$command = "lib"
	if ($Arguments.Count -eq 0) {
		$Arguments = @("help")
	}
	else {
		$newArguments = @("help")
		$newArguments += $Arguments
		$Arguments = $newArguments
		# $Arguments.Insert(0, "help")
	}
}
$ResolvedCommand = $Command
$RemainingArguments = @($Arguments)

while ((Test-Path (Join-Path $Dir $ResolvedCommand) -PathType Container) -and $RemainingArguments.Count -gt 0) {
	$Dir = Join-Path $Dir $ResolvedCommand
	$ResolvedCommand = $RemainingArguments[0]
	if ($RemainingArguments.Count -gt 1) {
		$RemainingArguments = $RemainingArguments[1..($RemainingArguments.Count - 1)]
	}
	else {
		$RemainingArguments = @()
	}
}

$ScriptPath = Join-Path $Dir "$ResolvedCommand.ps1"

if (!(Test-Path $ScriptPath)) {
    Write-Host "Unknown command: $Command" -ForegroundColor Red
    exit 1
}

if ($RemainingArguments) {
	& $ScriptPath @RemainingArguments | Out-Host
	exit $LASTEXITCODE
}
else {
	& $ScriptPath | Out-Host
	exit $LASTEXITCODE
}