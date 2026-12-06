#+feature dynamic-literals
package main

import "core:fmt"
import "core:log"
import "core:mem"
import "fileutils"

filename :: "../input"

Acc :: struct {
    acc: int,
    buf: []u8,
}

main :: proc() {
    context.logger = log.create_console_logger(.Info)

    // part1(filename)
    log.info("== part2")
    part2(filename)
}


part1 :: proc(filename: string) {
    acc := Acc{}
    if err := fileutils.iterate_by_line(Acc, filename,
        proc(line: string, itdata: ^fileutils.IterData, acc: ^Acc) {
            l := instr_length(line)
            log.infof("[%s] -> %d", line, l)
            acc.acc += l
        },
        &acc,
    ); err != nil {
        fmt.panicf("%v when reading %s", err, filename)
    }

    log.infof("result: %d", acc.acc)
}

part2 :: proc(filename: string) {
    // acc := Acc{buf = make([dynamic]u8)}
    acc := Acc{}
    defer delete(acc.buf)
    if err := fileutils.iterate_by_line(Acc, filename,
        proc(line: string, itdata: ^fileutils.IterData, acc: ^Acc) {
            // fmt.println(itdata, acc)
            if itdata.line_num == 0 {
                acc.buf = make([]u8, itdata.file_size)
            }
            copy(acc.buf[acc.acc:], line)
            acc.acc += len(line)
            // append(&acc.buf, ..transmute([]u8)line)
        },
        &acc,
    ); err != nil {
        fmt.panicf("%v when reading %s", err, filename)
    }

    line := string(acc.buf[:acc.acc])
    // log.infof("buf: %v", acc.buf)
    result := instr_length(line)
    log.infof("result: %d", result)
}

instr_length :: proc(line: string) -> (int) {
    log.debugf("[%s]", line)
    ll := len(line)
    seq := make([]u8, ll)
    defer delete(seq)
    l_: for l in 1..<ll {
        mem.zero_slice(seq)
        log.debugf("len %d", l)
        for i in 0..<ll {
            if line[i] == '?' {
                // ok
            } else if seq[i % l] == 0 {
                seq[i % l] = line[i]
            } else if seq[i % l] == line[i] {
                // ok
            } else {
                continue l_
            }
        }
        log.debugf("found %d", l)
        return l
    }
    log.debugf("not found, %d", ll)
    return ll
}

