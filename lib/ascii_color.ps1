# Reset code	
$ESC = [char]27

$styles = @{
	"reset" = "$ESC[0m"
	"bold" = "$ESC[1m"
	"dim" = "$ESC[2m"
	"italic" = "$ESC[3m"
	"underline" = "$ESC[4m"
}

# Foreground colors
$foreground_colors = @{
	"black" = "$ESC[30m"
	"red" = "$ESC[31m"
	"green" = "$ESC[32m"
	"yellow" = "$ESC[33m"
	"blue" = "$ESC[34m"
	"magenta" = "$ESC[35m"
	"cyan" = "$ESC[36m"
	"white" = "$ESC[37m"
}

#Set foreground color	Next arguments are 5;n or 2;r;g;b 38m
# Bright foreground colors
$bright_foreground_colors = @{
	"black" = "$ESC[90m"
	"red" = "$ESC[91m"
	"green" = "$ESC[92m"
	"yellow" = "$ESC[93m"
	"blue" = "$ESC[94m"
	"magenta" = "$ESC[95m"
	"cyan" = "$ESC[96m"
	"white" = "$ESC[97m"
}

# Background colors
$background_colors = @{
	"black" = "$ESC[40m"
	"red" = "$ESC[41m"
	"green" = "$ESC[42m"
	"yellow" = "$ESC[43m"
	"blue" = "$ESC[44m"
	"magenta" = "$ESC[45m"
	"cyan" = "$ESC[46m"
	"white" = "$ESC[47m"
}
# Bright background colors
$bright_background_colors = @{
	"black" = "$ESC[100m"
	"red" = "$ESC[101m"
	"green" = "$ESC[102m"
	"yellow" = "$ESC[103m"
	"blue" = "$ESC[104m"
	"magenta" = "$ESC[105m"
	"cyan" = "$ESC[106m"
	"white" = "$ESC[107m"
}
# underline
$underline_colors = @{
	"black" = "$ESC[4;30m"
	"red" = "$ESC[4;31m"
	"green" = "$ESC[4;32m"
	"yellow" = "$ESC[4;33m"
	"blue" = "$ESC[4;34m"
	"magenta" = "$ESC[4;35m"
	"cyan" = "$ESC[4;36m"
	"white" = "$ESC[4;37m"
}

function colorize {
    param(
        $Message,
        [string]$Color = "red",
        [string]$Options = "bf"
    )
    $color_list = $bright_foreground_colors
    switch ($Options.ToLower()) {
        { $_ -like "fg*" } { $color_list = $foreground_colors }
        { $_ -like "bg*" } { $color_list = $background_colors }
        { $_ -like "bf*" } { $color_list = $bright_foreground_colors }
        { $_ -like "bb*" } { $color_list = $bright_background_colors }
        { $_ -like "ul*" } { $color_list = $underline_colors }
        default { $color_list = $bright_foreground_colors }
    }

    $Code = $color_list[$Color.ToLower()] 
    if (-not $Code) {
        $Code = $color_list["white"]
    }

    return "$($Code)$Message$($styles.reset)"
}