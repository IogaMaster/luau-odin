package main

import "core:fmt"
import "core:os"

import luau "../../luau"

SCRIPT :: #load("test.luau", string)

Stats :: struct {
	sum:   f64,
	count: int,
}

main :: proc() {
	bytecode, ok := luau.compile_source_string(SCRIPT, allocator = context.temp_allocator)
	if !ok {
		fmt.eprintln("Failed to compile test.luau")
		os.exit(1)
	}

	L := luau.new_state(sandbox = false)
	if L == nil {
		fmt.eprintln("Failed to create Luau state")
		os.exit(1)
	}
	defer luau.destroy_state(L)

	luau.set(L, "host_log", proc(msg: string) {
		fmt.printfln("[Luau -> Odin] %s", msg)
	})

	if err, run_ok := luau.run_bytecode_bytes(L, bytecode, "@test.luau"); !run_ok {
		fmt.eprintfln("Luau error: %s", err)
		os.exit(1)
	}

	stats, call_err, call_ok := luau.call(L, "calculate_stats", Stats, []f64{10, 20, 30})
	if !call_ok {
		fmt.eprintfln("calculate_stats error: %s", call_err)
		os.exit(1)
	}

	fmt.printfln("[Odin] calculate_stats -> sum: %v, count: %v", stats.sum, stats.count)
}
