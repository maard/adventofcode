package fileutils

import "base:runtime"
import "core:fmt"
import "core:os"
import "core:bufio"
import "core:strings"


Line_Iterator :: struct {
    data: string,
}

@(require_results)
by_line_iterator :: proc(
    name: string,
    allocator := context.allocator,
) -> (it: Line_Iterator, err: os.Error) {
    bytes := os.read_entire_file_from_path(name, allocator) or_return
    return Line_Iterator{data = string(bytes)}, nil
}

next_line :: proc(it: ^Line_Iterator) -> (line: string, ok: bool) {
    return strings.split_lines_iterator(&it.data)
}
