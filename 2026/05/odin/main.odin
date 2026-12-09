#+feature dynamic-literals
package main

import "core:os"
import "core:log"
import "core:fmt"
import "core:strings"
import "core:strconv"
import "basenum"

filename :: "../testinput"

Append :: struct { v: int }
Mul :: struct { v: int }
Div :: struct { v: int }
Replace :: struct { from, to: int }
Oct :: struct {}
Bksp :: struct {}

Op :: union{
    Append,
    Mul,
    Div,
    Replace,
    Oct,
    Bksp,
}

main :: proc() {
    context.logger = log.create_console_logger(.Info)

    bytes, err := os.read_entire_file_from_path(filename, context.allocator)
    if err != nil {
        log.panicf("%v while reading %s", err, filename)
    }
    defer delete(bytes, context.allocator)

    line := transmute(string)bytes

    part1(line)
    // part2(line)
}

part1 :: proc(line: string) {
    seq := [3]Op{}
    ops := parse_input(line)
    log.info(ops)

    uniq := make(map[int]bool)

    for try_len in 1..=3 {
        log.info("== length ", try_len)
        bn := basenum.new(len(ops), try_len)
        defer delete(bn.data)
        for {
            // log.info(bn)
            for i in 0..<try_len {
                seq[i] = ops[bn.data[i]]
            }
            res := microwave(seq[:try_len])
            uniq[res] = true

            if basenum.inc(&bn) { break }
        }
    }

    result := 0
    for k in uniq {
        result += k
    }

    log.infof("result: %d", result)
}

part2 :: proc(line: string) {

}

parse_input :: proc(line: string) -> ([]Op) {
    ops := make([]Op, len(line))
    parts := strings.split(line, " ")
    log.info(parts)

    for i in 0..<len(parts) {
        s := parts[i][1:len(parts[i])-1]
        switch s[0] {
            case '0'..='9':
                parts2 := strings.split(s, "->")
                if len(parts2) == 2 {
                    from, _ := strconv.parse_int(parts2[0])
                    to, _ := strconv.parse_int(parts2[1])
                    ops[i] = Replace{from, to}
                } else {
                    n, _ := strconv.parse_int(parts2[0])
                    ops[i] = Append{n}
                }
            case '*':
                n, _ := strconv.parse_int(s[1:])
                ops[i] = Mul{n}
            case '/':
                n, _ := strconv.parse_int(s[1:])
                ops[i] = Div{n}
            case 'o':
                ops[i] = Oct{}
            case 'b':
                ops[i] = Bksp{}
        }
    }

    return ops[:len(parts)]
}

microwave :: proc(ops: []Op) -> (int) {
    buf, bfrom, bto: [20]u8
    result := 0
    for op in ops {
        switch v in op {
            case Append:
                if result == 0 {
                    result = v.v
                } else {
                    result = result * 10 + v.v
                }
            case Mul:
                result *= v.v
            case Div:
                result /= v.v
            case Replace:
                s := fmt.bprintf(buf[:], "%d", result)
                from := fmt.bprintf(bfrom[:], "%d", v.from)
                to := fmt.bprintf(bto[:], "%d", v.to)
                s2, al := strings.replace_all(s, from, to)
                result, _ = strconv.parse_int(s2)
                if al { delete(s2) }
            case Oct:
                oct := fmt.bprintf(buf[:], "%o", result)
                result, _ = strconv.parse_int(oct)
            case Bksp:
                result /= 10
        }
    }

    log.info(ops, "->", result)

    return result
}