package main

import "core:fmt"
import "core:os"

import luau "../../luau"

SCRIPT :: #load("game.luau", string)

Vec3 :: struct {
	x, y, z: f32,
}

Player :: struct {
	name:      string,
	hp:        int,
	alive:     bool,
	pos:       Vec3,
	inventory: []string,
}

main :: proc() {
	bytecode, ok := luau.compile_source_string(SCRIPT, allocator = context.temp_allocator)
	if !ok {
		fmt.eprintln("Failed to compile game.luau")
		os.exit(1)
	}

	L := luau.new_state()
	if L == nil {
		fmt.eprintln("Failed to create Luau state")
		os.exit(1)
	}
	defer luau.destroy_state(L)

	if err, run_ok := luau.run_bytecode_bytes(L, bytecode, "@game.luau"); !run_ok {
		fmt.eprintfln("Luau error: %s", err)
		os.exit(1)
	}

	player := Player {
		name      = "Aria",
		hp        = 75,
		alive     = true,
		pos       = {1.0, 2.0, 0.0},
		inventory = {"Iron Sword", "Health Potion", "Torch"},
	}

	updated, call_err, call_ok := luau.call(
		L,
		"update_player",
		Player,
		player,
		f64(0.5),
		allocator = context.temp_allocator,
	)
	if !call_ok {
		fmt.eprintfln("update_player error: %s", call_err)
		os.exit(1)
	}

	fmt.printfln("[Odin] Updated Player: %#v", updated)
}
