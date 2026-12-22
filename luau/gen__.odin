package luau

import "base:runtime"
import "core:c"
import "api"
import "api/lua"
import "api/lual"

wrap :: proc {
	wrap_p0_r0,
	wrap_p0_r1,
	wrap_p0_r2,
	wrap_p0_r3,
	wrap_p0_r4,
	wrap_p0_r5,
	wrap_p0_r6,
	wrap_p1_r0,
	wrap_p1_r1,
	wrap_p1_r2,
	wrap_p1_r3,
	wrap_p1_r4,
	wrap_p1_r5,
	wrap_p1_r6,
	wrap_p2_r0,
	wrap_p2_r1,
	wrap_p2_r2,
	wrap_p2_r3,
	wrap_p2_r4,
	wrap_p2_r5,
	wrap_p2_r6,
	wrap_p3_r0,
	wrap_p3_r1,
	wrap_p3_r2,
	wrap_p3_r3,
	wrap_p3_r4,
	wrap_p3_r5,
	wrap_p3_r6,
	wrap_p4_r0,
	wrap_p4_r1,
	wrap_p4_r2,
	wrap_p4_r3,
	wrap_p4_r4,
	wrap_p4_r5,
	wrap_p4_r6,
	wrap_p5_r0,
	wrap_p5_r1,
	wrap_p5_r2,
	wrap_p5_r3,
	wrap_p5_r4,
	wrap_p5_r5,
	wrap_p5_r6,
	wrap_p6_r0,
	wrap_p6_r1,
	wrap_p6_r2,
	wrap_p6_r3,
	wrap_p6_r4,
	wrap_p6_r5,
	wrap_p6_r6,
}

set :: proc {
	set_val,
	set_p0_r0,
	set_p0_r1,
	set_p0_r2,
	set_p0_r3,
	set_p0_r4,
	set_p0_r5,
	set_p0_r6,
	set_p1_r0,
	set_p1_r1,
	set_p1_r2,
	set_p1_r3,
	set_p1_r4,
	set_p1_r5,
	set_p1_r6,
	set_p2_r0,
	set_p2_r1,
	set_p2_r2,
	set_p2_r3,
	set_p2_r4,
	set_p2_r5,
	set_p2_r6,
	set_p3_r0,
	set_p3_r1,
	set_p3_r2,
	set_p3_r3,
	set_p3_r4,
	set_p3_r5,
	set_p3_r6,
	set_p4_r0,
	set_p4_r1,
	set_p4_r2,
	set_p4_r3,
	set_p4_r4,
	set_p4_r5,
	set_p4_r6,
	set_p5_r0,
	set_p5_r1,
	set_p5_r2,
	set_p5_r3,
	set_p5_r4,
	set_p5_r5,
	set_p5_r6,
	set_p6_r0,
	set_p6_r1,
	set_p6_r2,
	set_p6_r3,
	set_p6_r4,
	set_p6_r5,
	set_p6_r6,
}

method :: proc {
	method_raw,
	method_p0_r0,
	method_p0_r1,
	method_p0_r2,
	method_p0_r3,
	method_p0_r4,
	method_p0_r5,
	method_p0_r6,
	method_p1_r0,
	method_p1_r1,
	method_p1_r2,
	method_p1_r3,
	method_p1_r4,
	method_p1_r5,
	method_p1_r6,
	method_p2_r0,
	method_p2_r1,
	method_p2_r2,
	method_p2_r3,
	method_p2_r4,
	method_p2_r5,
	method_p2_r6,
	method_p3_r0,
	method_p3_r1,
	method_p3_r2,
	method_p3_r3,
	method_p3_r4,
	method_p3_r5,
	method_p3_r6,
	method_p4_r0,
	method_p4_r1,
	method_p4_r2,
	method_p4_r3,
	method_p4_r4,
	method_p4_r5,
	method_p4_r6,
	method_p5_r0,
	method_p5_r1,
	method_p5_r2,
	method_p5_r3,
	method_p5_r4,
	method_p5_r5,
	method_p5_r6,
	method_p6_r0,
	method_p6_r1,
	method_p6_r2,
	method_p6_r3,
	method_p6_r4,
	method_p6_r5,
	method_p6_r6,
}

@(private) method_raw :: proc(name: string, fn: api.Cfunction) -> Method { return {name, fn} }

