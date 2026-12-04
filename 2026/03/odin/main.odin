#+feature dynamic-literals
package main

import "core:fmt"
import "core:os"
import "core:log"
// import "core:math"
import "core:slice"
import "core:debug/trace"
import "fileutils"
import "coord"

BoolGrid :: struct {
    size: int,
    set: map[u64]bool,
}

map_keys :: proc(m: map[$K]$V, allocator := context.allocator) -> []K {
    keys := make([]K, len(m), allocator)

    i := 0
    for key in m {
        keys[i] = key
        i += 1
    }

    return keys
}

sort_verts :: proc(verts: []u64) -> (sorted: []u64) {
    sorted = verts
    slice.sort(sorted)
    return
}

main :: proc() {
    context.logger = log.create_console_logger(.Info)


	// track: trace.Tracking_Allocator
	// trace.tracking_allocator_init(&track, context.allocator)
	// defer trace.tracking_allocator_destroy(&track)

	// context.allocator = trace.tracking_allocator(&track)
	// defer trace.tracking_allocator_print_results(&track)

	// context.assertion_failure_proc = trace.assertion_failure_proc

    part1cases := map[string]int{
        "../testinput1" = 1,
        "../testinput2" = 1,
        "../testinput3" = 1,
        "../testinput4" = 1,
        "../testinput5" = 2,
        "../testinput6" = 2,
        "../testinput7" = 2,
        "../testinput8" = 2,
        "../testinput9" = 5,
        "../testinput10" = 30,
        "../input" = 413,
    }
    defer delete(part1cases)

    part2cases := map[string]int{
        "../testinput1" = 1,
        "../test2input2" = 1,
        "../test2input3" = 1,
        "../test2input4" = 1,
        "../test2input5" = 6,
        "../test2input6" = 6,
        "../test2input7" = 5,
        "../test2input8" = 196,
        "../input" = 2467,
    }
    defer delete(part2cases)

    log.info("== part1")
    for filename, result in part1cases { part1(filename, result) }

    log.info("== part2")
    for filename, result in part2cases { part2(filename, result) }
}

part1 :: proc(filename: string, expected_result: int) -> (err: os.Error) {
    grid := load_grid(filename)
    defer delete(grid.set)

    result := 0
    keys := map_keys(grid.set)
    log.debug(filename, keys)
    for i, idx in keys {
        x1, y1 := coord.unpack(i)
        log.debugf("i: @ %d (%d, %d)", idx, x1, y1)

        for j, idx2 in keys[u64(idx)+1:] {
            x2, y2 := coord.unpack(j)
            log.debugf(" j: @ %d (%d, %d)", idx2, x2, y2)

            if x2-x1 != y2-y1 { continue }

            ok3 := grid.set[coord.pack(x1, y2)]
            ok4 := grid.set[coord.pack(x2, y1)]

            log.debugf(" %t %t", ok3, ok4)

            if ok3 && ok4 {
                result += 1
            }
        }
    }

    log.infof("%s %d <?> %d == %t", filename, expected_result, result, result == expected_result)
    return
}

part2 :: proc(filename: string, expected_result: int) -> (err: os.Error) {
    grid := load_grid(filename)
    defer delete(grid.set)

    result := 0
    keys := map_keys(grid.set)
    seen := make(map[u128]bool)
    log.debug(filename, keys)
    for i, idx in keys {
        x1, y1 := coord.unpack(i)
        log.debugf("i: @ %d (%d, %d)", idx, x1, y1)

        for j, idx2 in keys[u64(idx)+1:] {
            x2, y2 := coord.unpack(j)
            log.debugf(" j: @ %d (%d, %d)", idx2, x2, y2)

            cx2 := x1+x2
            cy2 := y1+y2
            x32, y32 := cx2 + y1-y2, cy2 + x2-x1
            x42, y42 := cx2 + y2-y1, cy2 + x1-x2

            if x32 % 2 == 1 || y32 % 2 == 1 || x42 % 2 == 1 || y42 % 2 == 1 { continue }

            x3, y3 := x32 / 2, y32 / 2
            x4, y4 := x42 / 2, y42 / 2

            p3 := coord.pack(x3, y3)
            p4 := coord.pack(x4, y4)

            ok3 := grid.set[p3]
            ok4 := grid.set[p4]

            log.debugf("[%d,%d], (%d,%d), (%d,%d), (%d,%d) %t, (%d,%d) %t", cx2, cy2, x1, y1, x2, y2, x3, y3, ok3, x4, y4, ok4)

            if !ok3 || !ok4 { continue }

            sorted := sort_verts([]u64{i, j, p3, p4 })

            seen_key := u128(sorted[0]) << 64 | u128(sorted[3])
            if seen[seen_key] {
                log.debugf("%v already seen", sorted)
                continue
            }

            log.debugf("adding sorted = %v", sorted)

            result += 1
            seen[seen_key] = true
        }
    }


    log.infof("%s %d <?> %d == %t", filename, expected_result, result, result == expected_result)
    return
}

load_grid :: proc(filename: string) -> (grid: BoolGrid) {
    if err := fileutils.iterate_by_line(BoolGrid, filename,
        proc(line: string, line_num: int, grid: ^BoolGrid) {
            if line_num == 0 {
                grid.size = len(line)
                grid.set = make(map[u64]bool)
            }
            // fmt.println(line_num, line)
            for i := 0; i < len(line); i+=1 {
                if line[i] == '#' {
                    grid.set[coord.pack(i, line_num)] = true
                }
            }
        },
        &grid,
    ); err != nil {
        fmt.panicf("%v when reading %s", err, filename)
    }

    return
}
