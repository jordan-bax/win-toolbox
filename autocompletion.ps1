
$ToolboxPath = $PSScriptRoot

$Completer = {
    param(
        $commandName,
        $parameterName,
        $wordToComplete,
        $commandAst,
        $fakeBoundParameters
    )

    # Get all arguments before the currently typed argument
    $elements = @($commandAst.CommandElements | Select-Object -Skip 1)

    if ($wordToComplete -ne '' -and $elements.Count -gt 0) {
        $elements = @($elements | Select-Object -SkipLast 1)
    }

    # Resolve the directory based on previous arguments
    $directory = $ToolboxPath
    $scriptFound = $false

    foreach ($element in $elements) {
        $part = $element.Extent.Text.Trim("'`"")

        if (Test-Path (Join-Path $directory $part) -PathType Container) {
            $directory = Join-Path $directory $part
        }
        elseif (Test-Path (Join-Path $directory "$part.ps1") -PathType Leaf) {
            $scriptFound = $true
            break
        }
        else {
            break
        }
    }

    # Once a script is selected, don't suggest more commands
    if ($scriptFound) {
        return
    }

    if (!(Test-Path $directory -PathType Container)) {
        return
    }

    # Suggest directories
    Get-ChildItem -LiteralPath $directory -Directory |
        Where-Object {
            $_.Name -like "$wordToComplete*"
        } |
        ForEach-Object {
            [System.Management.Automation.CompletionResult]::new(
                $_.Name,
                $_.Name,
                'ParameterValue',
                "Folder: $($_.Name)"
            )
        }

    # Suggest scripts without their extension
    Get-ChildItem -LiteralPath $directory -Filter '*.ps1' -File |
        Where-Object {
            $_.BaseName -like "$wordToComplete*"
        } |
        ForEach-Object {
            [System.Management.Automation.CompletionResult]::new(
                $_.BaseName,
                $_.BaseName,
                'Command',
                "Script: $($_.Name)"
            )
        }
}.GetNewClosure()

Register-ArgumentCompleter -CommandName toolbox -ScriptBlock $Completer
