#+feature dynamic-literals
package main

import "core:fmt"
import "core:os"
import "core:math"
import "core:slice"
import "core:strconv"
import "fileutils"

filename :: "../input"

@(rodata)
m := [256]int{
    'r' = 0,
    'o' = 1,
    'y' = 2,
    'g' = 3,
    'b' = 4,
    'v' = 5,
}

main :: proc() {
    bytes, err := os.read_entire_file_from_path(filename, context.allocator)
    if err != nil {
        fmt.eprintln(err)
    }
 
    part2(bytes)
}

part1 :: proc(bytes: []u8) {
    current := 0
    result := 0
    for next in bytes {
        v := m[next]
        result += (v - current + 5) % 6 + 1
        current = v
    }

    fmt.println(result)
}

part2 :: proc(bytes: []u8) {
    result := 0
    c := [6]int{}
    for next in bytes {
        c[m[next]] += 1
    }
    current := 0
    for i in 0..<6 {
        next := (6 - i) % 6
        if c[next] == 0 { continue }
        dist := (5 + next - current) % 6 + 1
        result += dist + 6 * (c[next]-1)
        current = next
    }

    fmt.println(result)
}
