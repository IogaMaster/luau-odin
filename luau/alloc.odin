package luau

import "base:runtime"
import "core:c"
import "core:mem"

// Makes all the luau allocator calls hook into an odin allocator
allocator_bridge :: proc "c" (ud, ptr: rawptr, osize, nsize: c.size_t) -> rawptr {
	context = runtime.default_context()
	allocator := (cast(^mem.Allocator)ud)^

	if nsize == 0 {
		if ptr != nil {
			mem.free_with_size(ptr, int(osize), allocator)
		}
		return nil
	}

	if ptr == nil {
		data, err := mem.alloc(int(nsize), allocator = allocator)
		return data if err == nil else nil
	}

	data, err := mem.resize(ptr, int(osize), int(nsize), allocator = allocator)
	return data if err == nil else nil
}
