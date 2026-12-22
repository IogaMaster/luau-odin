package main

import "core:fmt"
import "core:os"

import luau "../../luau"

SCRIPT :: #load("entity.luau", string)

Entity :: struct {
	name:   string,
	hp:     i32,
	max_hp: i32,
	speed:  f32,
	active: bool,
}

main :: proc() {
	L := luau.new_state()
	if L == nil {
		fmt.eprintln("Failed to create Luau state")
		os.exit(1)
	}
	defer luau.destroy_state(L)

	luau.register(L, Entity, nil, luau.method("heal", proc(e: ^Entity, amount: i32) {
			e.hp = min(e.max_hp, e.hp + amount)
			if e.hp > 0 {
				e.active = true
			}
		}))

	if err, run_ok := luau.run_string(L, SCRIPT, "@entity.luau"); !run_ok {
		fmt.eprintfln("Load error: %s", err)
		os.exit(1)
	}

	boss := Entity {
		name   = "Crystal Golem",
		hp     = 100,
		max_hp = 100,
		speed  = 4.5,
		active = true,
	}

	fmt.printfln("[Odin] Before: %#v", boss)

	for hit in ([?]f64{35, 80}) {
		if _, err, ok := luau.call(L, "apply_damage", i32, &boss, hit);
		   !ok && err == "global is not a function" {
			fmt.eprintfln("apply_damage error: %s", err)
			os.exit(1)
		}
	}

	fmt.printfln("[Odin] After:  %#v", boss)

	_, _, _ = luau.call(L, "restore_health", i32, &boss, 40)

	fmt.printfln("[Odin] After heal: %#v", boss)
}
