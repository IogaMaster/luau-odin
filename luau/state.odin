package luau

import "base:runtime"
import "core:c"
import "core:c/libc"
import "core:fmt"
import "core:mem"
import "core:os"
import "core:path/filepath"
import "core:strings"

import "api"
import _codegen "api/codegen"
import "api/compiler"
import "api/lua"
import "api/lual"

State :: api.State

// Creates a new Luau VM backed by the given Odin allocator
new_state :: proc(
	libs: Libs = ALL_LIBS,
	sandbox := true,
	codegen := true,
	allocator := context.allocator,
) -> (
	state: ^State,
	ok: bool,
) #optional_ok {
	alloc_ptr, err := new(mem.Allocator, allocator)
	if err != nil {state = nil; ok = false; return}
	alloc_ptr^ = allocator

	state = lua.newstate(allocator_bridge, alloc_ptr)
	if state == nil {ok = false; free(alloc_ptr, allocator); return}

	if libs != {} do open_libs(state, libs)
	if codegen do try_enable_codegen(state)

	if sandbox {
		lual.sandbox(state)
		lual.sandboxthread(state)
	}

	return state, true
}

// Closes the VM and frees the allocator handle stored on it
destroy_state :: proc(L: ^State) {
	if L == nil do return

	ud: rawptr
	_ = lua.getallocf(L, &ud)

	if ud != nil {
		alloc := (cast(^mem.Allocator)ud)^
		lua.close(L)
		free(ud, alloc)
	} else {
		lua.close(L)
	}
}

run_string :: proc(
	L: ^State,
	source: string,
	chunk_name: string = "=main",
	env: c.int = 0,
	codegen := true,
	options: ^compiler.Compile_Options = nil,
) -> (
	err: string,
	ok: bool,
) #optional_ok {
	if L == nil do return "nil Luau state", false

	bytecode := compile_source_string(source, options, context.temp_allocator) or_return
	return run_bytecode_bytes(L, bytecode, chunk_name, env, codegen)
}

run_file :: proc(
	L: ^State,
	path: string,
	env: c.int = 0,
	codegen := true,
	options: ^compiler.Compile_Options = nil,
) -> (
	err: string,
	ok: bool,
) #optional_ok {
	if L == nil do return "nil Luau state", false

	bytecode := compile_source_file(path, options, context.temp_allocator) or_return
	return run_bytecode_bytes(L, bytecode, fmt.tprintf("@%s", path), env, codegen)
}

run_bytecode_bytes :: proc(
	L: ^State,
	bytecode: []u8,
	chunk_name: string = "=main",
	env: c.int = 0,
	codegen := true,
) -> (
	err: string,
	ok: bool,
) #optional_ok {
	if !load_bytecode_bytes(L, bytecode, chunk_name, env, codegen) {
		msg, ok := to_string(L, -1); assert(ok)
		lua.settop(L, -2)
		return msg, false
	}

	if lua.pcall(L, 0, 0, 0) != .OK {
		msg, ok := to_string(L, -1); assert(ok)
		lua.settop(L, -2)
		return msg, false
	}

	return "", true
}

run_bytecode_file :: proc(
	L: ^State,
	path: string,
	env: c.int = 0,
	codegen := true,
) -> (
	err: string,
	ok: bool,
) #optional_ok {
	if L == nil do return "nil Luau state", false

	data, read_err := os.read_entire_file_from_path(path, context.temp_allocator)
	if read_err != nil do return "failed to read bytecode file", false

	return run_bytecode_bytes(L, data, fmt.tprintf("@%s", filepath.base(path)), env, codegen)
}

compile_source_string :: proc(
	source: string,
	options: ^compiler.Compile_Options = nil,
	allocator := context.allocator,
) -> (
	bytecode: []u8,
	ok: bool,
) #optional_ok {
	c_source := strings.clone_to_cstring(source, context.temp_allocator)

	size: c.size_t
	raw := compiler.compile(c_source, len(source), options, &size)
	if raw == nil || size == 0 do return nil, false
	defer libc.free(rawptr(raw))

	out, err := make([]u8, int(size), allocator)
	if err != nil do return nil, false
	mem.copy(raw_data(out), rawptr(raw), int(size))
	return out, true
}

compile_source_file :: proc(
	path: string,
	options: ^compiler.Compile_Options = nil,
	allocator := context.allocator,
) -> (
	bytecode: []u8,
	ok: bool,
) #optional_ok {
	source_bytes, err := os.read_entire_file_from_path(path, allocator)
	if err != nil do return nil, false
	return compile_source_string(string(source_bytes), options, allocator)
}

// Loads compiled bytecode onto the top of the stack as a Lua function
load_bytecode_bytes :: proc(
	L: ^State,
	bytecode: []u8,
	chunk_name: string = "=main",
	env: c.int = 0,
	codegen := true,
) -> bool {
	if L == nil || len(bytecode) == 0 do return false
	c_name := strings.clone_to_cstring(chunk_name, context.temp_allocator)
	if lua.load(L, c_name, cstring(raw_data(bytecode)), len(bytecode), env) != 0 {
		return false
	}
	if codegen do _codegen.compile(L, -1)
	return true
}

load_bytecode_file :: proc(L: ^State, path: string, env: c.int = 0, codegen := true) -> bool {
	if L == nil do return false
	data, err := os.read_entire_file_from_path(string(path), context.temp_allocator)
	if err != nil do return false
	return load_bytecode_bytes(L, data, filepath.base(path), env, codegen)
}

// enables native codegen on the state if supported by the current platform
try_enable_codegen :: proc(L: ^State) -> (supported: bool) {
	if L == nil || _codegen.supported() == 0 do return false
	_codegen.create(L)
	return true
}

// LIBS

Lib :: enum {
	Base,
	Coroutine,
	Table,
	OS,
	String,
	Bit32,
	UTF8,
	Math,
	Debug,
	Buffer,
	Vector,
	Class,
}

Libs :: bit_set[Lib]

ALL_LIBS :: Libs {
	.Base,
	.Coroutine,
	.Table,
	.OS,
	.String,
	.Bit32,
	.UTF8,
	.Math,
	.Debug,
	.Buffer,
	.Vector,
	// .Class, // Not enabled by default, since its experimental
}

open_libs :: proc(L: ^api.State, libs: Libs = ALL_LIBS) {
	for lib in libs {
		fn: api.Cfunction
		name: cstring
		switch lib {
		case .Base:
			fn = lual.open_base; name = "" // Base is included without an import name
		case .Coroutine:
			fn = lual.open_coroutine; name = lual.LUA_COLIBNAME
		case .Table:
			fn = lual.open_table; name = lual.LUA_TABLIBNAME
		case .OS:
			fn = lual.open_os; name = lual.LUA_OSLIBNAME
		case .String:
			fn = lual.open_string; name = lual.LUA_STRLIBNAME
		case .Bit32:
			fn = lual.open_bit32; name = lual.LUA_BITLIBNAME
		case .UTF8:
			fn = lual.open_utf8; name = lual.LUA_UTF8LIBNAME
		case .Math:
			fn = lual.open_math; name = lual.LUA_MATHLIBNAME
		case .Debug:
			fn = lual.open_debug; name = lual.LUA_DBLIBNAME
		case .Buffer:
			fn = lual.open_buffer; name = lual.LUA_BUFFERLIBNAME
		case .Vector:
			fn = lual.open_vector; name = lual.LUA_VECLIBNAME
		case .Class:
			fn = lual.open_class; name = lual.LUA_CLASSLIBNAME
		}
		lua.pushcclosurek(L, fn, name, 0, nil)
		lua.call(L, 0, 0)
	}
}
