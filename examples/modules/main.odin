package main

import "core:fmt"
import "core:os"

import luau "../../luau"

MAIN_SCRIPT :: #load("main.luau", string)

main :: proc() {
	L := luau.new_state(sandbox = true)
	if L == nil {
		fmt.eprintln("Failed to create Luau state")
		os.exit(1)
	}
	defer luau.destroy_state(L)

	luau.set_modules(L, nil)
	luau.set_module_root(L, #directory)

	if err, ok := luau.run_string(L, MAIN_SCRIPT, "@main.luau"); !ok {
		fmt.eprintfln("Error: %s", err)
		os.exit(1)
	}
}