@(private) wrap_p0_r0 :: proc($FN: proc()) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		FN()
		return 0
	}
}
@(private) set_p0_r0 :: proc(L: ^State, name: string, $FN: proc()) { set_val(L, name, wrap_p0_r0(FN)) }
@(private) method_p0_r0 :: proc(name: string, $FN: proc()) -> Method { return {name, wrap_p0_r0(FN)} }

@(private) wrap_p0_r1 :: proc($FN: proc() -> $R0) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		r0 := FN()
		push(L, r0)
		return 1
	}
}
@(private) set_p0_r1 :: proc(L: ^State, name: string, $FN: proc() -> $R0) { set_val(L, name, wrap_p0_r1(FN)) }
@(private) method_p0_r1 :: proc(name: string, $FN: proc() -> $R0) -> Method { return {name, wrap_p0_r1(FN)} }

@(private) wrap_p0_r2 :: proc($FN: proc() -> ($R0, $R1)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		r0, r1 := FN()
		push(L, r0)
		push(L, r1)
		return 2
	}
}
@(private) set_p0_r2 :: proc(L: ^State, name: string, $FN: proc() -> ($R0, $R1)) { set_val(L, name, wrap_p0_r2(FN)) }
@(private) method_p0_r2 :: proc(name: string, $FN: proc() -> ($R0, $R1)) -> Method { return {name, wrap_p0_r2(FN)} }

@(private) wrap_p0_r3 :: proc($FN: proc() -> ($R0, $R1, $R2)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		r0, r1, r2 := FN()
		push(L, r0)
		push(L, r1)
		push(L, r2)
		return 3
	}
}
@(private) set_p0_r3 :: proc(L: ^State, name: string, $FN: proc() -> ($R0, $R1, $R2)) { set_val(L, name, wrap_p0_r3(FN)) }
@(private) method_p0_r3 :: proc(name: string, $FN: proc() -> ($R0, $R1, $R2)) -> Method { return {name, wrap_p0_r3(FN)} }

@(private) wrap_p0_r4 :: proc($FN: proc() -> ($R0, $R1, $R2, $R3)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		r0, r1, r2, r3 := FN()
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		return 4
	}
}
@(private) set_p0_r4 :: proc(L: ^State, name: string, $FN: proc() -> ($R0, $R1, $R2, $R3)) { set_val(L, name, wrap_p0_r4(FN)) }
@(private) method_p0_r4 :: proc(name: string, $FN: proc() -> ($R0, $R1, $R2, $R3)) -> Method { return {name, wrap_p0_r4(FN)} }

@(private) wrap_p0_r5 :: proc($FN: proc() -> ($R0, $R1, $R2, $R3, $R4)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		r0, r1, r2, r3, r4 := FN()
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		return 5
	}
}
@(private) set_p0_r5 :: proc(L: ^State, name: string, $FN: proc() -> ($R0, $R1, $R2, $R3, $R4)) { set_val(L, name, wrap_p0_r5(FN)) }
@(private) method_p0_r5 :: proc(name: string, $FN: proc() -> ($R0, $R1, $R2, $R3, $R4)) -> Method { return {name, wrap_p0_r5(FN)} }

@(private) wrap_p0_r6 :: proc($FN: proc() -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		r0, r1, r2, r3, r4, r5 := FN()
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		push(L, r5)
		return 6
	}
}
@(private) set_p0_r6 :: proc(L: ^State, name: string, $FN: proc() -> ($R0, $R1, $R2, $R3, $R4, $R5)) { set_val(L, name, wrap_p0_r6(FN)) }
@(private) method_p0_r6 :: proc(name: string, $FN: proc() -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> Method { return {name, wrap_p0_r6(FN)} }

@(private) wrap_p1_r0 :: proc($FN: proc(_: $P0)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		FN(p0)
		return 0
	}
}
@(private) set_p1_r0 :: proc(L: ^State, name: string, $FN: proc(_: $P0)) { set_val(L, name, wrap_p1_r0(FN)) }
@(private) method_p1_r0 :: proc(name: string, $FN: proc(_: $P0)) -> Method { return {name, wrap_p1_r0(FN)} }

@(private) wrap_p1_r1 :: proc($FN: proc(_: $P0) -> $R0) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		r0 := FN(p0)
		push(L, r0)
		return 1
	}
}
@(private) set_p1_r1 :: proc(L: ^State, name: string, $FN: proc(_: $P0) -> $R0) { set_val(L, name, wrap_p1_r1(FN)) }
@(private) method_p1_r1 :: proc(name: string, $FN: proc(_: $P0) -> $R0) -> Method { return {name, wrap_p1_r1(FN)} }

