param(
	[Parameter(
		Mandatory=$true,
		Position=0,
		HelpMessage="The commit message for the git push"
	)]
	[string]$Message
)
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
	Write-Host "Git is not installed or not available in the system PATH." -ForegroundColor Red
	exit 1
}
if (-not (Test-Path -Path ".git" -PathType Container)) {
	Write-Host "This directory is not a git repository." -ForegroundColor Red
	exit 1
}
if (-not $Message) {
	Write-Host "Commit message is required." -ForegroundColor Red
	exit 1
}
write-Host "Committing and pushing changes with message: $Message"
git add .
git commit -m $Message
git push