package build

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strings"

import "shared:tyr"

DEPS := []tyr.Dependency {
	tyr.make_github_dep("luau_src", "luau-lang/luau"),
	tyr.make_github_dep("bindgen", "karl-zylinski/odin-c-bindgen"),
}

TARGETS := []string {
	"x86_64-linux-gnu",
	"aarch64-linux-gnu",
	"x86_64-macos",
	"aarch64-macos",
	"x86_64-windows-gnu",
	"aarch64-windows-gnu",
}

main :: proc() {
	tyr.rebuild()
	tyr.resolve(DEPS)

	config := tyr.default_build_config()
	config.name = "bindgen"
	config.root = ".tyr/deps/bindgen/src"
	bindgen := tyr.build(config)

	if has := tyr.get_flag("clean"); has do tyr.clean()
	if value, has := tyr.get_positional(); has {
		if value == "bindgen" {
			bindgen_dir, _ := os.get_absolute_path("bindgen", context.temp_allocator)
			for name in ([]string{"lua", "lual", "compiler", "codegen"}) {
				src := fmt.tprintf("bindgen/%s.sjson", name)
				data, _ := os.read_entire_file(src, context.temp_allocator)
				_ = os.write_entire_file("bindgen/bindgen.sjson", data)
				tyr.run(bindgen, bindgen_dir)
			}
			_ = os.remove("bindgen/bindgen.sjson")
			generate_wrap_file()
		}


		if value == "libs" do build_libs()
		if value == "example" {
			if v, has_v := tyr.get_positional(1); has_v do build_and_run_example(v)
		}
	}
}

build_and_run_example :: proc(example: string) {
	config := tyr.default_build_config()
	config.name = example
	config.debug = true
	config.root, _ = filepath.join({"examples", example})
	example_bin := tyr.build(config)
	tyr.run(example_bin)
}

build_libs :: proc() {
	root, _ := os.get_working_directory(context.temp_allocator)
	luau_root := fmt.tprintf("%s/.tyr/deps/luau_src", root)


	srcs := make([dynamic]string, context.temp_allocator)
	for sub in ([]string{"Common/src", "VM/src", "Ast/src", "Bytecode/src", "Compiler/src", "CodeGen/src"}) {
		matched, _ := filepath.glob(
			fmt.tprintf("%s/%s/*.cpp", luau_root, sub),
			context.temp_allocator,
		)
		append(&srcs, ..matched)
	}

	// 2. Include directories required by Luau
	includes := []string {
		fmt.tprintf("-I%s/VM/include", luau_root),
		fmt.tprintf("-I%s/VM/src", luau_root),
		fmt.tprintf("-I%s/Ast/include", luau_root),
		fmt.tprintf("-I%s/Bytecode/include", luau_root),
		fmt.tprintf("-I%s/Compiler/include", luau_root),
		fmt.tprintf("-I%s/Compiler/src", luau_root),
		fmt.tprintf("-I%s/Common/include", luau_root),
		fmt.tprintf("-I%s/CodeGen/include", luau_root),
	}

	clean_env := []string {
		fmt.tprintf("PATH=%s", os.get_env("PATH", context.temp_allocator)),
		fmt.tprintf("HOME=%s", os.get_env("HOME", context.temp_allocator)),
	}

	for t in TARGETS do for mode in ([]string{"-static", "-dynamic"}) {
		fmt.printfln("Compiling {} for {}...", mode, t)
		dir := fmt.tprintf("luau/lib/%s", t)
		_ = os.make_directory_all(dir)

		cmd := make([dynamic]string, context.temp_allocator)

		append(&cmd, "zig", "build-lib", mode, "--name", "luau", "-target", t, "-O", "ReleaseFast", "-fstrip", "-lc", "-lc++", "-DNDEBUG", "-DLUAU_EXTERN_C=1")

		// Export C symbols when building shared libraries (especially Windows .dll)
		if mode == "-dynamic" && strings.contains(t, "windows") {
			append(&cmd, `-DLUA_API=extern "C" __declspec(dllexport)`, `-DLUACODE_API=extern "C" __declspec(dllexport)`, `-DLUACODEGEN_API=extern "C" __declspec(dllexport)`)
		} else if mode == "-dynamic" {
			append(&cmd, `-DLUA_API=extern "C" __attribute__((visibility("default")))`, `-DLUACODE_API=extern "C" __attribute__((visibility("default")))`, `-DLUACODEGEN_API=extern "C" __attribute__((visibility("default")))`)
		} else {
			append(&cmd, `-DLUA_API=extern "C"`, `-DLUACODE_API=extern "C"`, `-DLUACODEGEN_API=extern "C"`)
		}

		append(&cmd, "-cflags", "-std=c++17", "--")

		append(&cmd, ..includes)
		append(&cmd, ..srcs[:])

		if state, _, err_out, err := os.process_exec({command = cmd[:], working_dir = dir, env = clean_env}, context.temp_allocator); err != nil || state.exit_code != 0 {
			fmt.eprintln(t, mode, string(err_out))
			os.exit(1)
		}
	}
}

