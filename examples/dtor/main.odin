package main

import "base:runtime"
import "core:fmt"
import "core:os"

import luau "../../luau"
import lua "../../luau/api/lua"

Texture :: struct {
	id:     u32,
	width:  i32,
	height: i32,
	data:   [^]u8 `luau:"-"`,
}

SCRIPT :: `
--!strict
function create_and_discard()
    local tex = create_texture(42, 1024, 1024)
    print("[Luau] Created texture in local scope; returning now...")
end

create_and_discard()
print("[Luau] Local variable is now unreachable")
`

main :: proc() {
	L := luau.new_state(sandbox = false)
	if L == nil {
		fmt.eprintln("Failed to create Luau state")
		os.exit(1)
	}
	defer luau.destroy_state(L)

	luau.register(L, Texture, dtor = texture_dtor)
	luau.set(L, "create_texture", proc(id: u32, w, h: i32) -> Texture {
		buf, _ := make([]u8, int(w * h * 4))
		return Texture{id = id, width = w, height = h, data = raw_data(buf)}
	})

	if err, ok := luau.run_string(L, SCRIPT, "@dtor.luau"); !ok {
		fmt.eprintfln("Error: %s", err)
		os.exit(1)
	}

	fmt.println("[Odin] Triggering GC collection...")
	_ = lua.gc(L, i32(lua.Gcop.COLLECT), 0)
	fmt.println("[Odin] GC collection complete.")
}

texture_dtor :: proc "c" (L: ^luau.State, ud: rawptr) {
	context = runtime.default_context()
	tex := cast(^Texture)ud
	fmt.printfln(
		"[Odin GC Dtor] Releasing Texture #%d (%dx%d) and freeing native buffer",
		tex.id,
		tex.width,
		tex.height,
	)
	if tex.data != nil {
		free(tex.data)
		tex.data = nil
	}
}
