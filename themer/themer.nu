use ../errors/

const colors = [green red blue black gray yellow purple magenta cyan white]
const attributes = [bold italic dimmed underlined reversed]
const modes = [lighten darken]
let valid_tokens = $colors | append $attributes | append $modes

$env.ENV_CONVERSIONS = {
    LABEL_COLOR: {
        from_string: {|$input|
            let tokens = ($input | split words |
                each {|$token|
                    let downcased_token = $token | str downcase
                    if $downcased_token == "underlined" { "underline" } else $downcased_token
                })
            
            errors throw-if (($tokens | filter {|$token| not ($token in $valid_tokens)} | length) == 0) {|| throw-uknown-value-error "token" ["color" "attribute" "mode"] $tokens }
            
            let attribute = $tokens | filter {|$token| $token in $attributes}
            let color = $tokens | filter {|$token| $token in $colors}
            let is_light_or_dark = $tokens | filter {|$token| $token in $modes}

            errors throw-if (($attribute | length) <= 1) {|| throw-dublicated-value-error "attribute" $attributes $attribute }
            errors throw-if (($color | length) == 1) {|| throw-dublicated-value-error "color" $colors $color }
            errors throw-if (($is_light_or_dark | length) <= 1) {|| throw-dublicated-value-error "darkness mode" $modes $is_light_or_dark }

            let attribute = $attribute | first
            let color = $color | first
            let is_light_or_dark = $is_light_or_dark | first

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

            ansi $"($color)(if $attribute != null { '_' + $attribute } else { })"
        }
    }
}
