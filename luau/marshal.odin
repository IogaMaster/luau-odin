package luau

import "base:runtime"
import "core:c"
import "core:fmt"
import "core:mem"
import "core:reflect"
import "core:strings"

import "api"
import "api/lua"
import "api/lual"

Method :: struct {
	name: string,
	fn:   api.Cfunction,
}

@(private)
Field_Meta :: struct {
	offset:   uintptr,
	type:     ^runtime.Type_Info,
	readonly: bool,
}

@(private)
Type_Entry :: struct {
	owned_tag:    c.int,
	borrowed_tag: c.int,
	meta_name:    cstring,
	fields:       map[string]Field_Meta,
	methods:      map[string]api.Cfunction,
}

@(private)
Registry :: struct {
	next_tag: c.int,
	entries:  map[typeid]^Type_Entry,
}

@(private)
REGISTRY_KEY :: "_LUAU_MARSHAL_REGISTRY"

// --- Public API ---

register :: proc(
	L: ^State,
	$T: typeid,
	dtor: proc "c" (L: ^State, ud: rawptr) = nil,
	methods: ..Method,
) {
	reg := get_registry(L)
	if T in reg.entries do return

	entry := new(Type_Entry)
	entry.owned_tag = reg.next_tag
	entry.borrowed_tag = reg.next_tag + 1
	reg.next_tag += 2
	entry.meta_name = fmt.ctprintf("luau.%v", typeid_of(T))

	for field in reflect.struct_fields_zipped(T) {
		name, readonly, skip := parse_luau_tag(field)
		if skip do continue
		entry.fields[name] = Field_Meta {
			offset   = field.offset,
			type     = field.type,
			readonly = readonly,
		}
	}

	for m in methods {
		entry.methods[m.name] = m.fn
	}

	reg.entries[T] = entry

	if dtor != nil {
		lua.setuserdatadtor(L, entry.owned_tag, dtor)
	}

	_ = lual.newmetatable(L, entry.meta_name)
	lua.pushlightuserdatatagged(L, entry, 0)
	lua.pushcclosurek(L, meta_index, "__index", 1, nil)
	lua.setfield(L, -2, "__index")

	lua.pushlightuserdatatagged(L, entry, 0)
	lua.pushcclosurek(L, meta_newindex, "__newindex", 1, nil)
	lua.setfield(L, -2, "__newindex")
	lua.settop(L, -2)
}

push :: proc(L: ^State, val: $T) {
	v := val
	push_raw(L, &v, type_info_of(T))
}

to :: proc(
	L: ^State,
	idx: c.int,
	$T: typeid,
	allocator := context.allocator,
) -> (
	val: T,
	ok: bool,
) #optional_ok {
	if !read_raw(L, idx, &val, type_info_of(T), allocator) {
		return {}, false
	}
	return val, true
}

get :: proc(
	L: ^State,
	name: string,
	$T: typeid,
	allocator := context.allocator,
) -> (
	val: T,
	ok: bool,
) #optional_ok {
	top := lua.gettop(L)
	defer lua.settop(L, top)

	if get_global_stack(L, name) == c.int(lua.Type.NIL) {
		return {}, false
	}
	return to(L, -1, T, allocator)
}

// --- Private helpers ---

@(private)
get_registry :: proc(L: ^State) -> ^Registry {
	lua.getfield(L, lua.REGISTRYINDEX, REGISTRY_KEY)
	reg := (^Registry)(lua.touserdata(L, -1))
	lua.settop(L, -2)
	if reg != nil do return reg

	reg = new(Registry)
	reg.entries = make(map[typeid]^Type_Entry)
	lua.pushlightuserdatatagged(L, reg, 0)
	lua.setfield(L, lua.REGISTRYINDEX, REGISTRY_KEY)
	return reg
}

@(private)
parse_luau_tag :: proc(field: reflect.Struct_Field) -> (name: string, readonly, skip: bool) {
	name = field.name
	raw, ok := reflect.struct_tag_lookup(field.tag, "luau")
	if !ok do return name, false, false

	for part in strings.split_iterator(&raw, ",") {
		p := strings.trim_space(part)
		switch p {
		case "":
		case "-":
			return "", false, true
		case "readonly":
			readonly = true
		case:
			name = p
		}
	}
	return name, readonly, false
}

