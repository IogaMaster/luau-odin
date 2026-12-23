// This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
package luau_api_compiler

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


Compile_Constant :: rawptr

// return a type identifier for a global library member
// values are defined by 'enum LuauBytecodeType' in Bytecode.h
Library_Member_Type_Callback :: proc "c" (library: cstring, member: cstring) -> i32

// setup a value of a constant for a global library member
// use luau_set_compile_constant_*** set of functions for values
Library_Member_Constant_Callback :: proc "c" (library: cstring, member: cstring, constant: ^Compile_Constant)

Compile_Options :: struct {
	// 0 - no optimization
	// 1 - baseline optimization level that doesn't prevent debuggability
	// 2 - includes optimizations that harm debuggability such as inlining
	optimizationLevel: i32, // default=1

	// 0 - no debugging support
	// 1 - line info & function names only; sufficient for backtraces
	// 2 - full debug info with local & upvalue names; necessary for debugger
	debugLevel: i32, // default=1

	// type information is used to guide native code generation decisions
	// information includes testable types for function arguments, locals, upvalues and some temporaries
	// 0 - generate for native modules
	// 1 - generate for all modules
	typeInfoLevel: i32, // default=0

	// 0 - no code coverage support
	// 1 - statement coverage
	// 2 - statement and expression coverage (verbose)
	coverageLevel: i32, // default=0

	// alternative global builtin to construct vectors, in addition to default builtin 'vector.create'
	vectorLib:  cstring,
	vectorCtor: cstring,

	// alternative vector type name for type tables, in addition to default type 'vector'
	vectorType: cstring,

	// 0 - 32-bit float vector components
	// 1 - 64-bit double vector components
	vectorPrecision: i32, // default=0

	// null-terminated array of globals that are mutable; disables the import optimization for fields accessed through these
	mutableGlobals: ^cstring,

	// null-terminated array of userdata types that will be included in the type information
	userdataTypes: ^cstring,

	// null-terminated array of globals which act as libraries and have members with known type and/or constant value
	// when an import of one of these libraries is accessed, callbacks below will be called to receive that information
	librariesWithKnownMembers: ^cstring,
	libraryMemberTypeCb:       Library_Member_Type_Callback,
	libraryMemberConstantCb:   Library_Member_Constant_Callback,

	// null-terminated array of library functions that should not be compiled into a built-in fastcall ("name" "lib.name")
	disabledBuiltins: ^cstring,
}

@(default_calling_convention="c", link_prefix="luau_")
foreign lib {
	// compile source to bytecode; when source compilation fails, the resulting bytecode contains the encoded error. use free() to destroy
	compile :: proc(source: cstring, size: c.size_t, options: ^Compile_Options, outsize: ^c.size_t) -> cstring ---

	// when libraryMemberConstantCb is called, these methods can be used to set a value of the opaque lua_CompileConstant struct
	// vector component 'w' is not visible to VM runtime configured with LUA_VECTOR_SIZE == 3, but can affect constant folding during compilation
	// string storage must outlive the invocation of 'luau_compile' which used the callback
	set_compile_constant_nil     :: proc(constant: ^Compile_Constant) ---
	set_compile_constant_boolean :: proc(constant: ^Compile_Constant, b: i32) ---
	set_compile_constant_number  :: proc(constant: ^Compile_Constant, n: f64) ---
	set_compile_constant_vector  :: proc(constant: ^Compile_Constant, x: f32, y: f32, z: f32, w: f32) ---
	set_compile_constant_vectord :: proc(constant: ^Compile_Constant, x: f64, y: f64, z: f64, w: f64) ---
	set_compile_constant_string  :: proc(constant: ^Compile_Constant, s: cstring, l: c.size_t) ---
}

