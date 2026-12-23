package luau

import "api/lua"
import "api/lual"
import "base:runtime"
import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strings"

@(private)
REQUIRE_CACHE_KEY :: "_LUAU_REQUIRE_CACHE"
@(private)
REQUIRE_MODULES_KEY :: "_LUAU_REQUIRE_MODULES"
@(private)
REQUIRE_LOADING_KEY :: "_LUAU_REQUIRE_LOADING"
@(private)
REQUIRE_ROOT_KEY :: "_LUAU_REQUIRE_ROOT"
@(private)
MAX_SYMLINK_HOPS :: 16

set_modules :: proc(L: ^State, modules: ^map[string]string) {
	top := lua.gettop(L)
	defer lua.settop(L, top)

	lua.pushlightuserdatatagged(L, modules, 0)
	lua.setfield(L, lua.REGISTRYINDEX, REQUIRE_MODULES_KEY)

	lua.createtable(L, 0, 0)
	lua.setfield(L, lua.REGISTRYINDEX, REQUIRE_CACHE_KEY)

	lua.createtable(L, 0, 0)
	lua.setfield(L, lua.REGISTRYINDEX, REQUIRE_LOADING_KEY)

	lua.pushcclosurek(L, require_trampoline, "require", 0, nil)
	lua.setfield(L, lua.GLOBALSINDEX, "require")
}

set_module_root :: proc(L: ^State, root_dir: string) {
	top := lua.gettop(L)
	defer lua.settop(L, top)

	abs_root, abs_err := filepath.abs(root_dir, context.temp_allocator)
	if abs_err != nil {
		return
	}
	cleaned, clean_err := filepath.clean(abs_root, context.temp_allocator)
	if clean_err != nil {
		return
	}
	c_root := strings.clone_to_cstring(cleaned, context.temp_allocator)
	lua.pushstring(L, c_root)
	lua.setfield(L, lua.REGISTRYINDEX, REQUIRE_ROOT_KEY)
}

clear_require_cache :: proc(L: ^State) {
	top := lua.gettop(L)
	defer lua.settop(L, top)

	lua.createtable(L, 0, 0)
	lua.setfield(L, lua.REGISTRYINDEX, REQUIRE_CACHE_KEY)

	lua.createtable(L, 0, 0)
	lua.setfield(L, lua.REGISTRYINDEX, REQUIRE_LOADING_KEY)
}

@(private)
canonical_module_name :: proc(name: string) -> string {
	return strings.trim_suffix(name, ".luau")
}

@(private)
is_safe_module_name :: proc(name: string) -> bool {
	if len(name) == 0 || len(name) > 128 do return false
	if strings.has_prefix(name, "/") || strings.has_suffix(name, "/") do return false
	if strings.contains(name, "\\") || strings.contains(name, "..") do return false
	if strings.contains(name, ":") || strings.contains(name, "\x00") do return false
	return true
}

@(private)
root_prefix :: proc(root: string) -> string {
	sep := fmt.tprintf("%c", filepath.SEPARATOR)
	if root == sep {
		return sep
	}
	return fmt.tprintf("%s%s", root, sep)
}

@(private)
is_inside_root :: proc(path: string, root: string, prefix: string) -> bool {
	return path == root || strings.has_prefix(path, prefix)
}

@(private)
resolve_sandboxed_file :: proc(root: string, rel: string) -> (string, bool) {
	prefix := root_prefix(root)
	sep := fmt.tprintf("%c", filepath.SEPARATOR)
	cur := root
	parts := strings.split(rel, sep, context.temp_allocator)

	for part in parts {
		if len(part) == 0 do continue
		joined, j_err := filepath.join({cur, part}, context.temp_allocator)
		if j_err != nil {
			return "", false
		}
		abs_next, abs_err := filepath.abs(joined, context.temp_allocator)
		if abs_err != nil {
			return "", false
		}
		next, clean_err := filepath.clean(abs_next, context.temp_allocator)
		if clean_err != nil || !is_inside_root(next, root, prefix) {
			return "", false
		}

		hops := 0
		for {
			resolved, link_err := os.read_link(next, context.temp_allocator)
			if link_err != nil {
				break
			}
			hops += 1
			if hops > MAX_SYMLINK_HOPS {
				return "", false
			}
			raw_target := resolved
			if !filepath.is_abs(resolved) {
				lj, lj_err := filepath.join({filepath.dir(next), resolved}, context.temp_allocator)
				if lj_err != nil {
					return "", false
				}
				raw_target = lj
			}
			la, la_err := filepath.abs(raw_target, context.temp_allocator)
			if la_err != nil {
				return "", false
			}
			lc, lc_err := filepath.clean(la, context.temp_allocator)
			if lc_err != nil || !is_inside_root(lc, root, prefix) {
				return "", false
			}
			next = lc
		}

		cur = next
	}

	if !strings.has_prefix(cur, prefix) {
		return "", false
	}
	return cur, true
}

