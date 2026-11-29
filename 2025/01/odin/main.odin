package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "fileutils"

filename :: "../input"

main :: proc() {
    it, err := fileutils.by_line_iterator(filename)
    if err != nil {
        fmt.eprintln(err)
    }

    part2(&it)
}

part1 :: proc(it: ^fileutils.Line_Iterator) -> (ok: bool) {
    count := 0
    current := 50

    for line in fileutils.next_line(it) {
        n := strconv.parse_int(line[1:]) or_return
        if line[0] == 'L' { n = -n }
        current = (current + n) % 100
        if current == 0 {
            count += 1
        }

    }
    fmt.println(count)
    return true
}

part2 :: proc(it: ^fileutils.Line_Iterator) -> (ok: bool) {
    count := 0
    current := 50

    for line in fileutils.next_line(it) {
        n := strconv.parse_int(line[1:]) or_return
        if line[0] == 'L' { n = -n }
        n2 := current + n
        increase, _ := math.divmod(n2, 100)
        increase = abs(increase)

        if current != 0 && n2 <= 0 { increase += 1 }
        count += increase
        current = (n2 % 100 + 100) % 100
    }
    fmt.println(count)
    return true
}