@(private)
unwrap_self :: proc "contextless" (L: ^State, idx: c.int, entry: ^Type_Entry) -> rawptr {
	raw := lua.touserdata(L, idx)
	if raw == nil do return nil

	tag := lua.userdatatag(L, idx)
	if tag == entry.owned_tag do return raw
	if tag == entry.borrowed_tag do return (cast(^rawptr)raw)^
	return nil
}

@(private)
push_raw :: proc(L: ^State, ptr: rawptr, ti: ^runtime.Type_Info) {
	base := runtime.type_info_base(ti)

	#partial switch info in base.variant {
	case ^runtime.Type_Info_Slice:
		hdr := cast(^runtime.Raw_Slice)ptr
		lua.createtable(L, c.int(hdr.len), 0)
		for i in 0 ..< hdr.len {
			elem_ptr := rawptr(uintptr(hdr.data) + uintptr(i * info.elem_size))
			push_raw(L, elem_ptr, info.elem)
			lua.rawseti(L, -2, c.int(i + 1))
		}
	case ^runtime.Type_Info_Pointer:
		if info.elem == nil {
			lua.pushnil(L)
			return
		}
		target := (cast(^rawptr)ptr)^
		if target == nil {
			lua.pushnil(L)
			return
		}
		reg := get_registry(L)
		entry, ok := reg.entries[info.elem.id]
		if !ok {
			lua.pushnil(L)
			return
		}
		slot := (cast(^rawptr)lua.newuserdatatagged(L, size_of(rawptr), entry.borrowed_tag))
		slot^ = target
		_ = lual.newmetatable(L, entry.meta_name)
		_ = lua.setmetatable(L, -2)

	case ^runtime.Type_Info_Integer:
		n: i64
		mem.copy(&n, ptr, min(base.size, size_of(n)))
		lua.pushinteger(L, i32(n))

	case ^runtime.Type_Info_Float:
		if base.size == 4 {
			lua.pushnumber(L, f64((cast(^f32)ptr)^))
		} else {
			lua.pushnumber(L, (cast(^f64)ptr)^)
		}

	case ^runtime.Type_Info_Boolean:
		lua.pushboolean(L, 1 if (cast(^bool)ptr)^ else 0)

	case ^runtime.Type_Info_String:
		push_string(L, (cast(^string)ptr)^)

	case ^runtime.Type_Info_Array:
		if ti.id == Vec3 {
			push_vec3(L, (cast(^Vec3)ptr)^)
			return
		}
		lua.pushnil(L)

	case ^runtime.Type_Info_Procedure:
		c_conv :=
			runtime.type_info_base(type_info_of(api.Cfunction)).variant.(^runtime.Type_Info_Procedure).convention
		if ti.id == api.Cfunction || info.convention == c_conv {
			fn := (cast(^api.Cfunction)ptr)^
			lua.pushcclosurek(L, fn, "", 0, nil)
			return
		}
		lua.pushnil(L)

	case ^runtime.Type_Info_Struct:
		reg := get_registry(L)
		if entry, ok := reg.entries[ti.id]; ok {
			dst := lua.newuserdatatagged(L, c.size_t(base.size), entry.owned_tag)
			mem.copy(dst, ptr, base.size)
			_ = lual.newmetatable(L, entry.meta_name)
			_ = lua.setmetatable(L, -2)
			return
		}
		lua.createtable(L, 0, 0)
		for field in reflect.struct_fields_zipped(ti.id) {
			name, _, skip := parse_luau_tag(field)
			if skip do continue
			push_raw(L, rawptr(uintptr(ptr) + field.offset), field.type)
			lua.setfield(L, -2, strings.clone_to_cstring(name, context.temp_allocator))
		}


	case:
		lua.pushnil(L)
	}
}

