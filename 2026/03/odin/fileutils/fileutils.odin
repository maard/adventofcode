package fileutils

import "core:fmt"
import "core:os"
import "core:strings"

iterate_by_line :: proc(
    $T: typeid,
    filename: string,
    callback: proc(line: string, line_num: int, user_data: ^T),
    user_data: ^T,
) -> (err: os.Error) {
    bytes := os.read_entire_file_from_path(filename, context.allocator) or_return
    defer delete(bytes, context.allocator)
    s := string(bytes)

    line_num := 0
    for line in strings.split_lines_iterator(&s) {
        callback(line, line_num, user_data)
        line_num += 1
    }

    return nil
}