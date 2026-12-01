package main

import "core:fmt"
import "core:math"
import "core:slice"
import "core:strconv"
import "fileutils"

filename :: "../input"

main :: proc() {
    it, err := fileutils.by_line_iterator(filename)
    if err != nil {
        fmt.eprintln(err)
    }

    part1and2(&it)
}

part1and2 :: proc(it: ^fileutils.Line_Iterator) -> (ok: bool) {
    quant := make(map[int]int)
    defer delete(quant)
    
    for line in fileutils.next_line(it) {
        n := strconv.parse_int(line) or_return
        quant[n] = quant[n] + 1        
    }
    entry :: struct {
        n: int,
        q: int,
    }
    list := make([]entry, len(quant))
    i := 0
    for n, q in quant {
        list[i] = entry{n, q}
        i += 1
    }

    slice.sort_by(list, proc(a, b: entry) -> bool {
        return a.q > b.q
    })
    result1 := list[0].n * list[1].n * list[2].n

    slice.sort_by(list, proc(a, b: entry) -> bool {
        return a.q < b.q
    })
    result2 := list[0].n * list[1].n * list[2].n

    fmt.println(result1, result2)
    return true
}