@(private)
read_raw :: proc(
	L: ^State,
	idx: c.int,
	dst: rawptr,
	ti: ^runtime.Type_Info,
	allocator := context.allocator,
) -> bool {
	abs_idx := lua.absindex(L, idx)
	base := runtime.type_info_base(ti)

	#partial switch info in base.variant {
	case ^runtime.Type_Info_Pointer:
		if info.elem == nil do return false
		reg := get_registry(L)
		entry, ok := reg.entries[info.elem.id]
		if !ok do return false
		target := unwrap_self(L, abs_idx, entry)
		if target == nil do return false
		(cast(^rawptr)dst)^ = target
		return true
	case ^runtime.Type_Info_Integer:
		n := i64(lua.tointegerx(L, idx, nil))
		mem.copy(dst, &n, min(base.size, size_of(n)))
		return true

	case ^runtime.Type_Info_Float:
		n := lua.tonumberx(L, idx, nil)
		if base.size == 4 {
			(cast(^f32)dst)^ = f32(n)
		} else {
			(cast(^f64)dst)^ = n
		}
		return true

	case ^runtime.Type_Info_Boolean:
		(cast(^bool)dst)^ = lua.toboolean(L, idx) != 0
		return true

	case ^runtime.Type_Info_String:
		s, ok := to_string(L, idx)
		if !ok do return false
		(cast(^string)dst)^ = strings.clone(s, allocator)
		return true

	case ^runtime.Type_Info_Array:
		if ti.id == Vec3 {
			v, ok := to_vec3(L, idx)
			if !ok do return false
			(cast(^Vec3)dst)^ = v
			return true
		}
	case ^runtime.Type_Info_Struct:
		if lua.type(L, abs_idx) != .TABLE do return false
		for field in reflect.struct_fields_zipped(ti.id) {
			name, _, skip := parse_luau_tag(field)
			if skip do continue
			c_name := strings.clone_to_cstring(name, context.temp_allocator)
			if lua.getfield(L, abs_idx, c_name) != c.int(lua.Type.NIL) {
				_ = read_raw(L, -1, rawptr(uintptr(dst) + field.offset), field.type, allocator)
			}
			lua.settop(L, -2)
		}
		return true

	case ^runtime.Type_Info_Slice:
		if lua.type(L, abs_idx) != .TABLE do return false
		n := int(lua.objlen(L, abs_idx))
		raw, err := mem.alloc_bytes(n * info.elem_size, info.elem.align, allocator)
		if err != nil do return false
		for i in 0 ..< n {
			_ = lua.rawgeti(L, abs_idx, c.int(i + 1))
			_ = read_raw(
				L,
				-1,
				rawptr(uintptr(raw_data(raw)) + uintptr(i * info.elem_size)),
				info.elem,
				allocator,
			)
			lua.settop(L, -2)
		}
		slice_hdr := cast(^runtime.Raw_Slice)dst
		slice_hdr.data = raw_data(raw)
		slice_hdr.len = n
		return true
	}
	return false
}

@(private)
meta_index :: proc "c" (L: ^State) -> i32 {
	context = runtime.default_context()
	entry := (^Type_Entry)(lua.touserdata(L, lua.GLOBALSINDEX - 1))
	key, _ := to_string(L, 2)
	base := unwrap_self(L, 1, entry)
	if base == nil {
		fmt.eprintfln(
			"unwrap_self nil: tag=%d want=%d/%d key=%s",
			lua.userdatatag(L, 1),
			entry.owned_tag,
			entry.borrowed_tag,
			key,
		)
		return 0
	}

	if method, ok := entry.methods[key]; ok {
		lua.pushcclosurek(L, method, strings.clone_to_cstring(key, context.temp_allocator), 0, nil)
		return 1
	}

	field, found := entry.fields[key]
	if !found {
		fmt.eprintfln("field not found: key=%q fields=%v", key, entry.fields)
		return 0
	}

	push_raw(L, rawptr(uintptr(base) + field.offset), field.type)
	return 1
}

@(private)
meta_newindex :: proc "c" (L: ^State) -> i32 {
	context = runtime.default_context()
	entry := (^Type_Entry)(lua.touserdata(L, lua.GLOBALSINDEX - 1))
	base := unwrap_self(L, 1, entry)
	if base == nil do return 0

	key, ok := to_string(L, 2)
	if !ok do return 0

	field, found := entry.fields[key]
	if !found do return 0

	if field.readonly {
		lual.error(
			L,
			"field '%s' is readonly",
			strings.clone_to_cstring(key, context.temp_allocator),
		)
		return 0
	}

	_ = read_raw(L, 3, rawptr(uintptr(base) + field.offset), field.type)
	return 0
}

@(private)
set_val :: proc(L: ^State, name: string, val: $T) {
	top := lua.gettop(L)
	defer lua.settop(L, top)

	push(L, val)
	set_global_stack(L, name)
}
