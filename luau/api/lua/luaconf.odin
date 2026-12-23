// This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
// This code is based on Lua 5.x implementation licensed under MIT License; see lua_LICENSE.txt for details
package luau_api_lua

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


USE_LONGJMP                :: 0
IDSIZE                     :: 256
MINSTACK                   :: 20
LUAI_MAXCSTACK             :: 8000
LUAI_MAXCALLS              :: 20000
LUAI_MAXCCALLS             :: 200
BUFFERSIZE                 :: 512
UTAG_LIMIT                 :: 128
LUTAG_LIMIT                :: 128
SIZECLASSES                :: 40
MEMORY_CATEGORIES          :: 256
EXECUTION_CALLBACK_STORAGE :: 512
MINSTRTABSIZE              :: 32
MAXCAPTURES                :: 32
VECTOR_SIZE                :: 3 // must be 3 or 4
VECTOR_DOUBLE              :: 0
EXTRA_SIZE                 :: (VECTOR_SIZE-2)