@(private) wrap_p1_r2 :: proc($FN: proc(_: $P0) -> ($R0, $R1)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		r0, r1 := FN(p0)
		push(L, r0)
		push(L, r1)
		return 2
	}
}
@(private) set_p1_r2 :: proc(L: ^State, name: string, $FN: proc(_: $P0) -> ($R0, $R1)) { set_val(L, name, wrap_p1_r2(FN)) }
@(private) method_p1_r2 :: proc(name: string, $FN: proc(_: $P0) -> ($R0, $R1)) -> Method { return {name, wrap_p1_r2(FN)} }

@(private) wrap_p1_r3 :: proc($FN: proc(_: $P0) -> ($R0, $R1, $R2)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		r0, r1, r2 := FN(p0)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		return 3
	}
}
@(private) set_p1_r3 :: proc(L: ^State, name: string, $FN: proc(_: $P0) -> ($R0, $R1, $R2)) { set_val(L, name, wrap_p1_r3(FN)) }
@(private) method_p1_r3 :: proc(name: string, $FN: proc(_: $P0) -> ($R0, $R1, $R2)) -> Method { return {name, wrap_p1_r3(FN)} }

@(private) wrap_p1_r4 :: proc($FN: proc(_: $P0) -> ($R0, $R1, $R2, $R3)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		r0, r1, r2, r3 := FN(p0)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		return 4
	}
}
@(private) set_p1_r4 :: proc(L: ^State, name: string, $FN: proc(_: $P0) -> ($R0, $R1, $R2, $R3)) { set_val(L, name, wrap_p1_r4(FN)) }
@(private) method_p1_r4 :: proc(name: string, $FN: proc(_: $P0) -> ($R0, $R1, $R2, $R3)) -> Method { return {name, wrap_p1_r4(FN)} }

@(private) wrap_p1_r5 :: proc($FN: proc(_: $P0) -> ($R0, $R1, $R2, $R3, $R4)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		r0, r1, r2, r3, r4 := FN(p0)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		return 5
	}
}
@(private) set_p1_r5 :: proc(L: ^State, name: string, $FN: proc(_: $P0) -> ($R0, $R1, $R2, $R3, $R4)) { set_val(L, name, wrap_p1_r5(FN)) }
@(private) method_p1_r5 :: proc(name: string, $FN: proc(_: $P0) -> ($R0, $R1, $R2, $R3, $R4)) -> Method { return {name, wrap_p1_r5(FN)} }

@(private) wrap_p1_r6 :: proc($FN: proc(_: $P0) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		r0, r1, r2, r3, r4, r5 := FN(p0)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		push(L, r5)
		return 6
	}
}
@(private) set_p1_r6 :: proc(L: ^State, name: string, $FN: proc(_: $P0) -> ($R0, $R1, $R2, $R3, $R4, $R5)) { set_val(L, name, wrap_p1_r6(FN)) }
@(private) method_p1_r6 :: proc(name: string, $FN: proc(_: $P0) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> Method { return {name, wrap_p1_r6(FN)} }

@(private) wrap_p2_r0 :: proc($FN: proc(_: $P0, _: $P1)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		FN(p0, p1)
		return 0
	}
}
@(private) set_p2_r0 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1)) { set_val(L, name, wrap_p2_r0(FN)) }
@(private) method_p2_r0 :: proc(name: string, $FN: proc(_: $P0, _: $P1)) -> Method { return {name, wrap_p2_r0(FN)} }

@(private) wrap_p2_r1 :: proc($FN: proc(_: $P0, _: $P1) -> $R0) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		r0 := FN(p0, p1)
		push(L, r0)
		return 1
	}
}
@(private) set_p2_r1 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1) -> $R0) { set_val(L, name, wrap_p2_r1(FN)) }
@(private) method_p2_r1 :: proc(name: string, $FN: proc(_: $P0, _: $P1) -> $R0) -> Method { return {name, wrap_p2_r1(FN)} }

@(private) wrap_p2_r2 :: proc($FN: proc(_: $P0, _: $P1) -> ($R0, $R1)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		r0, r1 := FN(p0, p1)
		push(L, r0)
		push(L, r1)
		return 2
	}
}
@(private) set_p2_r2 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1) -> ($R0, $R1)) { set_val(L, name, wrap_p2_r2(FN)) }
@(private) method_p2_r2 :: proc(name: string, $FN: proc(_: $P0, _: $P1) -> ($R0, $R1)) -> Method { return {name, wrap_p2_r2(FN)} }

