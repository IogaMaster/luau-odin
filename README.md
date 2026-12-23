# luau-odin

Odin bindings for [luau](https://luau.org/), a small, fast, and embeddable programming language based on Lua with a gradual type system. 

Includes prebuilt static and shared libraries for:
- `x86_64-linux-gnu` / `aarch64-linux-gnu`
- `x86_64-macos` / `aarch64-macos`
- `x86_64-windows-gnu` / `aarch64-windows-gnu`
- `x86_64-windows-msvc` / `aarch64-windows-msvc`

## Usage

**Using `luau` is completely build-system independent.** Because prebuilt libraries are included in `luau/lib/`, you do not need `tyr`, `zig`, or a C compiler to use this package in your project—just copy or vendor the `luau/` folder (or pull it with your preferred package manager) and import it into your Odin code.

If you are using [tyr](https://github.com/IogaMaster/tyr), you can add it to your `DEPS`:
```odin
DEPS := tyr.Dependency{
    tyr.make_github_dep("luau", "IogaMaster/luau-odin", subdir = "luau"),
}
```

---

Static libraries (`libluau.a` / `luau.lib`) are linked by default. If you prefer dynamic linking, compile with `-define:LUAU_SHARED=true` and place the matching shared library from `luau/lib/<target>/` alongside your executable (or on your library search path).
Windows defaults to the `msvc` build, if you want the `GNU` build, compile with `-define:LUAU_WINDOWS_GNU=true`.

> [!NOTE]
> `luau` contains the high level bindings that make the library comfortable to use.
> While `luau/api` are the low level manual stuff that is exposed by the luau C api.
> These are separate and exposed to provide maximum control over your experience with `luau`.

Examples for all functionality are here:
- examples/basic: compiling, host callbacks, and struct returns.
- examples/codegen: interpreted vs native CodeGen benchmark.
- examples/dtor: GC destructors on owned userdata.
- examples/gc: manual and time-budgeted GC stepping.
- examples/interrupt: aborting runaway scripts with a timeout.
- examples/modules: custom require loader and caching.
- examples/structs: passing structs and slices as tables.
- examples/userdata: live pointer mutation and methods.
- examples/vectors: native Vec3 values and multi-returns.


## Regenerating Libraries & Bindings | Running examples

`tyr` and `zig` are **only** required if you want to rebuild the C libraries or regenerate the Odin bindings yourself.

Bindings are generated with [odin-c-bindgen](https://github.com/karl-zylinski/odin-c-bindgen) using `bindgen/*.sjson`. Dependencies (`luau` and `odin-c-bindgen`) are fetched automatically by [tyr](https://github.com/IogaMaster/tyr).

Requirements:
- `odin` and `tyr`
- `zig` (to cross-compile the C libraries)
- `libclang` headers (for `odin-c-bindgen`)

Build the libraries and regenerate the bindings:

```bash
# First time only, compile the build script:
odin build build.odin -file

# Cross-compile static and shared libraries into luau/lib/<target>/
./build libs

# Regenerate the Odin bindings
./build bindgen

# Build and run an example via tyr:
./build example basic
```

## License

MIT — see `LICENSE` and upstream [luau](https://github.com/luau-lang/luau) license terms.

