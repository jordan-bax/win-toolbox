function hash_password {
	param (
		[Parameter(Mandatory=$true)]
		[string]$Password
	)

	$phpCommand = "php bin/console security:hash-password '$Password' 'App\Entity\User'"
	$hashedPassword = Invoke-Expression $phpCommand
	foreach ($line in $hashedPassword) {
		if ($line -match "Password hash (.+)") {
			$hashedPassword = $matches[1]
			$hashedPassword = $hashedPassword.Trim(' ')
			return $hashedPassword
		}
	}
	return $null
}