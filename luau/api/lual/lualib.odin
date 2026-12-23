// This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
// This code is based on Lua 5.x implementation licensed under MIT License; see lua_LICENSE.txt for details
package luau_api_lual

import "core:c"

import api ".."

when ODIN_OS == .Windows {
	when ODIN_ARCH == .amd64 {
		when #config(LUAU_WINDOWS_GNU, false) {
			when #config(LUAU_SHARED, false) {
				foreign import lib "../../lib/x86_64-windows-gnu/luau.dll"
			} else {
				foreign import lib "../../lib/x86_64-windows-gnu/luau.lib"
			}
		} else {
			when #config(LUAU_SHARED, false) {
				foreign import lib "../../lib/x86_64-windows-msvc/luau.dll"
			} else {
				foreign import lib {
					"../../lib/x86_64-windows-msvc/luau.lib",
					"system:msvcprt",
				}
			}
		}
	} else when ODIN_ARCH == .arm64 {
		when #config(LUAU_WINDOWS_GNU, false) {
			when #config(LUAU_SHARED, false) {
				foreign import lib "../../lib/aarch64-windows-gnu/luau.dll"
			} else {
				foreign import lib "../../lib/aarch64-windows-gnu/luau.lib"
			}
		} else {
			when #config(LUAU_SHARED, false) {
				foreign import lib "../../lib/aarch64-windows-msvc/luau.dll"
			} else {
				foreign import lib {
					"../../lib/aarch64-windows-msvc/luau.lib",
					"system:msvcprt",
				}
			}
		}
	}
} else when ODIN_OS == .Linux {
	when ODIN_ARCH == .amd64 {
		when #config(LUAU_SHARED, false) {
			foreign import lib "../../lib/x86_64-linux-gnu/libluau.so"
		} else {
			foreign import lib {
				"../../lib/x86_64-linux-gnu/libluau.a",
				"system:c++",
				"system:c++abi",
				"system:m",
			}
		}
	} else when ODIN_ARCH == .arm64 {
		when #config(LUAU_SHARED, false) {
			foreign import lib "../../lib/aarch64-linux-gnu/libluau.so"
		} else {
			foreign import lib {
				"../../lib/aarch64-linux-gnu/libluau.a",
				"system:c++",
				"system:c++abi",
				"system:m",
			}
		}
	}
} else when ODIN_OS == .Darwin {
	when ODIN_ARCH == .amd64 {
		when #config(LUAU_SHARED, false) {
			foreign import lib "../../lib/x86_64-macos/libluau.dylib"
		} else {
			foreign import lib {
				"../../lib/x86_64-macos/libluau.a",
				"system:c++",
			}
		}
	} else when ODIN_ARCH == .arm64 {
		when #config(LUAU_SHARED, false) {
			foreign import lib "../../lib/aarch64-macos/libluau.dylib"
		} else {
			foreign import lib {
				"../../lib/aarch64-macos/libluau.a",
				"system:c++",
			}
		}
	}
}


Reg :: struct {
	name: cstring,
	func: api.Cfunction,
}

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	register         :: proc(L: ^api.State, libname: cstring, l: ^Reg) ---
	getmetafield     :: proc(L: ^api.State, obj: i32, e: cstring) -> i32 ---
	callmeta         :: proc(L: ^api.State, obj: i32, e: cstring) -> i32 ---
	@(link_name="luaL_typeerrorL")
	typeerror        :: proc(L: ^api.State, narg: i32, tname: cstring) ---
	@(link_name="luaL_argerrorL")
	argerror         :: proc(L: ^api.State, narg: i32, extramsg: cstring) ---
	checklstring     :: proc(L: ^api.State, numArg: i32, l: ^c.size_t) -> cstring ---
	optlstring       :: proc(L: ^api.State, numArg: i32, def: cstring, l: ^c.size_t) -> cstring ---
	checknumber      :: proc(L: ^api.State, numArg: i32) -> f64 ---
	optnumber        :: proc(L: ^api.State, nArg: i32, def: f64) -> f64 ---
	checkboolean     :: proc(L: ^api.State, narg: i32) -> i32 ---
	optboolean       :: proc(L: ^api.State, narg: i32, def: i32) -> i32 ---
	checkinteger     :: proc(L: ^api.State, numArg: i32) -> i32 ---
	optinteger       :: proc(L: ^api.State, nArg: i32, def: i32) -> i32 ---
	checkunsigned    :: proc(L: ^api.State, numArg: i32) -> u32 ---
	optunsigned      :: proc(L: ^api.State, numArg: i32, def: u32) -> u32 ---
	checkvector      :: proc(L: ^api.State, narg: i32) -> ^f32 ---
	optvector        :: proc(L: ^api.State, narg: i32, def: ^f32) -> ^f32 ---
	checkstack       :: proc(L: ^api.State, sz: i32, msg: cstring) ---
	checktype        :: proc(L: ^api.State, narg: i32, t: i32) ---
	checkany         :: proc(L: ^api.State, narg: i32) ---
	newmetatable     :: proc(L: ^api.State, tname: cstring) -> i32 ---
	checkudata       :: proc(L: ^api.State, ud: i32, tname: cstring) -> rawptr ---
	checkudatatagged :: proc(L: ^api.State, ud: i32, tag: i32) -> rawptr ---
	checkbuffer      :: proc(L: ^api.State, narg: i32, len: ^c.size_t) -> rawptr ---
	@(link_name="luaL_where")
	_where           :: proc(L: ^api.State, lvl: i32) ---
	@(link_name="luaL_errorL")
	error            :: proc(L: ^api.State, fmt: cstring, #c_vararg _: ..any) ---
	checkoption      :: proc(L: ^api.State, narg: i32, def: cstring, lst: [^]cstring) -> i32 ---
	tolstring        :: proc(L: ^api.State, idx: i32, len: ^c.size_t) -> cstring ---
	newstate         :: proc() -> ^api.State ---
	findtable        :: proc(L: ^api.State, idx: i32, fname: cstring, szhint: i32) -> cstring ---
	typename         :: proc(L: ^api.State, idx: i32) -> cstring ---
	traceback        :: proc(L: ^api.State, L1: ^api.State, msg: cstring, level: i32) ---
}

