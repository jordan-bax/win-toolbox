param(
	# [parameter(
	# 	# Mandatory=$true,
	# 	Position=0
	# )]
	[string]$command,
    [string]$Name = "World",
	[string]$end
)
. "$PSScriptRoot\lib\ascii_color.ps1"
[string]$Greeting = "Hello"
write-Host "$Greeting, $Name$end!"
$test = colorize -Message "location: $pwd" "blue"
write-output $test

$ESC = [char]27
write-Host "Command: $command"
Write-Host "$ESC[31mRed text$ESC[0m"
Write-Host "$ESC[32mGreen text$ESC[0m"
Write-Host "$ESC[1;34mBold blue text$ESC[0m"
Write-Host "${ESC}[31mRed text${ESC}[0m"