package luau_api


// Looks like a bald struct, but its used as a opaque pointer to the VM owned lua state.
// Just pass this around and you will be fine
State :: struct {}

// C-ABI callback invoked by the Luau VM.
// Arguments arrive on `L`'s stack (1-indexed); push any return values onto `L`
// and return the exact count pushed (or a negative value when yielding).
Cfunction :: #type proc "c" (L: ^State) -> i32
