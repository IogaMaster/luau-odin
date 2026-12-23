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
	"x86_64-windows-msvc",
	"aarch64-windows-msvc",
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
				data, _ := os.read_entire_file(
					fmt.tprintf("bindgen/%s.sjson", name),
					context.temp_allocator,
				)
				_ = os.write_entire_file("bindgen/bindgen.sjson", data)
				tyr.run(bindgen, bindgen_dir)
			}
			_ = os.remove("bindgen/bindgen.sjson")
			generate_procs()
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
	tyr.run(tyr.build(config))
}

build_libs :: proc() {
	root, _ := os.get_working_directory(context.temp_allocator)
	luau_root := fmt.tprintf("%s/.tyr/deps/luau_src", root)
	winsdk := os.get_env("WINSDK", context.temp_allocator)
	if winsdk == "" {
		winsdk = fmt.tprintf("%s/.tyr/winsdk", root)
	}

	flags := make([dynamic]string, context.temp_allocator)
	for sub in ([]string{"VM/include", "VM/src", "Ast/include", "Bytecode/include", "Compiler/include", "Compiler/src", "Common/include", "CodeGen/include"}) {
		append(&flags, fmt.tprintf("-I%s/%s", luau_root, sub))
	}
	for sub in ([]string{"Common/src", "VM/src", "Ast/src", "Bytecode/src", "Compiler/src", "CodeGen/src"}) {
		matched, _ := filepath.glob(
			fmt.tprintf("%s/%s/*.cpp", luau_root, sub),
			context.temp_allocator,
		)
		append(&flags, ..matched)
	}

	env := []string {
		fmt.tprintf("PATH=%s", os.get_env("PATH", context.temp_allocator)),
		fmt.tprintf("HOME=%s", os.get_env("HOME", context.temp_allocator)),
		fmt.tprintf("WINSDK=%s", winsdk),
	}

	for t in TARGETS do for mode in ([]string{"-static", "-dynamic"}) {
		fmt.printfln("Compiling {} for {}...", mode, t)
		dir := fmt.tprintf("luau/lib/%s", t)
		_ = os.make_directory_all(dir)

		is_msvc := strings.contains(t, "windows-msvc")
		is_win := strings.contains(t, "windows")
		arch := strings.has_prefix(t, "aarch64") ? "arm64" : "x64"

		if is_msvc && !os.exists(fmt.tprintf("%s/crt/include", winsdk)) {
			xwin_cmd := []string{"xwin", "--accept-license", "--arch", "x86_64,aarch64", "splat", "--preserve-ms-arch-notation", "--output", winsdk}
			if state, _, err_out, err := os.process_exec({command = xwin_cmd, env = env}, context.temp_allocator); err != nil || state.exit_code != 0 {
				fmt.eprintln("xwin failed:", string(err_out))
				os.exit(1)
			}
		}

		cmd := make([dynamic]string, context.temp_allocator)
		append(&cmd, "zig", "build-lib", mode, "--name", "luau", "-target", t, "-O", "ReleaseFast", "-fstrip", "-lc", is_msvc ? "-lmsvcprt" : "-lc++", "-DNDEBUG", "-DLUAU_EXTERN_C=1")

		if is_msvc {
			libc_path := fmt.tprintf("%s/.tyr/libc-%s.txt", root, t)
			libc_cfg := fmt.tprintf("include_dir=%s/sdk/include/ucrt\n" + "sys_include_dir=%s/crt/include\n" + "crt_dir=%s/sdk/lib/ucrt/%s\n" + "msvc_lib_dir=%s/crt/lib/%s\n" + "kernel32_lib_dir=%s/sdk/lib/um/%s\n" + "cc_dir=\n" + "darwin_sdk_dir=\n", winsdk, winsdk, winsdk, arch, winsdk, arch, winsdk, arch)
			_ = os.write_entire_file(libc_path, transmute([]u8)libc_cfg)
			append(&cmd, "--libc", libc_path)
		}

		api_decl := mode != "-dynamic" ? `extern "C"` : is_win ? `extern "C" __declspec(dllexport)` : `extern "C" __attribute__((visibility("default")))`
		append(&cmd, fmt.tprintf("-DLUA_API=%s", api_decl), fmt.tprintf("-DLUACODE_API=%s", api_decl), fmt.tprintf("-DLUACODEGEN_API=%s", api_decl), "-cflags", "-std=c++17", "--")

		if is_msvc {
			append(&cmd, fmt.tprintf("-I%s/sdk/include/shared", winsdk), fmt.tprintf("-I%s/sdk/include/um", winsdk), fmt.tprintf("-L%s/crt/lib/%s", winsdk, arch), fmt.tprintf("-L%s/sdk/lib/ucrt/%s", winsdk, arch), fmt.tprintf("-L%s/sdk/lib/um/%s", winsdk, arch))
		}
		append(&cmd, ..flags[:])

		if state, _, err_out, err := os.process_exec({command = cmd[:], working_dir = dir, env = env}, context.temp_allocator); err != nil || state.exit_code != 0 {
			fmt.eprintln(t, mode, string(err_out))
			os.exit(1)
		}
	}
}

generate_procs :: proc(out_path := "luau/gen__.odin") {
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
