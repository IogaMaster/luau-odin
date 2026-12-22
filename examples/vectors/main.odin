package main

import "core:fmt"
import "core:os"

import luau "../../luau"

SCRIPT :: #load("physics.luau", string)

main :: proc() {
	bytecode, ok := luau.compile_source_string(SCRIPT, allocator = context.temp_allocator)
	if !ok {
		fmt.eprintln("Failed to compile physics.luau")
		os.exit(1)
	}

	L := luau.new_state()
	if L == nil {
		fmt.eprintln("Failed to create Luau state")
		os.exit(1)
	}
	defer luau.destroy_state(L)

	if err, run_ok := luau.run_bytecode_bytes(L, bytecode, "@physics.luau"); !run_ok {
		fmt.eprintfln("Luau error: %s", err)
		os.exit(1)
	}

	pos := luau.Vec3{0.0, 5.0, 0.0}
	vel := luau.Vec3{4.0, 2.0, 1.5}
	gravity := luau.Vec3{0.0, -9.81, 0.0}
	dt: f64 = 0.25

	fmt.println("--- Projectile Simulation ---")
	for step in 1 ..= 5 {
		err: string
		call_ok: bool
		pos, vel, err, call_ok = luau.call(
			L,
			"step_projectile",
			luau.Vec3,
			luau.Vec3,
			pos,
			vel,
			gravity,
			dt,
		)
		if !call_ok {
			fmt.eprintfln("step_projectile error: %s", err)
			os.exit(1)
		}

		fmt.printfln("Step %d | pos: %v | vel: %v", step, pos, vel)
	}

	intensity, call_err, call_ok := luau.call(
		L,
		"compute_lighting",
		f64,
		luau.Vec3{0.0, 1.0, 0.0},
		luau.Vec3{1.0, 1.0, 0.0},
	)
	if !call_ok {
		fmt.eprintfln("compute_lighting error: %s", call_err)
		os.exit(1)
	}

	fmt.printfln("\n--- Surface Lighting ---\nDiffuse intensity: %.4f", intensity)
}
