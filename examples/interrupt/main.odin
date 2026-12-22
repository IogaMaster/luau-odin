package main

import "base:runtime"
import "core:fmt"
import "core:os"
import "core:time"

import luau "../../luau"
import lua "../../luau/api/lua"
import lual "../../luau/api/lual"

SCRIPT :: #load("untrusted.luau", string)

Execution_Deadline :: struct {
	deadline_nsec: i64,
	timed_out:     bool,
}

interrupt_cb :: proc "c" (L: ^luau.State, gc: i32) {
	if gc >= 0 do return
	context = runtime.default_context()

	cb := lua.callbacks(L)
	if cb == nil || cb.userdata == nil do return

	dl := (^Execution_Deadline)(cb.userdata)
	if time.now()._nsec >= dl.deadline_nsec {
		dl.timed_out = true
		lual.error(L, "execution timed out")
	}
}

run_with_timeout :: proc(L: ^luau.State, fn_name: string, arg: f64, limit: time.Duration) {
	dl := Execution_Deadline {
		deadline_nsec = time.now()._nsec + i64(limit),
	}

	cb := lua.callbacks(L)
	cb.userdata = &dl
	cb.interrupt = interrupt_cb
	defer {
		cb.interrupt = nil
		cb.userdata = nil
	}

	sw: time.Stopwatch
	time.stopwatch_start(&sw)

	res, err, ok := luau.call(L, fn_name, f64, arg)

	time.stopwatch_stop(&sw)

	if ok {
		fmt.printfln(
			"[OK]      %s(%v) -> %v in %v",
			fn_name,
			arg,
			res,
			time.stopwatch_duration(sw),
		)
	} else {
		fmt.printfln(
			"[ABORTED] %s(%v) stopped after %v | timed_out: %v | error: %s",
			fn_name,
			arg,
			time.stopwatch_duration(sw),
			dl.timed_out,
			err,
		)
	}
}

main :: proc() {
	bytecode, ok := luau.compile_source_string(SCRIPT, allocator = context.temp_allocator)
	if !ok {
		fmt.eprintln("Failed to compile untrusted.luau")
		os.exit(1)
	}

	L := luau.new_state()
	if L == nil {
		fmt.eprintln("Failed to create Luau state")
		os.exit(1)
	}
	defer luau.destroy_state(L)

	if err, run_ok := luau.run_bytecode_bytes(L, bytecode, "@untrusted.luau"); !run_ok {
		fmt.eprintfln("Load error: %s", err)
		os.exit(1)
	}

	run_with_timeout(L, "safe_work", 10_000, 10 * time.Millisecond)
	run_with_timeout(L, "infinite_loop", 0, 5 * time.Millisecond)
	run_with_timeout(L, "safe_work", 500, 10 * time.Millisecond)
}
