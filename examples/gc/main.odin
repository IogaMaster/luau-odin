package main

import "core:fmt"
import "core:os"
import "core:time"

import luau "../../luau"
import lua "../../luau/api/lua"

SCRIPT :: #load("churn.luau", string)

gc_memory_bytes :: proc "contextless" (L: ^luau.State) -> int {
	kb := int(lua.gc(L, i32(lua.Gcop.COUNT), 0))
	rem := int(lua.gc(L, i32(lua.Gcop.COUNTB), 0))
	return kb * 1024 + rem
}

gc_collect_budget :: proc(
	L: ^luau.State,
	budget: time.Duration,
	step_kb: i32,
) -> (
	steps: int,
	done: bool,
) {
	sw: time.Stopwatch
	time.stopwatch_start(&sw)
	defer time.stopwatch_stop(&sw)

	for time.stopwatch_duration(sw) < budget {
		steps += 1
		if lua.gc(L, i32(lua.Gcop.STEP), step_kb) != 0 {
			return steps, true
		}
	}
	return steps, false
}

main :: proc() {
	L := luau.new_state()
	if L == nil {
		fmt.eprintln("Failed to create Luau state")
		os.exit(1)
	}
	defer luau.destroy_state(L)

	if err, ok := luau.run_string(L, SCRIPT, "@churn.luau"); !ok {
		fmt.eprintfln("Luau error: %s", err)
		os.exit(1)
	}

	_ = lua.gc(L, i32(lua.Gcop.SETGOAL), 150)
	_ = lua.gc(L, i32(lua.Gcop.STOP), 0)

	fmt.println("--- Frame-Budgeted Incremental GC ---")
	for frame in 1 ..= 10 {
		_, call_err, call_ok := luau.call(L, "simulate_frame", f64, f64(frame))
		if !call_ok {
			fmt.eprintfln("Frame %d error: %s", frame, call_err)
			os.exit(1)
		}

		mem_before := gc_memory_bytes(L)
		steps, done := gc_collect_budget(L, 500 * time.Microsecond, 8)
		mem_after := gc_memory_bytes(L)

		fmt.printfln(
			"Frame %2d | before: %6d B -> after: %6d B | steps: %2d | cycle_done: %v",
			frame,
			mem_before,
			mem_after,
			steps,
			done,
		)
	}

	_ = lua.gc(L, i32(lua.Gcop.COLLECT), 0)
	fmt.printfln("\nAfter full scene-transition GC: %d B", gc_memory_bytes(L))
}
