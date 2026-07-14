package main

import "core:strings"
import "core:fmt"
import "core:os"
import "core:mem"

main :: proc() {
	data, err := os.read_entire_file(os.stdin, context.allocator)
	if err != nil {
		fmt.printfln("failed to read inp, err: %v", err)
	}
	defer delete(data)

	data_str := transmute(string)data

	for line in strings.split_lines_iterator(&data_str) {
		fmt.printfln("%q", line)
	}

	
	fmt.printfln("%q", line)

	for i := 0; i < 5; i += 1 {
		line_iter, ok := strings.split_lines_iterator(&data_str)

		fmt.printfln("%q", line_iter)
	}
		
	fmt.printfln("%q", data_str)
}

Shape :: struct {
	rows: int,
	cols: int,
	data: string,
}

Region :: struct {
	rows: int,
	cols: int,
	shape_counts: []int,
}

parse_inp :: proc(data: ^string, alloc: mem.Allocator) -> (shapes: []Shape, regions: []Region) {
	
}
