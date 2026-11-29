package main

import "core:fmt"
import "core:math"
import "core:mem"
import "core:strconv"
import "core:strings"
import "fileutils"

filename :: "../input"

main :: proc() {
    it, err := fileutils.contents_iterator(filename)
    if err != nil {
        fmt.eprintln(err)
    }

    part2(&it)
}

part1 :: proc(it: ^fileutils.Contents_Iterator) -> (ok: bool) {
    buf: [64]u8 = ---
    result := 0

    for pair in fileutils.next_split(it, ",") {
        pairs := strings.split(pair, "-")
        lower := strconv.parse_int(pairs[0]) or_return
        upper := strconv.parse_int(pairs[1]) or_return

        ll: for i in lower..=upper {
            s := strconv.write_int(buf[:], i64(i), 10)
            l := len(s)
            if l % 2 == 1 { continue }
            l2 := l / 2

            for j in 0..<l2 {
                if s[j] != s[l2 + j] { continue ll }
            }
            result += i
        }
    }
    fmt.println(result)
    return true
}

part2 :: proc(it: ^fileutils.Contents_Iterator) -> (ok: bool) {
    buf: [64]u8 = ---
    result := 0

    for pair in fileutils.next_split(it, ",") {
        pairs := strings.split(pair, "-")
        lower := strconv.parse_int(pairs[0]) or_return
        upper := strconv.parse_int(pairs[1]) or_return

        ll: for i in lower..=upper {
            s := transmute([]u8)strconv.write_int(buf[:], i64(i), 10)
            l := len(s)

            for j in 1..=l/2 {
                if l % j != 0 { continue }
                repeats := l / j
                first := s[0:j]
                ok := true

                for k in 1..<repeats {
                    if mem.compare(first, s[k * j : (k+1) * j]) != 0 {
                        ok = false
                        break
                    }
                }
                if ok {
                    result += i
                    break
                }
            }
            
        }
    }
    fmt.println(result)
    return true
}