generate_wrap_file :: proc(out_path := "luau/gen__.odin") {
	b := strings.builder_make(context.temp_allocator)
	strings.write_string(
		&b,
		"package luau\n\nimport \"base:runtime\"\nimport \"core:c\"\nimport \"api\"\nimport \"api/lua\"\nimport \"api/lual\"\n\n",
	)

	for prefix in ([]string{"wrap", "set", "method"}) {
		fmt.sbprintf(&b, "%s :: proc {{\n", prefix)
		if prefix == "set" do strings.write_string(&b, "\tset_val,\n")
		if prefix == "method" do strings.write_string(&b, "\tmethod_raw,\n")
		for p in 0 ..= 6 do for r in 0 ..= 6 {
			fmt.sbprintf(&b, "\t%s_p%d_r%d,\n", prefix, p, r)
		}
		strings.write_string(&b, "}\n\n")
	}

	strings.write_string(
		&b,
		"@(private) method_raw :: proc(name: string, fn: api.Cfunction) -> Method { return {name, fn} }\n\n",
	)

	for p in 0 ..= 6 do for r in 0 ..= 6 {
		params, rets, args, outs, body := strings.builder_make(context.temp_allocator), strings.builder_make(context.temp_allocator), strings.builder_make(context.temp_allocator), strings.builder_make(context.temp_allocator), strings.builder_make(context.temp_allocator)
		for i in 0 ..< p {
			fmt.sbprintf(&params, "%s_: $P%d", i > 0 ? ", " : "", i)
			fmt.sbprintf(&args, "%sp%d", i > 0 ? ", " : "", i)
			fmt.sbprintf(&body, "\t\tp%d, ok%d := to(L, %d, P%d, context.temp_allocator); if !ok%d {{ lual.error(L, \"arg %d\"); return 0 }}\n", i, i, i + 1, i, i, i + 1)
		}
		for j in 0 ..< r {
			fmt.sbprintf(&rets, "%s$R%d", j > 0 ? ", " : "", j)
			fmt.sbprintf(&outs, "%sr%d", j > 0 ? ", " : "", j)
		}
		ret_sig := r == 0 ? "" : r == 1 ? fmt.tprintf(" -> %s", strings.to_string(rets)) : fmt.tprintf(" -> (%s)", strings.to_string(rets))
		sig := fmt.tprintf("proc(%s)%s", strings.to_string(params), ret_sig)

		fmt.sbprintf(&b, "@(private) wrap_p%d_r%d :: proc($FN: %s) -> api.Cfunction {{\n\treturn proc \"c\" (L: ^State) -> i32 {{\n\t\tcontext = runtime.default_context()\n%s", p, r, sig, strings.to_string(body))
		fmt.sbprintf(&b, "\t\t%sFN(%s)\n", r > 0 ? fmt.tprintf("%s := ", strings.to_string(outs)) : "", strings.to_string(args))
		for j in 0 ..< r do fmt.sbprintf(&b, "\t\tpush(L, r%d)\n", j)
		fmt.sbprintf(&b, "\t\treturn %d\n\t}}\n}}\n", r)
		fmt.sbprintf(&b, "@(private) set_p%d_r%d :: proc(L: ^State, name: string, $FN: %s) {{ set_val(L, name, wrap_p%d_r%d(FN)) }}\n", p, r, sig, p, r)
		fmt.sbprintf(&b, "@(private) method_p%d_r%d :: proc(name: string, $FN: %s) -> Method {{ return {{name, wrap_p%d_r%d(FN)}} }}\n\n", p, r, sig, p, r)
	}

	strings.write_string(&b, "call :: proc {\n")
	for r in 0 ..= 6 {
		fmt.sbprintf(&b, "\tcall_r%d,\n", r)
	}
	strings.write_string(&b, "}\n\n")

	for r in 0 ..= 6 {
		tparams, rvals :=
			strings.builder_make(context.temp_allocator),
			strings.builder_make(context.temp_allocator)
		for j in 0 ..< r {
			fmt.sbprintf(&tparams, "$R%d: typeid, ", j)
			fmt.sbprintf(&rvals, "r%d: R%d, ", j, j)
		}
		fmt.sbprintf(
			&b,
			"@(private) call_r%d :: proc(L: ^State, name: string, %sargs: ..any, allocator := context.allocator) -> (%serr: string, ok: bool) {{\n",
			r,
			strings.to_string(tparams),
			strings.to_string(rvals),
		)
		strings.write_string(&b, "\ttop := lua.gettop(L); defer lua.settop(L, top)\n")
		fmt.sbprintf(
			&b,
			"\tif get_global_stack(L, name) != c.int(lua.Type.FUNCTION) {{ err = \"global is not a function\"; return }}\n",
		)
		strings.write_string(
			&b,
			"\tfor arg in args { a := arg; push_raw(L, a.data, type_info_of(a.id)) }\n",
		)
		fmt.sbprintf(
			&b,
			"\tif lua.pcall(L, c.int(len(args)), %d, 0) != .OK {{ err, _ = to_string(L, -1); return }}\n",
			r,
		)
		for j in 0 ..< r {
			fmt.sbprintf(
				&b,
				"\tval%d, ok%d := to(L, %d, R%d, allocator); if !ok%d {{ err = \"decode failed\"; return }}; r%d = val%d\n",
				j,
				j,
				j - r,
				j,
				j,
				j,
				j,
			)
		}
		strings.write_string(&b, "\tok = true; return\n}\n\n")
	}

	_ = os.write_entire_file(out_path, b.buf[:])
}
