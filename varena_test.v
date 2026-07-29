module varena

import hash
import rand

const align = [usize(1), 2, 4, 8, 16]

fn test_new() {
	mut a1 := new(8)!
	mut a2 := new(8)!
	assert voidptr(a1) != voidptr(a2)
}

/*
fn test_alloc() {
	n := usize(100)
	mut arena := new(n)!
	mut tries := 0
	mut want_array := []u8{}
	for ;; {
		if tries > n { break }

		want := rand.u8()
		want_array << want
		element := rand.element(align)!
		p := arena.alloc(want, element) or {
			tries++
			println(want_array)
			arena.reset()
			want_array.clear()
			continue
		}
		want_array << want
		unsafe { vmemset(p, want, want) }
	}
}
*/

fn test_offset() {
	mut a := new(16)!
	// base is already 8-aligned (malloc alignment), so this first call has
	// padding == 0 and doesn't exercise align_up at all: offset becomes 1.
	a.alloc(1, 8)!
	assert a.offset == 1
	// now current is base+1 (not 8-aligned) -> padding == 7, offset becomes 9.
	a.alloc(1, 8)!
	assert a.offset == 9
}