@(private) wrap_p2_r3 :: proc($FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		r0, r1, r2 := FN(p0, p1)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		return 3
	}
}
@(private) set_p2_r3 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2)) { set_val(L, name, wrap_p2_r3(FN)) }
@(private) method_p2_r3 :: proc(name: string, $FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2)) -> Method { return {name, wrap_p2_r3(FN)} }

@(private) wrap_p2_r4 :: proc($FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2, $R3)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		r0, r1, r2, r3 := FN(p0, p1)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		return 4
	}
}
@(private) set_p2_r4 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2, $R3)) { set_val(L, name, wrap_p2_r4(FN)) }
@(private) method_p2_r4 :: proc(name: string, $FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2, $R3)) -> Method { return {name, wrap_p2_r4(FN)} }

@(private) wrap_p2_r5 :: proc($FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2, $R3, $R4)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		r0, r1, r2, r3, r4 := FN(p0, p1)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		return 5
	}
}
@(private) set_p2_r5 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2, $R3, $R4)) { set_val(L, name, wrap_p2_r5(FN)) }
@(private) method_p2_r5 :: proc(name: string, $FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2, $R3, $R4)) -> Method { return {name, wrap_p2_r5(FN)} }

@(private) wrap_p2_r6 :: proc($FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		r0, r1, r2, r3, r4, r5 := FN(p0, p1)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		push(L, r5)
		return 6
	}
}
@(private) set_p2_r6 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2, $R3, $R4, $R5)) { set_val(L, name, wrap_p2_r6(FN)) }
@(private) method_p2_r6 :: proc(name: string, $FN: proc(_: $P0, _: $P1) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> Method { return {name, wrap_p2_r6(FN)} }

@(private) wrap_p3_r0 :: proc($FN: proc(_: $P0, _: $P1, _: $P2)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		FN(p0, p1, p2)
		return 0
	}
}
@(private) set_p3_r0 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2)) { set_val(L, name, wrap_p3_r0(FN)) }
@(private) method_p3_r0 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2)) -> Method { return {name, wrap_p3_r0(FN)} }

@(private) wrap_p3_r1 :: proc($FN: proc(_: $P0, _: $P1, _: $P2) -> $R0) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		r0 := FN(p0, p1, p2)
		push(L, r0)
		return 1
	}
}
@(private) set_p3_r1 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> $R0) { set_val(L, name, wrap_p3_r1(FN)) }
@(private) method_p3_r1 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> $R0) -> Method { return {name, wrap_p3_r1(FN)} }

@(private) wrap_p3_r2 :: proc($FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		r0, r1 := FN(p0, p1, p2)
		push(L, r0)
		push(L, r1)
		return 2
	}
}
@(private) set_p3_r2 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1)) { set_val(L, name, wrap_p3_r2(FN)) }
@(private) method_p3_r2 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1)) -> Method { return {name, wrap_p3_r2(FN)} }

@(private) wrap_p3_r3 :: proc($FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		r0, r1, r2 := FN(p0, p1, p2)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		return 3
	}
}
@(private) set_p3_r3 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2)) { set_val(L, name, wrap_p3_r3(FN)) }
@(private) method_p3_r3 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2)) -> Method { return {name, wrap_p3_r3(FN)} }

@(private) wrap_p3_r4 :: proc($FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2, $R3)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		r0, r1, r2, r3 := FN(p0, p1, p2)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		return 4
	}
}
@(private) set_p3_r4 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2, $R3)) { set_val(L, name, wrap_p3_r4(FN)) }
@(private) method_p3_r4 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2, $R3)) -> Method { return {name, wrap_p3_r4(FN)} }

@(private) wrap_p3_r5 :: proc($FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2, $R3, $R4)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		r0, r1, r2, r3, r4 := FN(p0, p1, p2)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		return 5
	}
}
@(private) set_p3_r5 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2, $R3, $R4)) { set_val(L, name, wrap_p3_r5(FN)) }
@(private) method_p3_r5 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2, $R3, $R4)) -> Method { return {name, wrap_p3_r5(FN)} }

