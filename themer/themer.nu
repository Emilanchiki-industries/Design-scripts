const colors = [green red blue black gray yellow purple magenta cyan white]
const attributes = [bold italic dimmed underlined reversed]
const modes = [lighten darken]
let valid_tokens = $colors | append $attributes | append $modes

# The most generic error handler
def throw-invalid-value-error [name, violation: string, value: any] {
    error make { msg: $"($name) can't be ($violation) \(actual value: ($value)\)" }
}

# Error handler for cases when a value doesn't match a named known category or outside of unnamed set of constants
@category errors
@example "Throw error when the value is not of the expected kind" { throw-uknown-value-error "user_email" ["email"] "bla@" } --result "user_email can't be anything except email (actual value: bla@)"
@example "Throw error when the value is not one of allowed values" { throw-uknown-value-error "complexity" ["low" "medium" "high"] "easy" } --result "complexity can't be anything except low, medium, high (actual value: easy)"
def throw-uknown-value-error [name: string, valid_value_characteristics_or_constants: list, value: any] {
    throw-invalid-value-error $name $"anything except ($valid_value_characteristics_or_constants | str join ', ')" $value
}

# Error handler for cases when a value is dublicated from a certain perspective
@category errors
@example "Throw error when the value duplicated multiple times as the value of specific kind" { throw-dublicated-value-error "paint_color" ["color"] ["red" "green"] } --result "paint_color can't be anything except a single value of color (actual value: [red, green])"
@example "Throw error when the value duplicated multiple times" { throw-dublicated-value-error "paint_color" ["red" "yellow" "green"] ["red" "red"] } --result "paint_color can't be anything except a single value of red, yellow, green (actual value: [red, red])"
def throw-dublicated-value-error [name: string, valid_value_characteristics_or_constants: list, value: any] {
    throw-invalid-value-error $name $"anything except a single value of ($valid_value_characteristics_or_constants | str join ', ')" $value
}

# Error raiser for cases when a condition is not met
def throw-if [condition: bool, closure: closure] {
    if not $condition {
        do $closure
    }
}

$env.ENV_CONVERSIONS = {
    LABEL_COLOR: {
        from_string: {|$input|
            let tokens = ($input | split words |
                each {|$token|
                    let downcased_token = $token | str downcase
                    if $downcased_token == "underlined" { "underline" } else $downcased_token
                })
            
            throw-if (($tokens | filter {|$token| not ($token in $valid_tokens)} | length) == 0) {|| throw-uknown-value-error "token" ["color" "attribute" "mode"] $tokens }
            
            let attribute = $tokens | filter {|$token| $token in $attributes}
            let color = $tokens | filter {|$token| $token in $colors}
            let is_light_or_dark = $tokens | filter {|$token| $token in $modes}

            throw-if (($attribute | length) <= 1) {|| throw-dublicated-value-error "attribute" $attributes $attribute }
            throw-if (($color | length) == 1) {|| throw-dublicated-value-error "color" $colors $color }
            throw-if (($is_light_or_dark | length) <= 1) {|| throw-dublicated-value-error "darkness mode" $modes $is_light_or_dark }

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
