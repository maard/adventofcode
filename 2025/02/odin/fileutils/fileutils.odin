package fileutils

import "base:runtime"
import "core:fmt"
import "core:os"
import "core:bufio"
import "core:strings"


Contents_Iterator :: struct {
    data: string,
}

@(require_results)
contents_iterator :: proc(
    name: string,
    allocator := context.allocator,
) -> (it: Contents_Iterator, err: os.Error) {
    bytes := os.read_entire_file_from_path(name, allocator) or_return
    return Contents_Iterator{data = string(bytes)}, nil
}

next_line :: proc(it: ^Contents_Iterator) -> (line: string, ok: bool) {
    return strings.split_lines_iterator(&it.data)
}

next_split :: proc(it: ^Contents_Iterator, sep: string) -> (substr: string, ok: bool) {
    return strings.split_iterator(&it.data, sep)
}
