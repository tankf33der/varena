module varena

import hash
import rand

const align = [usize(1), 2, 4, 8, 16]

fn test_new() {
	mut a1 := new(8)!
	mut a2 := new(8)!
	assert voidptr(a1) != voidptr(a2)
}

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

