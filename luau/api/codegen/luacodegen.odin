// This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
package luau_api_codegen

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


Lua_State :: api.State

@(default_calling_convention="c", link_prefix="luau_codegen_")
foreign lib {
	// returns 1 if Luau code generator is supported, 0 otherwise
	supported :: proc() -> i32 ---

	// create an instance of Luau code generator. you must check that this feature is supported using luau_codegen_supported().
	create :: proc(L: ^Lua_State) ---

	// build target function and all inner functions
	compile :: proc(L: ^Lua_State, idx: i32) ---
}

