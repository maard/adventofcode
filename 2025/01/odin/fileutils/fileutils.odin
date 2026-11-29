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

/*

read_file_as_lines :: proc{
	read_file_as_lines_from_path,
	read_file_as_lines_from_file,
}

@(require_results)
read_file_as_lines_from_path :: proc(
	name:      string, 
	allocator: runtime.Allocator, 
	loc := #caller_location,     
) -> (data: []string, err: os.Error) {
	f := open(name) or_return
	defer close(f)
	return read_file_as_lines_from_file(f=f, allocator=allocator, loc=loc)
}

@(require_results)
read_file_as_lines_from_file :: proc(
	f:         ^os.File, 
	allocator: runtime.Allocator, 
	loc := #caller_location,     
) -> (data: []string, err: os.Error) {
    bytes := os.read_entire_file_from_file(f, allocator) or_return

    // reader := strings.reader_init(f, )

    data := string(bytes)
    strings.split_lines_iterator(data)

    // reader := bufio.scanner_init_with_buffer(f, bytes)

    lines := make([]string)

    for {
        line, ferr := bufio.read_line(reader)
        if ferr != nil {
            break
        }

        append(&lines, line)

//        fmt.println(line)
    }


    return lines, nil
}

*/