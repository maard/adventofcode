package fileutils

// import "base:runtime"
import "core:fmt"
import "core:os"
import "core:strings"


// Line_Iterator :: struct {
//     data: string,
//     allocator: runtime.Allocator,
// }

// @(require_results)
// by_line_iterator :: proc(
//     name: string,
//     allocator := context.allocator,
// ) -> (it: Line_Iterator, err: os.Error) {
//     bytes := os.read_entire_file_from_path(name, allocator) or_return
//     return Line_Iterator{string(bytes), allocator}, nil
// }

// next_line :: proc(it: ^Line_Iterator) -> (line: string, ok: bool) {
//     return strings.split_lines_iterator(&it.data)
// }

// free :: proc(it: ^Line_Iterator) {
//     delete(it.data, it.allocator)
// }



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