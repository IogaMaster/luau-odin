
package main

import "core:fmt"
import "core:os"
import "core:time"

import luau "../../luau"
import codegen "../../luau/api/codegen"

SCRIPT :: #load("bench.luau", string)

run_benchmark :: proc(
	label: string,
	enable_codegen: bool,
) -> (
	result: f64,
	elapsed: time.Duration,
) {
	bytecode, ok := luau.compile_source_string(SCRIPT, allocator = context.temp_allocator)
	if !ok {
		fmt.eprintln("Failed to compile bench.luau")
		os.exit(1)
	}

	L := luau.new_state(codegen = enable_codegen)
	if L == nil {
		fmt.eprintln("Failed to create Luau state")
		os.exit(1)
	}
	defer luau.destroy_state(L)

	if err, run_ok := luau.run_bytecode_bytes(
		L,
		bytecode,
		"@bench.luau",
		codegen = enable_codegen,
	); !run_ok {
		fmt.eprintfln("[%s] Init error: %s", label, err)
		os.exit(1)
	}

	sw: time.Stopwatch
	time.stopwatch_start(&sw)

	res, call_err, call_ok := luau.call(L, "mandelbrot", f64, f64(400), f64(400), f64(100))

	time.stopwatch_stop(&sw)

	if !call_ok {
		fmt.eprintfln("[%s] Runtime error: %s", label, call_err)
		os.exit(1)
	}

	return res, time.stopwatch_duration(sw)
}

main :: proc() {
	supported := codegen.supported() != 0
	fmt.printfln("Luau CodeGen supported on this CPU/OS: %v", supported)

	interp_res, interp_time := run_benchmark("Interpreted", false)
	fmt.printfln("[Interpreted] checksum: %v | time: %v", interp_res, interp_time)

	if supported {
		native_res, native_time := run_benchmark("Native CodeGen", true)
		speedup := f64(interp_time) / f64(native_time)
		fmt.printfln(
			"[CodeGen]     checksum: %v | time: %v (%.2fx faster)",
			native_res,
			native_time,
			speedup,
		)
	}
}
