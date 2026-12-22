package luau

import "core:c"
import "core:strings"

import "api"
import "api/lua"

Vec3 :: [3]f32

pop :: proc "contextless" (L: ^State, n: c.int = 1) {
	lua.settop(L, -n - 1)
}

new_table :: proc "contextless" (L: ^State) {
	lua.createtable(L, 0, 0)
}

get_global_stack :: proc(L: ^State, name: string) -> c.int {
	c_name := strings.clone_to_cstring(name, context.temp_allocator)
	return lua.getfield(L, lua.GLOBALSINDEX, c_name)
}

set_global_stack :: proc(L: ^State, name: string) {
	c_name := strings.clone_to_cstring(name, context.temp_allocator)
	lua.setfield(L, lua.GLOBALSINDEX, c_name)
}

register_proc :: proc(L: ^State, name: string, fn: api.Cfunction) {
	c_name := strings.clone_to_cstring(name, context.temp_allocator)
	lua.pushcclosurek(L, fn, c_name, 0, nil)
	lua.setfield(L, lua.GLOBALSINDEX, c_name)
}

push_string :: proc "contextless" (L: ^State, s: string) {
	lua.pushlstring(L, cstring(raw_data(s)), len(s))
}

to_string :: proc "contextless" (L: ^State, idx: c.int) -> (s: string, ok: bool) #optional_ok {
	length: c.size_t
	ptr := lua.tolstring(L, idx, &length)
	if ptr == nil do return "", false
	return string(([^]u8)(ptr)[:length]), true
}

push_vec3 :: proc "contextless" (L: ^State, v: Vec3) {
	lua.pushvector(L, v.x, v.y, v.z)
}

to_vec3 :: proc "contextless" (L: ^State, idx: c.int) -> (v: Vec3, ok: bool) #optional_ok {
	ptr := lua.tovector(L, idx)
	if ptr == nil do return {}, false
	return (cast(^Vec3)ptr)^, true
}
