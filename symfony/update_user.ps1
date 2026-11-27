param (
	[Parameter(
		Mandatory=$true,
		Position=0,
		HelpMessage="The username of the user to update"
	)]
	[string]$username,

	[Parameter(
		Mandatory=$false,
		Position=1,
		HelpMessage="The new password of the user"
	)]
	[string]$password,

	[Parameter(
		Mandatory=$false,
		Position=2,
		HelpMessage="The new name of the user"
	)]
	[string]$name,

	[Parameter(
		Mandatory=$false,
		Position=3,
		HelpMessage="The new global role of the user"
	)]
	[string]$role
)

. "$PSScriptRoot\hash.ps1"
. "$PSScriptRoot\..\lib\write.ps1"

function Escape-SqlString($Value) {
	return $Value.Replace("'", "''")
}

$updates = [System.Collections.Generic.List[string]]::new()

if ( -not [string]::IsNullOrWhiteSpace($password) -and $PSBoundParameters.ContainsKey("password")) {
	$hashed_password = hash_password -Password $password
	if ($null -eq $hashed_password) {
		Write-Failure "Failed to hash password"
		exit 1
	}
	$updates.Add("password = '$(Escape-SqlString $hashed_password)'")
}

if ( -not [string]::IsNullOrWhiteSpace($name) -and $PSBoundParameters.ContainsKey("name")) {
	$updates.Add("name = '$(Escape-SqlString $name)'")
}

if ($PSBoundParameters.ContainsKey("role")) {
	$role = $role.ToUpperInvariant()

	switch ($role) {
		"DEV" {
			$global_role = "ROLE_DEV"
		}
		"ADMIN" {
			$global_role = "ROLE_ADMIN"
		}
		"USER" {
			$global_role = "ROLE_TALENT"
		}
		"TALENT" {
			$global_role = "ROLE_TALENT"
		}
		default {
			$global_role = "ROLE_TALENT"
		}
	}

	$updates.Add("global_role = '$(Escape-SqlString $global_role)'")
}

if ($updates.Count -eq 0) {
	Write-Failure "No update fields were provided"
	exit 1
}

$setClause = $updates -join ", "
$safeUsername = Escape-SqlString $username

try {
	php bin/console doctrine:query:sql "UPDATE users SET $setClause WHERE username = '$safeUsername'"
	if ($LASTEXITCODE -ne 0) {
		throw "Doctrine query failed with exit code $LASTEXITCODE"
	}
}
catch {
	Write-Failure "Failed to update user '$username': $_"
	exit 1
}

Write-Success "User '$username' updated successfully"