@(private) wrap_p3_r6 :: proc($FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		r0, r1, r2, r3, r4, r5 := FN(p0, p1, p2)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		push(L, r5)
		return 6
	}
}
@(private) set_p3_r6 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2, $R3, $R4, $R5)) { set_val(L, name, wrap_p3_r6(FN)) }
@(private) method_p3_r6 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> Method { return {name, wrap_p3_r6(FN)} }

@(private) wrap_p4_r0 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		FN(p0, p1, p2, p3)
		return 0
	}
}
@(private) set_p4_r0 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3)) { set_val(L, name, wrap_p4_r0(FN)) }
@(private) method_p4_r0 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3)) -> Method { return {name, wrap_p4_r0(FN)} }

@(private) wrap_p4_r1 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> $R0) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		r0 := FN(p0, p1, p2, p3)
		push(L, r0)
		return 1
	}
}
@(private) set_p4_r1 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> $R0) { set_val(L, name, wrap_p4_r1(FN)) }
@(private) method_p4_r1 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> $R0) -> Method { return {name, wrap_p4_r1(FN)} }

@(private) wrap_p4_r2 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		r0, r1 := FN(p0, p1, p2, p3)
		push(L, r0)
		push(L, r1)
		return 2
	}
}
@(private) set_p4_r2 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1)) { set_val(L, name, wrap_p4_r2(FN)) }
@(private) method_p4_r2 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1)) -> Method { return {name, wrap_p4_r2(FN)} }

@(private) wrap_p4_r3 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		r0, r1, r2 := FN(p0, p1, p2, p3)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		return 3
	}
}
@(private) set_p4_r3 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2)) { set_val(L, name, wrap_p4_r3(FN)) }
@(private) method_p4_r3 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2)) -> Method { return {name, wrap_p4_r3(FN)} }

@(private) wrap_p4_r4 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2, $R3)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		r0, r1, r2, r3 := FN(p0, p1, p2, p3)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		return 4
	}
}
@(private) set_p4_r4 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2, $R3)) { set_val(L, name, wrap_p4_r4(FN)) }
@(private) method_p4_r4 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2, $R3)) -> Method { return {name, wrap_p4_r4(FN)} }

@(private) wrap_p4_r5 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2, $R3, $R4)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		r0, r1, r2, r3, r4 := FN(p0, p1, p2, p3)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		return 5
	}
}
@(private) set_p4_r5 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2, $R3, $R4)) { set_val(L, name, wrap_p4_r5(FN)) }
@(private) method_p4_r5 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2, $R3, $R4)) -> Method { return {name, wrap_p4_r5(FN)} }

@(private) wrap_p4_r6 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		r0, r1, r2, r3, r4, r5 := FN(p0, p1, p2, p3)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		push(L, r5)
		return 6
	}
}
@(private) set_p4_r6 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2, $R3, $R4, $R5)) { set_val(L, name, wrap_p4_r6(FN)) }
@(private) method_p4_r6 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> Method { return {name, wrap_p4_r6(FN)} }

@(private) wrap_p5_r0 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		FN(p0, p1, p2, p3, p4)
		return 0
	}
}
@(private) set_p5_r0 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4)) { set_val(L, name, wrap_p5_r0(FN)) }
@(private) method_p5_r0 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4)) -> Method { return {name, wrap_p5_r0(FN)} }

@(private) wrap_p5_r1 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> $R0) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		r0 := FN(p0, p1, p2, p3, p4)
		push(L, r0)
		return 1
	}
}
@(private) set_p5_r1 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> $R0) { set_val(L, name, wrap_p5_r1(FN)) }
@(private) method_p5_r1 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> $R0) -> Method { return {name, wrap_p5_r1(FN)} }

@(private) wrap_p5_r2 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		r0, r1 := FN(p0, p1, p2, p3, p4)
		push(L, r0)
		push(L, r1)
		return 2
	}
}
@(private) set_p5_r2 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1)) { set_val(L, name, wrap_p5_r2(FN)) }
@(private) method_p5_r2 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1)) -> Method { return {name, wrap_p5_r2(FN)} }

@(private) wrap_p5_r3 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		r0, r1, r2 := FN(p0, p1, p2, p3, p4)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		return 3
	}
}
@(private) set_p5_r3 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2)) { set_val(L, name, wrap_p5_r3(FN)) }
@(private) method_p5_r3 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2)) -> Method { return {name, wrap_p5_r3(FN)} }

