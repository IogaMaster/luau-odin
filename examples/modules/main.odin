#+feature dynamic-literals
package main

import "core:fmt"
import "core:os"

import luau "../../luau"

MAIN_SCRIPT :: #load("main.luau", string)

MODULES := map[string]string {
	"game/config" = #load("config.luau", string),
	"math/vec2"   = #load("vec2.luau", string),
}

main :: proc() {
	defer delete(MODULES)

	L := luau.new_state(sandbox = false)
	if L == nil {
		fmt.eprintln("Failed to create Luau state")
		os.exit(1)
	}
	defer luau.destroy_state(L)

	luau.set_modules(L, &MODULES)

	if err, ok := luau.run_string(L, MAIN_SCRIPT, "@main.luau"); !ok {
		fmt.eprintfln("Error: %s", err)
		os.exit(1)
	}
}