@(private)
read_sandboxed_module :: proc(root: string, canonical: string) -> (string, bool) {
	rel := fmt.tprintf("%s.luau", canonical)
	target, ok := resolve_sandboxed_file(root, rel)
	if !ok {
		return "", false
	}

	data, read_err := os.read_entire_file_from_path(target, context.temp_allocator)
	if read_err != nil {
		return "", false
	}
	return string(data), true
}

@(private)
freeze_table_recursive :: proc(L: ^State, idx: i32, visited: ^map[rawptr]struct{}) {
	abs_idx := lua.absindex(L, idx)
	if lua.type(L, abs_idx) != .TABLE {
		return
	}

	ptr := lua.topointer(L, abs_idx)
	if ptr in visited {
		return
	}
	visited[ptr] = {}

	lua.pushnil(L)
	for lua.next(L, abs_idx) != 0 {
		if lua.type(L, -2) == .TABLE {
			freeze_table_recursive(L, -2, visited)
		}
		if lua.type(L, -1) == .TABLE {
			freeze_table_recursive(L, -1, visited)
		}
		lua.settop(L, -2)
	}

	lua.setreadonly(L, abs_idx, 1)
}

@(private)
require_trampoline :: proc "c" (L: ^State) -> i32 {
	context = runtime.default_context()

	raw_name, ok := to_string(L, 1)
	if !ok {
		lual.error(L, "require expects a module name string")
		return 0
	}

	name := canonical_module_name(raw_name)
	is_registered := strings.has_prefix(name, "@")
	lookup_name := strings.trim_prefix(name, "@") if is_registered else name

	if !is_safe_module_name(lookup_name) {
		lual.error(L, "invalid module path")
		return 0
	}

	// Keep the full name (including '@' if present) as the cache/loading key
	// so require("@foo") and require("foo") don't collide.
	c_name := strings.clone_to_cstring(name, context.temp_allocator)

	_ = lua.getfield(L, lua.REGISTRYINDEX, REQUIRE_CACHE_KEY)
	cache_idx := lua.gettop(L)

	if lua.getfield(L, cache_idx, c_name) != i32(lua.Type.NIL) {
		return 1
	}
	lua.settop(L, -2)

	_ = lua.getfield(L, lua.REGISTRYINDEX, REQUIRE_LOADING_KEY)
	loading_idx := lua.gettop(L)

	if lua.getfield(L, loading_idx, c_name) != i32(lua.Type.NIL) {
		lual.error(L, "circular dependency detected while requiring '%s'", c_name)
		return 0
	}
	lua.settop(L, -2)

	src := ""
	found := false

	if is_registered {
		_ = lua.getfield(L, lua.REGISTRYINDEX, REQUIRE_MODULES_KEY)
		mods := (^map[string]string)(lua.touserdata(L, -1))
		lua.settop(L, -2)

		if mods != nil {
			src, found = mods[lookup_name]
		}
	} else {
		_ = lua.getfield(L, lua.REGISTRYINDEX, REQUIRE_ROOT_KEY)
		if root, has_root := to_string(L, -1); has_root {
			src, found = read_sandboxed_module(root, lookup_name)
		}
		lua.settop(L, -2)
	}

	if !found {
		lual.error(L, "module '%s' not found", c_name)
		return 0
	}

	lua.pushboolean(L, 1)
	lua.setfield(L, loading_idx, c_name)

	// Avoid "@@name" in stack traces for registered modules.
	chunk_name := fmt.tprintf("@%s", lookup_name)
	bytecode, compiled := compile_source_string(src, allocator = context.temp_allocator)
	if !compiled || !load_bytecode_bytes(L, bytecode, chunk_name) {
		lua.pushnil(L)
		lua.setfield(L, loading_idx, c_name)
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
		lua.pushnil(L)
		lua.setfield(L, loading_idx, c_name)
		err, _ := to_string(L, -1)
		lual.error(L, "%s", strings.clone_to_cstring(err, context.temp_allocator))
		return 0
	}

	lua.pushnil(L)
	lua.setfield(L, loading_idx, c_name)

	visited := make(map[rawptr]struct{}, allocator = context.temp_allocator)
	freeze_table_recursive(L, -1, &visited)

	lua.pushvalue(L, -1)
	lua.setfield(L, cache_idx, c_name)
	return 1
}
