param(
	[Parameter(Mandatory=$true, Position=0)]
	[ValidateSet('list','create','edit','delete')]
	[string]$Action,

	[Parameter(Position=1)]
	[ValidateSet('branch','branches','location','locations')]
	[string]$Category,

	[Parameter(Position=2)]
	[string]$Name,

	[Parameter(Position=3)]
	[string]$Value
)

$ConfigPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'config\shortcuts.json'

function Get-ShortcutFile {
	if (-not (Test-Path -LiteralPath $ConfigPath)) {
		throw "Shortcut file not found: $ConfigPath"
	}

	try {
		$content = Get-Content -LiteralPath $ConfigPath -Raw
		$data = $content | ConvertFrom-Json
		if ($null -eq $data.git) {
			throw 'The JSON file is missing the "git" section.'
		}
		return $data
	}
	catch {
		throw "Could not read shortcut file '$ConfigPath': $($_.Exception.Message)"
	}
}

function Save-ShortcutFile {
	param([object]$Data)

	$Data | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $ConfigPath -Encoding UTF8
}

function Resolve-Category {
	param([string]$ShortcutCategory)

	if ($ShortcutCategory -in @('branch','branches')) { return 'branches' }
	if ($ShortcutCategory -in @('location','locations')) { return 'locations' }
	throw 'Category must be "branch" or "location".'
}

if ($Action -eq 'list') {
	$data = Get-ShortcutFile
	$branches = @($data.git.branches.PSObject.Properties | ForEach-Object {
		[PSCustomObject]@{ Category = 'branch'; ShortCode = $_.Name; Value = $_.Value }
	})
	$locations = @($data.git.locations.PSObject.Properties | ForEach-Object {
		[PSCustomObject]@{ Category = 'location'; ShortCode = $_.Name; Value = $_.Value }
	})

	$entries = @($branches + $locations)
	if ($entries.Count -eq 0) {
		Write-Host 'No Git shortcuts configured.'
	}
	else {
		$entries | Sort-Object Category, ShortCode | Format-Table -AutoSize
	}
	exit 0
}

if (-not $Category) {
	Write-Host 'Specify a category: branch or location.' -ForegroundColor Red
	exit 1
}

$categoryName = Resolve-Category $Category
$data = Get-ShortcutFile

if (-not $Name) {
	Write-Host 'Specify a short code name.' -ForegroundColor Red
	exit 1
}

if ($data.git.PSObject.Properties.Name -notcontains $categoryName) {
	$data.git | Add-Member -NotePropertyName $categoryName -NotePropertyValue ([PSCustomObject]@{})
}

$propertyExists = $data.git.$categoryName.PSObject.Properties.Name -contains $Name

switch ($Action) {
	'create' {
		if (-not $Value) {
			Write-Host 'Specify the value for the short code.' -ForegroundColor Red
			exit 1
		}
		if ($propertyExists) {
			Write-Host "The $categoryName short code '$Name' already exists." -ForegroundColor Red
			exit 1
		}
		$data.git.$categoryName | Add-Member -NotePropertyName $Name -NotePropertyValue $Value
		Save-ShortcutFile $data
		Write-Host "Created $categoryName short code '$Name' -> '$Value'"
	}
	'edit' {
		if (-not $Value) {
			Write-Host 'Specify the new value for the short code.' -ForegroundColor Red
			exit 1
		}
		if (-not $propertyExists) {
			Write-Host "The $categoryName short code '$Name' does not exist." -ForegroundColor Red
			exit 1
		}
		$data.git.$categoryName.$Name = $Value
		Save-ShortcutFile $data
		Write-Host "Updated $categoryName short code '$Name' -> '$Value'"
	}
	'delete' {
		if (-not $propertyExists) {
			Write-Host "The $categoryName short code '$Name' does not exist." -ForegroundColor Red
			exit 1
		}
		$data.git.$categoryName.PSObject.Properties.Remove($Name)
		Save-ShortcutFile $data
		Write-Host "Deleted $categoryName short code '$Name'."
	}
}
# toolbox git shortcuts list
# toolbox git shortcuts create branch dev develop
# toolbox git shortcuts edit branch dev release
# toolbox git shortcuts delete branch dev

# toolbox git shortcuts create location projects C:\Projects
# toolbox git location projects
# toolbox git switch dev