// generic buffer manipulation
Strbuf :: struct {
	p:       cstring, // current position in buffer
	end:     cstring, // end of the current buffer
	L:       ^api.State,
	storage: ^Tstring,
	buffer:  [512]i8,
}

Tstring :: struct {}

// compatibility typedef: this type is called luaL_Buffer in Lua headers
// renamed to luaL_Strbuf to reduce confusion with internal VM buffer type
Buffer :: Strbuf

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	buffinit       :: proc(L: ^api.State, B: ^Strbuf) ---
	buffinitsize   :: proc(L: ^api.State, B: ^Strbuf, size: c.size_t) -> cstring ---
	prepbuffsize   :: proc(B: ^Buffer, size: c.size_t) -> cstring ---
	addlstring     :: proc(B: ^Strbuf, s: cstring, l: c.size_t) ---
	addvalue       :: proc(B: ^Strbuf) ---
	addvalueany    :: proc(B: ^Strbuf, idx: i32) ---
	pushresult     :: proc(B: ^Strbuf) ---
	pushresultsize :: proc(B: ^Strbuf, size: c.size_t) ---

	// builtin libraries
	@(link_name="luaopen_base")
	open_base :: proc(L: ^api.State) -> i32 ---
}

LUA_COLIBNAME :: "coroutine"

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	@(link_name="luaopen_coroutine")
	open_coroutine :: proc(L: ^api.State) -> i32 ---
}

LUA_TABLIBNAME :: "table"

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	@(link_name="luaopen_table")
	open_table :: proc(L: ^api.State) -> i32 ---
}

LUA_OSLIBNAME :: "os"

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	@(link_name="luaopen_os")
	open_os :: proc(L: ^api.State) -> i32 ---
}

LUA_STRLIBNAME :: "string"

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	@(link_name="luaopen_string")
	open_string :: proc(L: ^api.State) -> i32 ---
}

LUA_BITLIBNAME :: "bit32"

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	@(link_name="luaopen_bit32")
	open_bit32 :: proc(L: ^api.State) -> i32 ---
}

LUA_BUFFERLIBNAME :: "buffer"

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	@(link_name="luaopen_buffer")
	open_buffer :: proc(L: ^api.State) -> i32 ---
}

LUA_UTF8LIBNAME :: "utf8"

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	@(link_name="luaopen_utf8")
	open_utf8 :: proc(L: ^api.State) -> i32 ---
}

LUA_CLASSLIBNAME :: "class"

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	@(link_name="luaopen_class")
	luaopen_class :: proc(L: ^api.State) -> i32 ---
}

LUA_MATHLIBNAME :: "math"

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	@(link_name="luaopen_math")
	open_math :: proc(L: ^api.State) -> i32 ---
}

LUA_DBLIBNAME :: "debug"

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	@(link_name="luaopen_debug")
	open_debug :: proc(L: ^api.State) -> i32 ---
}

LUA_VECLIBNAME :: "vector"

@(default_calling_convention="c", link_prefix="luaL_")
foreign lib {
	@(link_name="luaopen_vector")
	open_vector :: proc(L: ^api.State) -> i32 ---

	// open all builtin libraries
	openlibs :: proc(L: ^api.State) ---

	// sandbox libraries and globals
	sandbox       :: proc(L: ^api.State) ---
	sandboxthread :: proc(L: ^api.State) ---
}