@(private) wrap_p5_r4 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2, $R3)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		r0, r1, r2, r3 := FN(p0, p1, p2, p3, p4)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		return 4
	}
}
@(private) set_p5_r4 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2, $R3)) { set_val(L, name, wrap_p5_r4(FN)) }
@(private) method_p5_r4 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2, $R3)) -> Method { return {name, wrap_p5_r4(FN)} }

@(private) wrap_p5_r5 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2, $R3, $R4)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		r0, r1, r2, r3, r4 := FN(p0, p1, p2, p3, p4)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		return 5
	}
}
@(private) set_p5_r5 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2, $R3, $R4)) { set_val(L, name, wrap_p5_r5(FN)) }
@(private) method_p5_r5 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2, $R3, $R4)) -> Method { return {name, wrap_p5_r5(FN)} }

@(private) wrap_p5_r6 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		r0, r1, r2, r3, r4, r5 := FN(p0, p1, p2, p3, p4)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		push(L, r5)
		return 6
	}
}
@(private) set_p5_r6 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2, $R3, $R4, $R5)) { set_val(L, name, wrap_p5_r6(FN)) }
@(private) method_p5_r6 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> Method { return {name, wrap_p5_r6(FN)} }

@(private) wrap_p6_r0 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		p5, ok5 := to(L, 6, P5, context.temp_allocator); if !ok5 { lual.error(L, "arg 6"); return 0 }
		FN(p0, p1, p2, p3, p4, p5)
		return 0
	}
}
@(private) set_p6_r0 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5)) { set_val(L, name, wrap_p6_r0(FN)) }
@(private) method_p6_r0 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5)) -> Method { return {name, wrap_p6_r0(FN)} }

@(private) wrap_p6_r1 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> $R0) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		p5, ok5 := to(L, 6, P5, context.temp_allocator); if !ok5 { lual.error(L, "arg 6"); return 0 }
		r0 := FN(p0, p1, p2, p3, p4, p5)
		push(L, r0)
		return 1
	}
}
@(private) set_p6_r1 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> $R0) { set_val(L, name, wrap_p6_r1(FN)) }
@(private) method_p6_r1 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> $R0) -> Method { return {name, wrap_p6_r1(FN)} }

@(private) wrap_p6_r2 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		p5, ok5 := to(L, 6, P5, context.temp_allocator); if !ok5 { lual.error(L, "arg 6"); return 0 }
		r0, r1 := FN(p0, p1, p2, p3, p4, p5)
		push(L, r0)
		push(L, r1)
		return 2
	}
}
@(private) set_p6_r2 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1)) { set_val(L, name, wrap_p6_r2(FN)) }
@(private) method_p6_r2 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1)) -> Method { return {name, wrap_p6_r2(FN)} }

@(private) wrap_p6_r3 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		p5, ok5 := to(L, 6, P5, context.temp_allocator); if !ok5 { lual.error(L, "arg 6"); return 0 }
		r0, r1, r2 := FN(p0, p1, p2, p3, p4, p5)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		return 3
	}
}
@(private) set_p6_r3 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2)) { set_val(L, name, wrap_p6_r3(FN)) }
@(private) method_p6_r3 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2)) -> Method { return {name, wrap_p6_r3(FN)} }

@(private) wrap_p6_r4 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2, $R3)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		p5, ok5 := to(L, 6, P5, context.temp_allocator); if !ok5 { lual.error(L, "arg 6"); return 0 }
		r0, r1, r2, r3 := FN(p0, p1, p2, p3, p4, p5)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		return 4
	}
}
@(private) set_p6_r4 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2, $R3)) { set_val(L, name, wrap_p6_r4(FN)) }
@(private) method_p6_r4 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2, $R3)) -> Method { return {name, wrap_p6_r4(FN)} }

@(private) wrap_p6_r5 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2, $R3, $R4)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		p5, ok5 := to(L, 6, P5, context.temp_allocator); if !ok5 { lual.error(L, "arg 6"); return 0 }
		r0, r1, r2, r3, r4 := FN(p0, p1, p2, p3, p4, p5)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		return 5
	}
}
@(private) set_p6_r5 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2, $R3, $R4)) { set_val(L, name, wrap_p6_r5(FN)) }
@(private) method_p6_r5 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2, $R3, $R4)) -> Method { return {name, wrap_p6_r5(FN)} }

