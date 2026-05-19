const colors = [green red blue black gray yellow purple magenta cyan white]
const attributes = [bold italic dimmed underlined reversed]
const mode = [lighten darken]

$env.ENV_CONVERSIONS = {
    LABEL_COLOR: {
        from_string: { |$input|
            let tokens = ($input | split words |
                each {|$token|
                    let downcased_token = $token | str downcase
                    if $downcased_token == "underlined" { "underline" } else $downcased_token
                })
            
            let attribute = $tokens | filter {|$token| $token in $attributes} | first
            let color = $tokens | filter {|$token| $token in $colors} | first
            let is_light_or_dark = $tokens | filter {|$token| $token in $mode} | first

            let color = if not ($color in [white black]) and $is_light_or_dark == "lighten" {
                $"light_($color)"
            } else {
                match $color {
                    "white" => {
                        match $is_light_or_dark {
                            "darken" => "light_gray"
                            _ => $color
                        }
                    }
                    "black" => {
                        match $is_light_or_dark {
                            "lighten" => "dark_gray"
                            _ => $color
                        }
                    }
                    _ => $color
                }
            }

            print $"($color)(if $attribute != null { '_' + $attribute } else { })"
        }
    }
}
