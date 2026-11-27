# Configure suggestions for this toolbox session
# Load PSReadLine if available
$ToolboxPath = $PSScriptRoot

# PSReadLine configuration
if (Get-Module -ListAvailable -Name PSReadLine) {

    Import-Module PSReadLine -ErrorAction SilentlyContinue

    $parameters = (Get-Command Set-PSReadLineOption).Parameters

    if ($parameters.ContainsKey('PredictionSource')) {
        Set-PSReadLineOption -PredictionSource History
    }

    if ($parameters.ContainsKey('PredictionViewStyle')) {
        Set-PSReadLineOption -PredictionViewStyle InlineView
    }
}

# Load Symfony commands
$SymfonyPath = [System.IO.Path]::GetFullPath(
    (Join-Path $ToolboxPath "..\symfony")
)

if (Test-Path $SymfonyPath) {
    Get-ChildItem -Path $SymfonyPath -Filter "*.ps1" -File |
        ForEach-Object {
            . $_.FullName
        }
}
else {
    Write-Warning "Symfony folder not found: $SymfonyPath"
}

# Get-ChildItem "$ToolboxPath/functions/*.ps1" |
#     ForEach-Object {
#         . $_.FullName
#     }