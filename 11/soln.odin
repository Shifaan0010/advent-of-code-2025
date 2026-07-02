package main

import "core:fmt"
import "core:bufio"
import "core:io"
import "core:os"

main :: proc() {
	sc: bufio.Scanner
	bufio.scanner_init(&sc, os.to_stream(os.stdin))

	for (bufio.scanner_scan(&sc)) {
		fmt.printfln("%q", bufio.scanner_text(&sc))
	}

	// sc: bufio.Reader
	// bufio.reader_init(&sc, os.to_stream(os.stdin))
	//
	// for s, err := bufio.reader_read_string(&sc, '\n'); err == nil; s, err = bufio.reader_read_string(&sc, '\n') {
	// 	fmt.printfln("%q", s)
	// }
}
