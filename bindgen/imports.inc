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
