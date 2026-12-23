package main

import "core:fmt"
import "core:os"

import luau "../../luau"

MAIN_SCRIPT :: #load("main.luau", string)

GREETING_MODULE :: `--!strict
return {
	prefix = "Ready",
	format = function(title: string, len: number, max_players: number): string
		return string.format("[%s] |v| = %s, max_players = %d", title, tostring(len), max_players)
	end,
}
`

main :: proc() {
	L := luau.new_state(sandbox = true)
	if L == nil {
		fmt.eprintln("Failed to create Luau state")
		os.exit(1)
	}
	defer luau.destroy_state(L)

	modules := make(map[string]string)
	defer delete(modules)

	modules["greeting"] = GREETING_MODULE

	luau.set_modules(L, &modules)
	luau.set_module_root(L, #directory)

	if err, ok := luau.run_string(L, MAIN_SCRIPT, "@main.luau"); !ok {
		fmt.eprintfln("Error: %s", err)
		os.exit(1)
	}
}
