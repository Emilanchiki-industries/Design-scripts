# Provides error functions for common use cases

# The most generic error handler
def throw-invalid-value-error [name, violation: string, value: any] {
    error make { msg: $"($name) can't be ($violation) \(actual value: ($value)\)" }
}

# Error handler for cases when a value doesn't match a named known category or outside of unnamed set of constants
@category errors
@example "Throw error when the value is not of the expected kind" { let user_email = "bla@"; throw-uknown-value-error "user_email" ["email"] $user_email } --result "user_email can't be anything except email (actual value: bla@)"
@example "Throw error when the value is not one of allowed values" { let complexity = "easy"; throw-uknown-value-error "complexity" ["low" "medium" "high"] $complexity } --result "complexity can't be anything except low, medium, high (actual value: easy)"
export def throw-uknown-value-error [name: string, valid_value_characteristics_or_constants: list, value: any] {
    throw-invalid-value-error $name $"anything except ($valid_value_characteristics_or_constants | str join ', ')" $value
}

# Error handler for cases when a value is dublicated from a certain perspective
@category errors
@example "Throw error when the value duplicated multiple times as the value of specific kind" { let paint_color = ["red" "green"]; throw-dublicated-value-error "paint_color" ["color"] $paint_color } --result "paint_color can't be anything except a single value of color (actual value: [red, green])"
@example "Throw error when the value duplicated multiple times" { let paint_color = ["red" "red"]; throw-dublicated-value-error "paint_color" ["red" "yellow" "green"] $paint_color } --result "paint_color can't be anything except a single value of red, yellow, green (actual value: [red, red])"
export def throw-dublicated-value-error [name: string, valid_value_characteristics_or_constants: list, value: any] {
    throw-invalid-value-error $name $"anything except a single value of ($valid_value_characteristics_or_constants | str join ', ')" $value
}

# Error raiser for cases when a condition is not met
@category errors
@example "Throw error when the value is not of the expected kind" { let user_email = "bla@"; throw-if (($user_email | find --no-highlight --regex '^.+@.+$') != null) {|| throw-uknown-value-error "user_email" ["email"] $user_email } } --result "user_email can't be anything except email (actual value: bla@)"
@example "Throw error when the value duplicated multiple times as the value of specific kind" { let paint_color = ["red" "green"]; throw-if (($paint_color | length) == 1) {|| throw-dublicated-value-error "paint_color" ["color"] $paint_color } } --result "paint_color can't be anything except a single value of color (actual value: [red, green])"
export def throw-if [condition: bool, closure: closure] {
    if not $condition {
        do $closure
    }
}