@(private) wrap_p6_r6 :: proc($FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> api.Cfunction {
	return proc "c" (L: ^State) -> i32 {
		context = runtime.default_context()
		p0, ok0 := to(L, 1, P0, context.temp_allocator); if !ok0 { lual.error(L, "arg 1"); return 0 }
		p1, ok1 := to(L, 2, P1, context.temp_allocator); if !ok1 { lual.error(L, "arg 2"); return 0 }
		p2, ok2 := to(L, 3, P2, context.temp_allocator); if !ok2 { lual.error(L, "arg 3"); return 0 }
		p3, ok3 := to(L, 4, P3, context.temp_allocator); if !ok3 { lual.error(L, "arg 4"); return 0 }
		p4, ok4 := to(L, 5, P4, context.temp_allocator); if !ok4 { lual.error(L, "arg 5"); return 0 }
		p5, ok5 := to(L, 6, P5, context.temp_allocator); if !ok5 { lual.error(L, "arg 6"); return 0 }
		r0, r1, r2, r3, r4, r5 := FN(p0, p1, p2, p3, p4, p5)
		push(L, r0)
		push(L, r1)
		push(L, r2)
		push(L, r3)
		push(L, r4)
		push(L, r5)
		return 6
	}
}
@(private) set_p6_r6 :: proc(L: ^State, name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2, $R3, $R4, $R5)) { set_val(L, name, wrap_p6_r6(FN)) }
@(private) method_p6_r6 :: proc(name: string, $FN: proc(_: $P0, _: $P1, _: $P2, _: $P3, _: $P4, _: $P5) -> ($R0, $R1, $R2, $R3, $R4, $R5)) -> Method { return {name, wrap_p6_r6(FN)} }

call :: proc {
	call_r0,
	call_r1,
	call_r2,
	call_r3,
	call_r4,
	call_r5,
	call_r6,
}

@(private) call_r0 :: proc(L: ^State, name: string, args: ..any, allocator := context.allocator) -> (err: string, ok: bool) {
	top := lua.gettop(L); defer lua.settop(L, top)
	if get_global_stack(L, name) != c.int(lua.Type.FUNCTION) { err = "global is not a function"; return }
	for arg in args { a := arg; push_raw(L, a.data, type_info_of(a.id)) }
	if lua.pcall(L, c.int(len(args)), 0, 0) != .OK { err, _ = to_string(L, -1); return }
	ok = true; return
}

@(private) call_r1 :: proc(L: ^State, name: string, $R0: typeid, args: ..any, allocator := context.allocator) -> (r0: R0, err: string, ok: bool) {
	top := lua.gettop(L); defer lua.settop(L, top)
	if get_global_stack(L, name) != c.int(lua.Type.FUNCTION) { err = "global is not a function"; return }
	for arg in args { a := arg; push_raw(L, a.data, type_info_of(a.id)) }
	if lua.pcall(L, c.int(len(args)), 1, 0) != .OK { err, _ = to_string(L, -1); return }
	val0, ok0 := to(L, -1, R0, allocator); if !ok0 { err = "decode failed"; return }; r0 = val0
	ok = true; return
}

@(private) call_r2 :: proc(L: ^State, name: string, $R0: typeid, $R1: typeid, args: ..any, allocator := context.allocator) -> (r0: R0, r1: R1, err: string, ok: bool) {
	top := lua.gettop(L); defer lua.settop(L, top)
	if get_global_stack(L, name) != c.int(lua.Type.FUNCTION) { err = "global is not a function"; return }
	for arg in args { a := arg; push_raw(L, a.data, type_info_of(a.id)) }
	if lua.pcall(L, c.int(len(args)), 2, 0) != .OK { err, _ = to_string(L, -1); return }
	val0, ok0 := to(L, -2, R0, allocator); if !ok0 { err = "decode failed"; return }; r0 = val0
	val1, ok1 := to(L, -1, R1, allocator); if !ok1 { err = "decode failed"; return }; r1 = val1
	ok = true; return
}

@(private) call_r3 :: proc(L: ^State, name: string, $R0: typeid, $R1: typeid, $R2: typeid, args: ..any, allocator := context.allocator) -> (r0: R0, r1: R1, r2: R2, err: string, ok: bool) {
	top := lua.gettop(L); defer lua.settop(L, top)
	if get_global_stack(L, name) != c.int(lua.Type.FUNCTION) { err = "global is not a function"; return }
	for arg in args { a := arg; push_raw(L, a.data, type_info_of(a.id)) }
	if lua.pcall(L, c.int(len(args)), 3, 0) != .OK { err, _ = to_string(L, -1); return }
	val0, ok0 := to(L, -3, R0, allocator); if !ok0 { err = "decode failed"; return }; r0 = val0
	val1, ok1 := to(L, -2, R1, allocator); if !ok1 { err = "decode failed"; return }; r1 = val1
	val2, ok2 := to(L, -1, R2, allocator); if !ok2 { err = "decode failed"; return }; r2 = val2
	ok = true; return
}

