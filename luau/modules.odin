package luau

import "base:runtime"
import "core:fmt"
import "core:strings"

import "api/lua"
import "api/lual"

@(private)
REQUIRE_CACHE_KEY :: "_LUAU_REQUIRE_CACHE"
@(private)
REQUIRE_MODULES_KEY :: "_LUAU_REQUIRE_MODULES"

set_modules :: proc(L: ^State, modules: ^map[string]string) {
	top := lua.gettop(L)
	defer lua.settop(L, top)

	lua.pushlightuserdatatagged(L, modules, 0)
	lua.setfield(L, lua.REGISTRYINDEX, REQUIRE_MODULES_KEY)

	lua.createtable(L, 0, 0)
	lua.setfield(L, lua.REGISTRYINDEX, REQUIRE_CACHE_KEY)

	lua.pushcclosurek(L, require_trampoline, "require", 0, nil)
	lua.setfield(L, lua.GLOBALSINDEX, "require")
}

clear_require_cache :: proc(L: ^State) {
	top := lua.gettop(L)
	defer lua.settop(L, top)

	lua.createtable(L, 0, 0)
	lua.setfield(L, lua.REGISTRYINDEX, REQUIRE_CACHE_KEY)
}

@(private)
require_trampoline :: proc "c" (L: ^State) -> i32 {
	context = runtime.default_context()

	name, ok := to_string(L, 1)
	if !ok {
		lual.error(L, "require expects a module name string")
		return 0
	}
	c_name := strings.clone_to_cstring(name, context.temp_allocator)

	// Return cached result if already loaded
	_ = lua.getfield(L, lua.REGISTRYINDEX, REQUIRE_CACHE_KEY)
	cache_idx := lua.gettop(L)
	if lua.getfield(L, cache_idx, c_name) != i32(lua.Type.NIL) {
		return 1
	}
	lua.settop(L, -2)

	// Look up source in the registered map
	_ = lua.getfield(L, lua.REGISTRYINDEX, REQUIRE_MODULES_KEY)
	mods := (^map[string]string)(lua.touserdata(L, -1))
	lua.settop(L, -2)

	if mods == nil {
		lual.error(L, "module '%s' not found", c_name)
		return 0
	}
	src, found := mods[name]
	if !found {
		lual.error(L, "module '%s' not found", c_name)
		return 0
	}

	chunk_name := fmt.tprintf("@%s", name)
	bytecode, compiled := compile_source_string(src, allocator = context.temp_allocator)
	if !compiled || !load_bytecode_bytes(L, bytecode, chunk_name) {
		err, _ := to_string(L, -1)
		lual.error(
			L,
			"failed to load module '%s': %s",
			c_name,
			strings.clone_to_cstring(err, context.temp_allocator),
		)
		return 0
	}

	if lua.pcall(L, 0, 1, 0) != .OK {
		err, _ := to_string(L, -1)
		lual.error(L, "%s", strings.clone_to_cstring(err, context.temp_allocator))
		return 0
	}

	// Cache returned value and leave a copy on top of the stack
	lua.pushvalue(L, -1)
	lua.setfield(L, cache_idx, c_name)
	return 1
}
