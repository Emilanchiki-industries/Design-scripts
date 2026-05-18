#!/usr/bin/env nu

const color_theme = {
    default: (ansi reset)
    label_color: (ansi aqua)
    value_color: (ansi green)
    header_color: (ansi black_bold)
}

const methods = [plain pretty nushell]

def throw-outside-of-range-error [name, violation: string] {
    error make { msg: $"($name) can't be ($violation)" }
}

def throw-less-than-zero-error [name: string] {
    throw-outside-of-range-error $name "less 0"
}

def throw-less-than-or-equal-to-zero-error [name: string] {
    throw-outside-of-range-error $name "less than or equal to 0"
}

def throw-incorrect-method-error [name: string] {
    throw-outside-of-range-error $name $"anything except ($methods)"
}

def throw-error-if-less-than-zero [name: string, value: number] {
    if $value < 0 {
        throw-less-than-zero-error $name
    }
}

def throw-error-if-less-than-or-equal-to-zero [name: string, value: number] {
    if $value <= 0 {
        throw-less-than-or-equal-to-zero-error $name
    }
}

def throw-error-if-incorrect-method [name: string, value: string] {
    if not ($value in $methods) {
        throw-incorrect-method-error $name
    }
}


def print-labeled-value [label: string, value: any, prefix: string = ""] {
    print $"($prefix)($color_theme.label_color)($label)($color_theme.default): ($color_theme.value_color)($value)($color_theme.default)"
}

def print-header [header: string, prefix: string = ""] {
    print $"($prefix)($color_theme.header_color)($header)($color_theme.default)"
}

def format-cards-as [method: string, coordinates: list<record<top-left: record<x: number, y: number>, bottom-right: record<x: number, y: number>>>] {
    if $method == plain {
        for card in ($coordinates | enumerate) {
            print $"Card ($card.index + 1)"
            print $"\tleft x: ($card.item.top-left.x)"
            print $"\ttop y: ($card.item.top-left.y)"
            print
            print $"\tright x: ($card.item.bottom-right.x)"
            print $"\tbottom y: ($card.item.bottom-right.y)"
            print

            if ($card.index < ($coordinates | length) - 1) {
                print ""
            }
        }
    } else if $method == pretty {
        for card in ($coordinates | enumerate) {
            print-header $"Card ($card.index + 1)" "# "
            print-labeled-value "left x" $card.item.top-left.x "\t"
            print-labeled-value "top y" $card.item.top-left.y "\t"
            print
            print-labeled-value "right x" $card.item.bottom-right.x "\t"
            print-labeled-value "bottom y" $card.item.bottom-right.y "\t"
            print

            if ($card.index < ($coordinates | length) - 1) {
                print ""
            }
        }
    } else if $method == nushell {
        print $coordinates
    }
}

# Allows to acquire positions of cards distributed evenly vertically with a specified distance between them in
# terms of Y coordinates.
def get-coordinates [
    width: number # Card width
    count: int # Cards amount
    distance: number # Distance between two cards in Y coordinates
    canvas: record<width: number, height: number> # Canvas size
    padding: float # Space between the content space and the border of the canvas (even in both X and Y directions)
    method: string = pretty # Printing method
] {
    throw-error-if-less-than-or-equal-to-zero width $width
    throw-error-if-less-than-or-equal-to-zero count $count
    throw-error-if-less-than-zero distance $distance
    throw-error-if-less-than-or-equal-to-zero canvas.width $canvas.width
    throw-error-if-less-than-or-equal-to-zero canvas.height $canvas.height
    throw-error-if-less-than-zero padding $padding
    throw-error-if-incorrect-method method $method

    let smallest_dimention = [{ name: width, value: $canvas.width } { name: height, value: $canvas.height }] | sort-by value | get 0
    let maximum_padding = $smallest_dimention.value / 2

    if $padding >= $maximum_padding {
        error make { msg: $"padding can't be greater than or equal to ($maximum_padding) as the smallest dimension \(($smallest_dimention.name)\) is only ($smallest_dimention.value) and there will be no space for cards left" }
    }

    let boundaries = {
        left-top: {
            x: $padding
            y: $padding
        },
        right-bottom: {
            x: ($canvas.width - $padding)
            y: ($canvas.height - $padding)
        }
    }

    let content_area_width = $boundaries.right-bottom.x - $boundaries.left-top.x
    if $width > $content_area_width {
        error make { msg: $"card width can't be more than ($content_area_width) as it will exceed the size of the content area horizontally" }
    }

    if $count == 1 {
        format-cards-as $method [{
            top-left: {
                x: $boundaries.left-top.x
                y: $boundaries.left-top.y
            },
            bottom-right: {
                x: $boundaries.right-bottom.x
                y: $boundaries.right-bottom.y
            }
        }]
        return
    }

    let maximum_distance = $boundaries.right-bottom.y - $boundaries.left-top.y / ($count - 1)
    if $distance > $maximum_distance {
        error make { msg: $"distance can't be more than ($maximum_distance) as there will be no space for cards left" }
    }

    let card_x_increment = $boundaries.right-bottom.x - ($boundaries.left-top.x + $width) / ($count - 1)
    let card_height = ($boundaries.right-bottom.y - $boundaries.left-top.y - $distance * ($count - 1)) / $count

    let coordinates = 0..($count - 1) | each {|id|
        let left_x = $boundaries.left-top.x + $id * $card_x_increment
        let top_y = $boundaries.left-top.y + $id * ($card_height + $distance)

        {
            top-left: {
                x: $left_x
                y: $top_y
            },
            bottom-right: {
                x: ($left_x + $width)
                y: ($top_y + $card_height)
            }
        }}
    
    format-cards-as $method $coordinates
}

def main [
    --card-width: number = 2280 
    --card-count: int = 3
    --card-distance: number = 57
    --canvas-width: number = 3840
    --canvas-height: number = 2160
    --content-padding: number = 300
    --printing-method: string = pretty
    ] {
    (get-coordinates $card_width $card_count $card_distance 
        { width: $canvas_width, height: $canvas_height } 0 $printing_method)
}