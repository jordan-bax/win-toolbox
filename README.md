# win-toolbox

A collection of beginner-friendly Windows PowerShell scripts.

## Documentation

- [PowerShell syntax library](SYNTAX.md) — variables, arguments, operators,
  control statements, common commands, and command options.
- [PowerShell tutorial](TUTORIAL.md) — create variables and functions, write
  a script, and use the toolbox switchboard.

## Toolbox switchboard

Run the main script from Windows PowerShell or PowerShell 7.

First, add the repository directory to `PATH` either manually or by running:

```powershell
.\setup\add_path.ps1
```

After setup, you can run toolbox commands from any directory:

```text
toolbox <optional-directory> <command> [arguments]
```

For example:

```powershell
# Display all commands, sorted by directory
toolbox help

# Add a Symfony user and hash the supplied password
toolbox symfony add_user

# Display Windows system, network, process, and help information
toolbox info
```

Use `toolbox h` or `toolbox help` to display the available commands.
