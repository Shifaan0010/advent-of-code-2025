package main

import "core:sort"
import "core:slice"
import "core:strconv"
import "core:c"
import "core:strings"
import "core:fmt"
import "core:bufio"
import "core:io"
import "core:os"

main :: proc() {
	data, err := os.read_entire_file(os.stdin, context.allocator)
	if err != nil {
		fmt.printfln("error reading stdin, err: %v", err)
		return
	}
	defer delete(data)

	// data_str := string(data)
	data_str := transmute(string)data

	// sc: bufio.Scanner
	// bufio.scanner_init(&sc, os.to_stream(os.stdin))

	graph := map[string][]string{}
	defer delete(graph)

	for line in strings.split_lines_iterator(&data_str) {
		// line := bufio.scanner_text(&sc)

		kv := strings.split(line, ":")

		k := kv[0]
		v := strings.split(strings.trim(kv[1], " "), " ")

		graph[k] = v

		// fmt.printfln("%q : %q", k, v)
	}
		
	// fmt.printfln("%v", graph)
	fmt.printfln("Part 1: %v", count_paths(&graph, "you", "out"))

	fmt.printfln("Part 2: %v", count_paths_intermediate(&graph, "svr", "out", []string{"dac", "fft"}))

	// sc: bufio.Reader
	// bufio.reader_init(&sc, os.to_stream(os.stdin))
	//
	// for s, err := bufio.reader_read_string(&sc, '\n'); err == nil; s, err = bufio.reader_read_string(&sc, '\n') {
	// 	fmt.printfln("%q", s)
	// }
}

count_paths :: proc(graph: ^map[string][]string, start: string, end: string) -> u64 {
	visited := map[string]bool{}
	defer delete(visited)

	visited[start] = true

	cache := map[string]u64{}
	defer delete(cache)

	return count_paths_rec(graph, start, end, &visited, &cache)
}

count_paths_rec :: proc(graph: ^map[string][]string, start: string, end: string, visited: ^map[string]bool, cache: ^map[string]u64) -> u64 {
	if start == end {
		return 1
	}

	if start in cache {
		return cache[start]
	}

	total_count: u64 = 0

	for node in graph[start] {
		if node in visited {
			continue
		}

		visited[node] = true

		count := count_paths_rec(graph, node, end, visited, cache)
		total_count += count

		delete_key(visited, node)
	}

	cache[start] = total_count

	return total_count
}

cache_key :: proc(start: string, intermediate: []string) -> string {
	return fmt.aprintf("%s-%v", start, intermediate) // memory leak
}

count_paths_intermediate :: proc(graph: ^map[string][]string, start: string, end: string, intermediate: []string) -> u64 {
	visited := map[string]bool{}
	defer delete(visited)

	visited[start] = true

	cache := map[string]u64{}
	defer {
		// fmt.printfln("%v", cache)
		delete(cache)
	}

	slice.sort(intermediate)
	return count_paths_intermediate_rec(graph, start, end, intermediate, &visited, &cache)
}

count_paths_intermediate_rec :: proc(graph: ^map[string][]string, start: string, end: string, intermediate: []string, visited: ^map[string]bool, cache: ^map[string]u64) -> u64 {
	// fmt.printfln("count_paths_intermediate_rec: %q %q %v", start, end, intermediate)

	if start == end {
		if len(intermediate) == 0 {
			return 1
		} else {
			return 0
		}
	}

	ckey := cache_key(start, intermediate)
	if ckey in cache {
		return cache[ckey]
	}

	if slice.contains(intermediate, start) {
		new_intermediate := [dynamic]string{}
		defer delete(new_intermediate)

		for node in intermediate {
			if node != start {
				append(&new_intermediate, node)
			}
		}

		count := count_paths_intermediate_rec(graph, start, end, new_intermediate[:], visited, cache)

		cache[ckey] = count

		return count
	}

	total_count: u64 = 0

	for node in graph[start] {
		if node in visited {
			continue
		}

		visited[node] = true

		count := count_paths_intermediate_rec(graph, node, end, intermediate, visited, cache)
		total_count += count

		delete_key(visited, node)
	}

	cache[ckey] = total_count

	return total_count
}
