package main

import "core:slice"
import "core:strconv"
import "core:strings"
import "core:fmt"
import "core:os"

main :: proc() {
	data, err := os.read_entire_file(os.stdin, context.allocator)
	if err != nil {
		fmt.printfln("failed to read inp, err: %v", err)
	}
	defer delete(data)

	data_str := transmute(string)data

	shapes, regions := parse_inp(data_str)

	// fmt.printfln("%v %v", shapes, regions)

	cnt := 0
	for region in regions {
		if can_fit(region, shapes) {
			cnt += 1
		}
	}

	fmt.printfln("part 1: %d", cnt)
}

can_fit :: proc(region: Region, shapes: []Shape) -> bool {
	max_area_needed := 0
	min_area_needed := 0

	for i := 0; i < len(region.shape_counts); i += 1 {
		count := region.shape_counts[i]

		max_area_needed += len(shapes[i].shape) * len(shapes[i].shape[0]) * count
		min_area_needed += shapes[i].area * count
	}

	area := region.rows * region.cols

	if area < min_area_needed {
		return false
	} else if area >= max_area_needed {
		return true
	} else {
		fmt.printfln("cannot trivially determine if region %v can fit shapes, area = %d, min_area = %d, max_area = %d", region, area, min_area_needed, max_area_needed)
		return false
	}
}

Shape :: struct {
	shape: []string,
	area: int,
}

Region :: struct {
	rows: int,
	cols: int,
	shape_counts: []int,
}

parse_inp :: proc(data: string) -> ([]Shape, []Region) {
	shapes := [dynamic]Shape{}
	regions := [dynamic]Region{}

	data_loc := data
	for data_loc != "" {
		if is_shape(data_loc) {
			shape := parse_shape(&data_loc)
			// fmt.println(shape)
			append(&shapes, shape)
		} else {
			region := parse_region(&data_loc)
			// fmt.println(region)
			append(&regions, region)
		}
	}

	return shapes[:], regions[:]
}

is_shape :: proc(data: string) -> bool {
	for ch in data {
		if ch >= '0' && ch <= '9' {
			continue
		} else if ch == 'x' {
			return false
		} else if ch == ':' {
			return true
		}
	}

	return false
}

parse_shape :: proc(data: ^string) -> Shape {
	rows := [dynamic]string{}

	next_line, ok := strings.split_lines_iterator(data)

	for next_line, ok := strings.split_lines_iterator(data); ok && next_line != ""; next_line, ok = strings.split_lines_iterator(data) {
		append(&rows, next_line)
	}

	parts := 0
	for row in rows {
		for ch in row {
			if ch == '#' {
				parts += 1
			}
		}
	}

	return Shape{
		shape = rows[:],
		area = parts,
	}
}

parse_region :: proc(data: ^string) -> Region {
	line, ok := strings.split_lines_iterator(data)

	strs, err := strings.split(line, ":")

	dims, err2 := strings.split(strs[0], "x")
	shape_counts, err3 := strings.split(strings.trim(strs[1], " "), " ")

	region := Region{}

	region.rows = strconv.atoi(dims[0])
	region.cols = strconv.atoi(dims[1])

	region.shape_counts = make([]int, len(shape_counts))
	for i := 0; i < len(shape_counts); i += 1 {
		region.shape_counts[i] = strconv.atoi(shape_counts[i])
	}

	return region
}