@(private) call_r4 :: proc(L: ^State, name: string, $R0: typeid, $R1: typeid, $R2: typeid, $R3: typeid, args: ..any, allocator := context.allocator) -> (r0: R0, r1: R1, r2: R2, r3: R3, err: string, ok: bool) {
	top := lua.gettop(L); defer lua.settop(L, top)
	if get_global_stack(L, name) != c.int(lua.Type.FUNCTION) { err = "global is not a function"; return }
	for arg in args { a := arg; push_raw(L, a.data, type_info_of(a.id)) }
	if lua.pcall(L, c.int(len(args)), 4, 0) != .OK { err, _ = to_string(L, -1); return }
	val0, ok0 := to(L, -4, R0, allocator); if !ok0 { err = "decode failed"; return }; r0 = val0
	val1, ok1 := to(L, -3, R1, allocator); if !ok1 { err = "decode failed"; return }; r1 = val1
	val2, ok2 := to(L, -2, R2, allocator); if !ok2 { err = "decode failed"; return }; r2 = val2
	val3, ok3 := to(L, -1, R3, allocator); if !ok3 { err = "decode failed"; return }; r3 = val3
	ok = true; return
}

@(private) call_r5 :: proc(L: ^State, name: string, $R0: typeid, $R1: typeid, $R2: typeid, $R3: typeid, $R4: typeid, args: ..any, allocator := context.allocator) -> (r0: R0, r1: R1, r2: R2, r3: R3, r4: R4, err: string, ok: bool) {
	top := lua.gettop(L); defer lua.settop(L, top)
	if get_global_stack(L, name) != c.int(lua.Type.FUNCTION) { err = "global is not a function"; return }
	for arg in args { a := arg; push_raw(L, a.data, type_info_of(a.id)) }
	if lua.pcall(L, c.int(len(args)), 5, 0) != .OK { err, _ = to_string(L, -1); return }
	val0, ok0 := to(L, -5, R0, allocator); if !ok0 { err = "decode failed"; return }; r0 = val0
	val1, ok1 := to(L, -4, R1, allocator); if !ok1 { err = "decode failed"; return }; r1 = val1
	val2, ok2 := to(L, -3, R2, allocator); if !ok2 { err = "decode failed"; return }; r2 = val2
	val3, ok3 := to(L, -2, R3, allocator); if !ok3 { err = "decode failed"; return }; r3 = val3
	val4, ok4 := to(L, -1, R4, allocator); if !ok4 { err = "decode failed"; return }; r4 = val4
	ok = true; return
}

@(private) call_r6 :: proc(L: ^State, name: string, $R0: typeid, $R1: typeid, $R2: typeid, $R3: typeid, $R4: typeid, $R5: typeid, args: ..any, allocator := context.allocator) -> (r0: R0, r1: R1, r2: R2, r3: R3, r4: R4, r5: R5, err: string, ok: bool) {
	top := lua.gettop(L); defer lua.settop(L, top)
	if get_global_stack(L, name) != c.int(lua.Type.FUNCTION) { err = "global is not a function"; return }
	for arg in args { a := arg; push_raw(L, a.data, type_info_of(a.id)) }
	if lua.pcall(L, c.int(len(args)), 6, 0) != .OK { err, _ = to_string(L, -1); return }
	val0, ok0 := to(L, -6, R0, allocator); if !ok0 { err = "decode failed"; return }; r0 = val0
	val1, ok1 := to(L, -5, R1, allocator); if !ok1 { err = "decode failed"; return }; r1 = val1
	val2, ok2 := to(L, -4, R2, allocator); if !ok2 { err = "decode failed"; return }; r2 = val2
	val3, ok3 := to(L, -3, R3, allocator); if !ok3 { err = "decode failed"; return }; r3 = val3
	val4, ok4 := to(L, -2, R4, allocator); if !ok4 { err = "decode failed"; return }; r4 = val4
	val5, ok5 := to(L, -1, R5, allocator); if !ok5 { err = "decode failed"; return }; r5 = val5
	ok = true; return
}

