# Add the script directory to the PATH environment variable
$base_dir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$parent_dir = Split-Path -Parent $base_dir

Write-Host "Adding script parent directory to PATH: $parent_dir"

$pathEntries = @($env:PATH -split ';' | ForEach-Object { $_.TrimEnd('\') })
$parentDirNormalized = $parent_dir.TrimEnd('\')

if ($pathEntries -notcontains $parentDirNormalized) {
	$env:PATH += "$parent_dir;" 
	Write-Host "Added script parent directory to PATH: $parent_dir"
}
else {
	Write-Host "Script parent directory is already in PATH: $parent_dir"
}