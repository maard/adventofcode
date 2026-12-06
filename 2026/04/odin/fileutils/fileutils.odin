package fileutils

import "core:os"
import "core:strings"

IterData :: struct{
    file_size: int,
    line_num: int,
}

iterate_by_line :: proc(
    $T: typeid,
    filename: string,
    callback: proc(line: string, itdata: ^IterData, user_data: ^T),
    user_data: ^T,
) -> (err: os.Error) {
    bytes := os.read_entire_file_from_path(filename, context.allocator) or_return
    defer delete(bytes, context.allocator)
    s := string(bytes)
    itdata := IterData{file_size = len(bytes)}

    for line in strings.split_lines_iterator(&s) {
        callback(line, &itdata, user_data)
        itdata.line_num += 1
    }

    return nil
}