param (
	[parameter(
		Mandatory=$true,
		Position=0,
		HelpMessage ="The username of the user to add"
	)]
	[string]$username = "admin",
	[parameter(
		Mandatory=$true,
		Position=1,
		HelpMessage ="The password of the user to add"
	)]
	[string]$password = "admin",
	[parameter(
		Mandatory=$false,
		Position=2,
		HelpMessage ="The name of the user to add"
	)]
	[string]$name = "Admin",
	[parameter(
		Mandatory=$false,
		Position=3,
		HelpMessage ="The global role of the user to add"
	)]
	[string]$role = "DEV"
	)
. "$PSScriptRoot\hash.ps1"
. "$PSScriptRoot\..\lib\write.ps1"

$role = $role.ToUpperInvariant()

switch ($role) {
	"DEV" {
		[string]$global_role = "ROLE_DEV"
	}
	"ADMIN" {
		[string]$global_role = "ROLE_ADMIN"
	}
	"USER" {
		[string]$global_role = "ROLE_TALENT"
	}
	"TALENT" {
		[string]$global_role = "ROLE_TALENT"
	}
	default {
		[string]$global_role = "ROLE_TALENT"
	}
}

$hashed_password = hash_password -Password $password
if ($hashed_password -eq $null) {
	Write-Failure "Failed to hash password"
	exit 1
}
try {
	php bin/console doctrine:query:sql "INSERT INTO users (username, password, name, global_role, is_active, created_at) VALUES ('$username', '$hashed_password', '$name', '$global_role', 1, NOW())"
}
catch {
	Write-Failure "Failed to add user '$username': $_"
	exit 1
}
# php bin/console doctrine:query:sql "INSERT INTO users (username, password, name, global_role, is_active, created_at) VALUES ('$username', '$hashed_password', '$name', '$global_role', 1, NOW())"
write-Success "User '$username' added successfully with role '$global_role'"

# write-host "hash password:"  $hashed_password -separator "[]"
# $hash_password = $hashed_password[0]